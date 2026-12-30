--Расписание врача 39, три приёма, по две специальности на каждый
SELECT *
FROM public.doctor_schedule
WHERE doctor_id = 39 AND scheduled_on = DATE '2025-01-24'
ORDER BY scheduled_at, appointment_id, specialties;

--Десять ближайших запланированных приёмов
SELECT *
FROM public.upcoming_appointments
ORDER BY scheduled_on, scheduled_at, appointment_id
LIMIT 10;

--Десять врачей с наибольшим числом проведённых приёмов
SELECT *
FROM public.doctor_statistics
ORDER BY completed_appointments DESC, doctor_id
LIMIT 10;

--Функция get_doctor_schedule, которая выводит расписание врача по ID и дате
SELECT *
FROM public.get_doctor_schedule(39, DATE '2025-01-24')
ORDER BY scheduled_at, appointment_id, specialties;

--У врача нет приёмов в этот день. Ожидается 0
SELECT COUNT(*) AS schedule_rows
FROM public.get_doctor_schedule(39, DATE '2025-01-10');
