-- 1. Расписание врача на неделю.
-- Показывает дату, время и кабинет каждой запланированной записи. Оконная функция COUNT добавляет к каждой записи общее число записей врача за этот день.
SELECT
    appointment.scheduled_on,
    appointment.scheduled_at,
    doctor.full_name,
    office.building,
    office.room_number,
    appointment.status,
    COUNT(*) OVER (PARTITION BY appointment.scheduled_on) appointments_per_day
FROM public.appointment
JOIN public.doctor ON doctor.doctor_id = appointment.doctor_id
JOIN public.office ON office.office_id = appointment.office_id
WHERE appointment.doctor_id = 1
  AND appointment.scheduled_on >= DATE '2026-12-07'
  AND appointment.scheduled_on < DATE '2026-12-14'
  AND appointment.status = 'Запланирован'
ORDER BY appointment.scheduled_on, appointment.scheduled_at;

-- 2. Врачи с нагрузкой выше средней.
-- Считает визиты за ноябрь и показывает врачей, у которых визитов больше среднего. Среднее считается по врачам, у которых был хотя бы один визит.
-- В среднее входят только врачи, у которых был хотя бы один визит.
WITH visit_counts AS (
    SELECT appointment.doctor_id, COUNT(*) visit_count
    FROM public.visit
    JOIN public.appointment ON appointment.appointment_id = visit.appointment_id
    WHERE appointment.scheduled_on >= DATE '2026-11-01'
      AND appointment.scheduled_on < DATE '2026-12-01'
    GROUP BY appointment.doctor_id
), average_load AS (
    SELECT AVG(visit_count) average_visits
    FROM visit_counts
)
SELECT
    doctor.full_name,
    visit_counts.visit_count,
    ROUND((SELECT average_visits FROM average_load), 2) average_visits
FROM visit_counts
JOIN public.doctor ON doctor.doctor_id = visit_counts.doctor_id
WHERE visit_counts.visit_count > (SELECT average_visits FROM average_load)
ORDER BY visit_counts.visit_count DESC, doctor.full_name, doctor.doctor_id;

-- 3. Доля неявок по дням недели.
-- Считает завершённые приёмы и неявки за ноябрь. Доля показывает, сколько неявок пришлось на общее число завершённых приёмов и неявок.
-- День недели: 1 — понедельник, 7 — воскресенье.
SELECT
    EXTRACT(ISODOW FROM appointment.scheduled_on) day_of_week,
    COUNT(*) FILTER (WHERE appointment.status = 'Завершён') completed_count,
    COUNT(*) FILTER (WHERE appointment.status = 'Неявка') no_show_count,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE appointment.status = 'Неявка') / COUNT(*),
        2
    ) no_show_percent
FROM public.appointment
WHERE appointment.scheduled_on >= DATE '2026-11-01'
  AND appointment.scheduled_on < DATE '2026-12-01'
  AND appointment.status IN ('Завершён', 'Неявка')
GROUP BY EXTRACT(ISODOW FROM appointment.scheduled_on)
ORDER BY no_show_percent DESC, day_of_week;

-- 4. Использование кабинетов.
-- Для каждого кабинета показывает число завершённых приёмов за ноябрь и число дней, когда состоялся хотя бы один приём. В результате также есть кабинеты без завершённых приёмов.
SELECT
    office.building,
    office.floor,
    office.room_number,
    COUNT(appointment.appointment_id) completed_count,
    COUNT(DISTINCT appointment.scheduled_on) days_used
FROM public.office
LEFT JOIN public.appointment
    ON appointment.office_id = office.office_id
   AND appointment.status = 'Завершён'
   AND appointment.scheduled_on >= DATE '2026-11-01'
   AND appointment.scheduled_on < DATE '2026-12-01'
GROUP BY office.office_id, office.building, office.floor, office.room_number
ORDER BY office.building, completed_count DESC, office.floor, office.room_number;

-- 5. Врачи без записей на выбранный день.
-- Через NOT EXISTS находит врачей нужной специальности без запланированных записей на указанную дату и выводит закреплённые за ними кабинеты.
SELECT
    doctor.full_name,
    specialty.name specialty_name,
    office.building,
    office.floor,
    office.room_number
FROM public.doctor
JOIN public.doctor_specialty ON doctor_specialty.doctor_id = doctor.doctor_id
JOIN public.specialty ON specialty.specialty_id = doctor_specialty.specialty_id
JOIN public.doctor_office ON doctor_office.doctor_id = doctor.doctor_id
JOIN public.office ON office.office_id = doctor_office.office_id
WHERE specialty.specialty_id = 1
  AND NOT EXISTS (
      SELECT 1
      FROM public.appointment
      WHERE appointment.doctor_id = doctor.doctor_id
        AND appointment.scheduled_on = DATE '2026-12-08'
        AND appointment.status = 'Запланирован'
  )
ORDER BY doctor.full_name, doctor.doctor_id, office.building, office.floor, office.room_number;
