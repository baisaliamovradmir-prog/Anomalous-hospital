-- Карточка пациента с данными полиса и медкарты
CREATE VIEW public.v_patient_card AS
SELECT
    p.patient_id,
    p.full_name,
    p.birth_date,
    p.sex,
    p.phone,
    p.oms_policy,
    p.insurer,
    m.card_number,
    m.created_on AS card_created_on
FROM public.patient p
LEFT JOIN public.medical_card m ON m.patient_id = p.patient_id;

-- История посещений с датой и временем по записи на приём, врачом и диагнозом
CREATE VIEW public.v_patient_visit_history AS
SELECT
    m.patient_id,
    v.visit_id,
    a.scheduled_on,
    a.scheduled_at,
    doc.full_name AS doctor_name,
    d.icd_code,
    d.name AS diagnosis_name
FROM public.medical_card m
JOIN public.visit v ON v.card_id = m.card_id
JOIN public.appointment a ON a.appointment_id = v.appointment_id
JOIN public.doctor doc ON doc.doctor_id = a.doctor_id
JOIN public.diagnosis d ON d.diagnosis_id = v.diagnosis_id;