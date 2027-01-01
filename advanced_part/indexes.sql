-- Индекс для поиска приёмов конкретного врача на заданную дату
CREATE INDEX idx_appointment_doctor_date
ON public.appointment (doctor_id, scheduled_on);

-- Индекс для поиска записей по дате приёма
CREATE INDEX idx_appointment_scheduled_on
ON public.appointment (scheduled_on);

-- Индекс для поиска записей на приём по пациенту
CREATE INDEX idx_appointment_patient_id
ON public.appointment (patient_id);

-- Индекс для поиска посещений по медкарте
CREATE INDEX idx_visit_card_id
ON public.visit (card_id);

-- Индекс для поиска посещений по диагнозу
CREATE INDEX idx_visit_diagnosis_id
ON public.visit (diagnosis_id);