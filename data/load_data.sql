-- Скрипт заполнения пустой БД Anomalous-hospital из CSV-файлов (data/csv/*.csv)
-- Запускается после создания схемы (schemas/anomalous_hospital.sql) из корня репозитория:
--   psql -h 127.0.0.1 -p 5432 -U postgres -d anomalous_hospital -v ON_ERROR_STOP=1 -f schemas/anomalous_hospital.sql
--   psql -h 127.0.0.1 -p 5432 -U postgres -d anomalous_hospital -v ON_ERROR_STOP=1 -f data/load_data.sql
-- Либо с явным путём к каталогу CSV:
--   psql ... -v csv_dir=path/to/data/csv -f data/load_data.sql

\encoding UTF8
\set ON_ERROR_STOP on

\if :{?csv_dir}
\cd :csv_dir
\else
\cd data/csv
\endif

BEGIN;
SET LOCAL client_encoding = 'UTF8';

\copy public.specialty (specialty_id, name, description) FROM 'specialty.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.office (office_id, room_number, building, floor) FROM 'office.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.diagnosis (diagnosis_id, name, icd_code, description) FROM 'diagnosis.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.drug (drug_id, name, composition, description, dosage_form, indications, contraindications, side_effects, overdose, age_guidance, storage_conditions, shelf_life_months, prescription_required) FROM 'drug.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.patient (patient_id, full_name, birth_date, sex, phone, residence_address, registration_address, oms_policy, insurer, passport, birth_certificate, snils, inn) FROM 'patient.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.doctor (doctor_id, full_name, sex, phone, email, address, passport, snils, inn, health_book_number, academic_degree) FROM 'doctor.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.doctor_specialty (doctor_id, specialty_id, assigned_on) FROM 'doctor_specialty.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.doctor_office (doctor_id, office_id) FROM 'doctor_office.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.medical_card (card_id, patient_id, card_number, created_on) FROM 'medical_card.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.appointment (appointment_id, patient_id, doctor_id, office_id, scheduled_on, scheduled_at, status, author_name, author_position) FROM 'appointment.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.visit (visit_id, appointment_id, card_id, diagnosis_id, consultation_notes) FROM 'visit.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.prescription (prescription_id, visit_id, drug_id, dosage, frequency, duration) FROM 'prescription.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.lab_order (lab_order_id, visit_id, test_name, ordered_on, performed_on, result, status) FROM 'lab_order.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy public.sick_leave (sick_leave_id, visit_id, leave_number, employer, reason, opened_on, closed_on, status) FROM 'sick_leave.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- Синхронизация IDENTITY-последовательностей после явной загрузки идентификаторов
SELECT setval(pg_get_serial_sequence('public.specialty', 'specialty_id'), (SELECT MAX(specialty_id) FROM public.specialty), true);
SELECT setval(pg_get_serial_sequence('public.office', 'office_id'), (SELECT MAX(office_id) FROM public.office), true);
SELECT setval(pg_get_serial_sequence('public.diagnosis', 'diagnosis_id'), (SELECT MAX(diagnosis_id) FROM public.diagnosis), true);
SELECT setval(pg_get_serial_sequence('public.drug', 'drug_id'), (SELECT MAX(drug_id) FROM public.drug), true);
SELECT setval(pg_get_serial_sequence('public.patient', 'patient_id'), (SELECT MAX(patient_id) FROM public.patient), true);
SELECT setval(pg_get_serial_sequence('public.doctor', 'doctor_id'), (SELECT MAX(doctor_id) FROM public.doctor), true);
SELECT setval(pg_get_serial_sequence('public.medical_card', 'card_id'), (SELECT MAX(card_id) FROM public.medical_card), true);
SELECT setval(pg_get_serial_sequence('public.appointment', 'appointment_id'), (SELECT MAX(appointment_id) FROM public.appointment), true);
SELECT setval(pg_get_serial_sequence('public.visit', 'visit_id'), (SELECT MAX(visit_id) FROM public.visit), true);
SELECT setval(pg_get_serial_sequence('public.prescription', 'prescription_id'), (SELECT MAX(prescription_id) FROM public.prescription), true);
SELECT setval(pg_get_serial_sequence('public.lab_order', 'lab_order_id'), (SELECT MAX(lab_order_id) FROM public.lab_order), true);
SELECT setval(pg_get_serial_sequence('public.sick_leave', 'sick_leave_id'), (SELECT MAX(sick_leave_id) FROM public.sick_leave), true);

COMMIT;
