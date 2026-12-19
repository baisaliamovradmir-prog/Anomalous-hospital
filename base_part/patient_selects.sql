-- 1. История записей на приём
-- Через JOIN собирает дату и время приёма, имя врача и кабинет. Если по записи оформили визит, показывает диагноз
SELECT p.patient_id,
       p.full_name AS patient_name,
       a.appointment_id,
       a.scheduled_on,
       a.scheduled_at,
       a.status AS appointment_status,
       d.full_name AS doctor_name,
       o.building,
       o.floor,
       o.room_number,
       v.visit_id,
       dx.icd_code,
       dx.name AS diagnosis_name
FROM public.patient AS p
JOIN public.appointment AS a ON a.patient_id = p.patient_id
JOIN public.doctor AS d ON d.doctor_id = a.doctor_id
JOIN public.office AS o ON o.office_id = a.office_id
LEFT JOIN public.visit AS v ON v.appointment_id = a.appointment_id
LEFT JOIN public.diagnosis AS dx ON dx.diagnosis_id = v.diagnosis_id
ORDER BY p.patient_id, a.scheduled_on DESC, a.scheduled_at DESC, a.appointment_id DESC;

-- 2. Записи и визиты за месяц
-- Считает, сколько у пациента было записей за каждый месяц и по скольким из них оформили визит
SELECT p.patient_id,
       p.full_name AS patient_name,
       date_trunc('month', a.scheduled_on::timestamp)::date AS appointment_month,
       count(*) AS appointment_count,
       count(v.visit_id) AS recorded_visit_count,
       count(*) - count(v.visit_id) AS appointments_without_visit
FROM public.patient AS p
JOIN public.appointment AS a ON a.patient_id = p.patient_id
LEFT JOIN public.visit AS v ON v.appointment_id = a.appointment_id
GROUP BY p.patient_id, p.full_name, appointment_month
ORDER BY p.patient_id, appointment_month DESC;

-- 3. Дни между визитами
-- С помощью оконной функции LAG берёт дату предыдущего визита пациента и считает разницу в днях по датам записи
WITH visit_sequence AS (
    SELECT p.patient_id,
           p.full_name AS patient_name,
           v.visit_id,
           a.scheduled_on,
           a.scheduled_at,
           a.appointment_id,
           lag(a.scheduled_on) OVER (
               PARTITION BY p.patient_id
               ORDER BY a.scheduled_on, a.scheduled_at, a.appointment_id
           ) AS previous_scheduled_on
    FROM public.patient AS p
    JOIN public.medical_card AS m ON m.patient_id = p.patient_id
    JOIN public.visit AS v ON v.card_id = m.card_id
    JOIN public.appointment AS a ON a.appointment_id = v.appointment_id
)
SELECT patient_id,
       patient_name,
       visit_id,
       previous_scheduled_on,
       scheduled_on,
       scheduled_on - previous_scheduled_on AS days_between_visits
FROM visit_sequence
WHERE previous_scheduled_on IS NOT NULL
ORDER BY patient_id, scheduled_on, scheduled_at, appointment_id;

-- 4. Один диагноз на визитах к разным врачам
-- Показывает пациентов, у которых один и тот же диагноз указан на визитах к двум или более разным врачам. (Помогает найти случаи, когда пациент обращался к разным врачам по одному и тому же диагнозу)
SELECT p.patient_id,
       p.full_name AS patient_name,
       dx.icd_code,
       dx.name AS diagnosis_name,
       count(DISTINCT a.doctor_id) AS doctor_count,
       count(v.visit_id) AS visit_count
FROM public.patient AS p
JOIN public.medical_card AS m ON m.patient_id = p.patient_id
JOIN public.visit AS v ON v.card_id = m.card_id
JOIN public.appointment AS a ON a.appointment_id = v.appointment_id
JOIN public.diagnosis AS dx ON dx.diagnosis_id = v.diagnosis_id
GROUP BY p.patient_id, p.full_name, dx.icd_code, dx.name
HAVING count(DISTINCT a.doctor_id) >= 2
ORDER BY doctor_count DESC, visit_count DESC, p.patient_id, dx.icd_code;

-- 5. Медкарты без визитов
-- С помощью подзапросов проверяет, есть ли у пациента хотя бы одна запись на приём и нет ли по его медкарте оформленных визитов
SELECT p.patient_id,
       p.full_name AS patient_name,
       m.card_number,
       m.created_on
FROM public.patient AS p
JOIN public.medical_card AS m ON m.patient_id = p.patient_id
WHERE EXISTS (
    SELECT 1
    FROM public.appointment AS a
    WHERE a.patient_id = p.patient_id
)
AND NOT EXISTS (
    SELECT 1
    FROM public.visit AS v
    WHERE v.card_id = m.card_id
)
ORDER BY p.patient_id;
