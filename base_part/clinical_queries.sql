
WITH diagnosis_totals AS (
    SELECT d.icd_code,
           d.name,
           COUNT(*) AS visits,
           COUNT(DISTINCT a.patient_id) AS patients
    FROM public.visit AS v
    JOIN public.appointment AS a ON a.appointment_id = v.appointment_id
    JOIN public.diagnosis AS d ON d.diagnosis_id = v.diagnosis_id
    WHERE a.scheduled_on >= DATE '2026-11-01'
      AND a.scheduled_on < DATE '2026-12-01'
    GROUP BY d.icd_code, d.name
)
SELECT icd_code AS "Код МКБ",
       name AS "Диагноз",
       patients AS "Пациентов",
       visits AS "Визитов"
FROM diagnosis_totals
ORDER BY visits DESC, patients DESC, icd_code
LIMIT 10;


SELECT a.scheduled_on AS "Дата визита",
       doc.full_name AS "Врач",
       d.icd_code AS "Код МКБ",
       d.name AS "Диагноз",
       v.consultation_notes AS "Запись врача"
FROM public.medical_card AS m
JOIN public.visit AS v ON v.card_id = m.card_id
JOIN public.appointment AS a ON a.appointment_id = v.appointment_id
JOIN public.doctor AS doc ON doc.doctor_id = a.doctor_id
JOIN public.diagnosis AS d ON d.diagnosis_id = v.diagnosis_id
WHERE m.card_number = 'АК-2024-0001417'
ORDER BY a.scheduled_on DESC, a.scheduled_at DESC, v.visit_id DESC
LIMIT 10;


SELECT a.scheduled_on AS "Дата визита",
       dx.name AS "Диагноз по визиту",
       d.name AS "Препарат",
       d.dosage_form AS "Форма",
       p.dosage AS "Доза",
       p.frequency AS "Частота",
       p.duration AS "Длительность"
FROM public.medical_card AS m
JOIN public.visit AS v ON v.card_id = m.card_id
JOIN public.appointment AS a ON a.appointment_id = v.appointment_id
JOIN public.diagnosis AS dx ON dx.diagnosis_id = v.diagnosis_id
JOIN public.prescription AS p ON p.visit_id = v.visit_id
JOIN public.drug AS d ON d.drug_id = p.drug_id
WHERE m.card_number = 'АК-2024-0001417'
ORDER BY a.scheduled_on DESC, a.scheduled_at DESC, p.prescription_id DESC
LIMIT 10;


SELECT l.test_name AS "Анализ",
       l.ordered_on AS "Дата направления",
       l.performed_on AS "Дата выполнения",
       l.status AS "Статус",
       COALESCE(l.result, '—') AS "Результат"
FROM public.medical_card AS m
JOIN public.visit AS v ON v.card_id = m.card_id
JOIN public.lab_order AS l ON l.visit_id = v.visit_id
WHERE m.card_number = 'АК-2024-0001417'
ORDER BY l.ordered_on DESC, l.lab_order_id DESC
LIMIT 10;


SELECT s.leave_number AS "Номер больничного",
       m.card_number AS "Медкарта",
       d.icd_code AS "Код МКБ по визиту",
       s.opened_on AS "Дата открытия",
       DATE '2026-12-05' - s.opened_on AS "Дней с открытия",
       s.reason AS "Причина"
FROM public.sick_leave AS s
JOIN public.visit AS v ON v.visit_id = s.visit_id
JOIN public.medical_card AS m ON m.card_id = v.card_id
JOIN public.diagnosis AS d ON d.diagnosis_id = v.diagnosis_id
WHERE s.opened_on <= DATE '2026-12-05'
  AND s.closed_on IS NULL
  AND s.status = 'Открыт'
ORDER BY s.opened_on, s.leave_number
LIMIT 10;
