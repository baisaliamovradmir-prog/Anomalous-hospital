BEGIN;

--Расписание врачей по записям на приём
CREATE OR REPLACE VIEW public.doctor_schedule AS
SELECT a.appointment_id,
       d.doctor_id,
       d.full_name AS doctor_name,
       s.name AS specialties,
       o.building,
       o.floor,
       o.room_number,
       a.scheduled_on,
       a.scheduled_at,
       a.status
FROM public.appointment AS a
JOIN public.doctor AS d ON d.doctor_id = a.doctor_id
JOIN public.office AS o ON o.office_id = a.office_id
JOIN public.doctor_specialty AS ds ON ds.doctor_id = d.doctor_id
JOIN public.specialty AS s ON s.specialty_id = ds.specialty_id;

--Приёмы, которые ещё предстоят
CREATE OR REPLACE VIEW public.upcoming_appointments AS
SELECT a.appointment_id,
       p.full_name AS patient_name,
       d.full_name AS doctor_name,
       a.scheduled_on,
       a.scheduled_at
FROM public.appointment AS a
JOIN public.patient AS p ON p.patient_id = a.patient_id
JOIN public.doctor AS d ON d.doctor_id = a.doctor_id
WHERE a.status = 'Запланирован'
  AND (a.scheduled_on > CURRENT_DATE
       OR (a.scheduled_on = CURRENT_DATE AND a.scheduled_at > CURRENT_TIMESTAMP::time));

--Количество проведённых приёмов по врачам
CREATE OR REPLACE VIEW public.doctor_statistics AS
WITH visit_counts AS (
    SELECT a.doctor_id, count(*) AS completed_appointments
    FROM public.appointment AS a
    JOIN public.visit AS v ON v.appointment_id = a.appointment_id
    GROUP BY a.doctor_id
)
SELECT d.doctor_id,
       d.full_name AS doctor_name,
       CASE
           WHEN c.completed_appointments IS NULL THEN 0
           ELSE c.completed_appointments
       END AS completed_appointments
FROM public.doctor AS d
LEFT JOIN visit_counts AS c ON c.doctor_id = d.doctor_id;

--Расписание врача на заданную дату
DROP FUNCTION IF EXISTS public.get_doctor_schedule(bigint, date);

CREATE FUNCTION public.get_doctor_schedule(p_doctor_id bigint, p_date date)
RETURNS TABLE (
    appointment_id bigint,
    doctor_id bigint,
    doctor_name text,
    specialties text,
    building text,
    floor smallint,
    room_number text,
    scheduled_on date,
    scheduled_at time,
    status text
)
LANGUAGE sql
STABLE
AS $$
    SELECT s.*
    FROM public.doctor_schedule AS s
    WHERE s.doctor_id = p_doctor_id
      AND s.scheduled_on = p_date
    ORDER BY s.scheduled_at, s.appointment_id, s.specialties;
$$;

COMMIT;
