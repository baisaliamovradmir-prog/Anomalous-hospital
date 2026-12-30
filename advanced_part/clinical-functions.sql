--Подчёт количества посещений конкретного пациента за заданный период
CREATE OR REPLACE FUNCTION public.patient_visits(
    p_patient_id bigint, date_from date, date_to date
) RETURNS bigint AS $$
DECLARE
    total bigint;
BEGIN
    SELECT COUNT(*) INTO total
    FROM public.appointment a
    JOIN public.visit v ON v.appointment_id = a.appointment_id
    WHERE a.patient_id = p_patient_id
      AND a.scheduled_on >= date_from
      AND a.scheduled_on <= date_to;

    RETURN total;
END;
$$ LANGUAGE plpgsql;

--Подсчёт количества приёмов и уникальных пациентов каждого врача за заданный период
CREATE OR REPLACE FUNCTION public.doctor_stats(
    date_from date, date_to date
) RETURNS void AS $$
DECLARE
    r record;
    visits bigint;
    patients bigint;
BEGIN
    FOR r IN
        SELECT doctor_id, full_name
        FROM public.doctor
        ORDER BY doctor_id
        LOOP
            SELECT COUNT(*) INTO STRICT visits
            FROM public.appointment a
                     JOIN public.visit v ON v.appointment_id = a.appointment_id
            WHERE a.doctor_id = r.doctor_id
              AND a.scheduled_on >= date_from
              AND a.scheduled_on <= date_to;

            SELECT COUNT(*) INTO STRICT patients
            FROM (
                     SELECT DISTINCT a.patient_id
                     FROM public.appointment a
                              JOIN public.visit v ON v.appointment_id = a.appointment_id
                     WHERE a.doctor_id = r.doctor_id
                       AND a.scheduled_on >= date_from
                       AND a.scheduled_on <= date_to
                 ) p;

            RAISE NOTICE 'Врач №% (%) — приёмов %, пациентов %',
                r.doctor_id, r.full_name, visits, patients;
        END LOOP;
END;
$$ LANGUAGE plpgsql;

--Вывод десяти наиболее частых диагнозов с количеством случаев за заданный период
CREATE OR REPLACE FUNCTION public.top_diagnoses(
    date_from date, date_to date
) RETURNS void AS $$
DECLARE
    r record;
BEGIN
    FOR r IN
        SELECT d.icd_code, d.name, COUNT(*) AS cases
        FROM public.visit v
                 JOIN public.appointment a ON a.appointment_id = v.appointment_id
                 JOIN public.diagnosis d ON d.diagnosis_id = v.diagnosis_id
        WHERE a.scheduled_on >= date_from
          AND a.scheduled_on <= date_to
        GROUP BY d.icd_code, d.name
        ORDER BY COUNT(*) DESC, d.icd_code
        LIMIT 10
        LOOP
            RAISE NOTICE '% % — случаев %', r.icd_code, r.name, r.cases;
        END LOOP;
END;
$$ LANGUAGE plpgsql;


SELECT public.patient_visits(1, '2025-01-01', '2025-03-31');

SELECT public.doctor_stats('2025-01-01', '2025-03-31');

SELECT public.top_diagnoses('2025-01-01', '2025-03-31');
