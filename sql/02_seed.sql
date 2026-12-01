-- =====================================================================
--  Hospital Reservation System - Sample Data
--  All names and records below are fictional, for demonstration only.
-- =====================================================================
USE hospital_reservation;

-- 1) Departments first, without a head (head is assigned after doctors exist)
INSERT INTO Department (department_name, floor_location, head_ID) VALUES
  ('General Medicine', 1, NULL),
  ('Cardiology',       2, NULL),
  ('Pediatrics',       3, NULL),
  ('Neurology',        4, NULL),
  ('Orthopedics',      5, NULL);

-- 2) Doctors (each works in exactly one department)
INSERT INTO Doctor (doctor_ID, doctor_name, specialization, practice_start_date, department_name) VALUES
  ('DOC001', 'dr. Andreas Wijaya',    'General Practitioner', '2012-03-01', 'General Medicine'),
  ('DOC002', 'dr. Maria Kusuma',      'General Practitioner', '2019-07-15', 'General Medicine'),
  ('DOC003', 'dr. Hendra Saputra, Sp.JP', 'Cardiologist',     '2010-01-10', 'Cardiology'),
  ('DOC004', 'dr. Lina Hartono, Sp.JP',   'Cardiologist',     '2018-09-01', 'Cardiology'),
  ('DOC005', 'dr. Rina Pratama, Sp.A',    'Pediatrician',     '2014-05-20', 'Pediatrics'),
  ('DOC006', 'dr. Budi Santoso, Sp.N',    'Neurologist',      '2011-11-11', 'Neurology'),
  ('DOC007', 'dr. Sari Gunawan, Sp.OT',   'Orthopedic Surgeon','2016-02-01', 'Orthopedics'),
  ('DOC008', 'dr. Kevin Halim, Sp.OT',    'Orthopedic Surgeon','2021-08-16', 'Orthopedics');

-- 3) Assign department heads (1:1, every department has exactly one head)
UPDATE Department SET head_ID = 'DOC001' WHERE department_name = 'General Medicine';
UPDATE Department SET head_ID = 'DOC003' WHERE department_name = 'Cardiology';
UPDATE Department SET head_ID = 'DOC005' WHERE department_name = 'Pediatrics';
UPDATE Department SET head_ID = 'DOC006' WHERE department_name = 'Neurology';
UPDATE Department SET head_ID = 'DOC007' WHERE department_name = 'Orthopedics';

-- 4) Referrals between doctors (unary M:N)
INSERT INTO Referral (referring_doctor_ID, referred_doctor_ID) VALUES
  ('DOC001', 'DOC003'),
  ('DOC001', 'DOC006'),
  ('DOC002', 'DOC003'),
  ('DOC002', 'DOC007'),
  ('DOC005', 'DOC006'),
  ('DOC003', 'DOC006');

-- 5) Practice schedules
--    DOC008 currently has no schedule (on leave) -> Doctor has partial participation
INSERT INTO Practice_Schedule (practice_ID, day, start_time, end_time, doctor_ID) VALUES
  ('PRC001', 'Monday',    '08:00:00', '12:00:00', 'DOC001'),
  ('PRC002', 'Wednesday', '08:00:00', '12:00:00', 'DOC001'),
  ('PRC003', 'Tuesday',   '13:00:00', '17:00:00', 'DOC002'),
  ('PRC004', 'Monday',    '09:00:00', '13:00:00', 'DOC003'),
  ('PRC005', 'Thursday',  '09:00:00', '13:00:00', 'DOC003'),
  ('PRC006', 'Friday',    '14:00:00', '18:00:00', 'DOC004'),
  ('PRC007', 'Tuesday',   '08:00:00', '11:00:00', 'DOC005'),
  ('PRC008', 'Saturday',  '08:00:00', '12:00:00', 'DOC005'),
  ('PRC009', 'Wednesday', '13:00:00', '16:00:00', 'DOC006'),
  ('PRC010', 'Thursday',  '15:00:00', '19:00:00', 'DOC007');

-- 6) Patients (some patients have never made a reservation -> partial participation)
INSERT INTO Patient (patient_ID, first_name, last_name, date_of_birth) VALUES
  ('PAT001', 'Rizky',   'Ananda',    '1998-04-12'),
  ('PAT002', 'Citra',   'Lestari',   '1985-09-30'),
  ('PAT003', 'Dimas',   'Prakoso',   '2017-01-05'),
  ('PAT004', 'Fransiska','Tanoto',   '1972-12-18'),
  ('PAT005', 'Gilang',  'Ramadhan',  '2003-06-25'),
  ('PAT006', 'Hana',    'Putri',     '1990-02-14'),
  ('PAT007', 'Irfan',   'Hakim',     '1965-08-08'),
  ('PAT008', 'Jessica', 'Wibowo',    '2000-11-03');

-- 7) Phone numbers (multivalued attribute)
INSERT INTO Phone (phone_number, patient_ID) VALUES
  ('081200000001', 'PAT001'),
  ('081200000002', 'PAT002'),
  ('021500000002', 'PAT002'),
  ('081200000003', 'PAT003'),
  ('081200000004', 'PAT004'),
  ('081200000005', 'PAT005'),
  ('085600000005', 'PAT005'),
  ('081200000006', 'PAT006'),
  ('081200000007', 'PAT007'),
  ('081200000008', 'PAT008');

-- 8) Reservations
INSERT INTO Reservation (reservation_ID, reservation_date, reservation_status, complaint_description, patient_ID, practice_ID) VALUES
  ('RSV001', '2026-10-05', 'Completed', 'Fever and sore throat for three days',        'PAT001', 'PRC001'),
  ('RSV002', '2026-10-05', 'Completed', 'Chest pain during light activity',            'PAT002', 'PRC004'),
  ('RSV003', '2026-10-06', 'Completed', 'Child has persistent cough',                  'PAT003', 'PRC007'),
  ('RSV004', '2026-10-07', 'Cancelled', 'Routine check-up',                            'PAT004', 'PRC002'),
  ('RSV005', '2026-10-14', 'Completed', 'Frequent headaches and dizziness',            'PAT004', 'PRC009'),
  ('RSV006', '2026-10-15', 'Completed', 'Knee pain after playing football',            'PAT005', 'PRC010'),
  ('RSV007', '2026-10-22', 'Completed', 'Follow-up after chest pain treatment',        'PAT002', 'PRC005'),
  ('RSV008', '2026-11-02', 'Completed', 'Stomach ache and nausea',                     'PAT006', 'PRC001'),
  ('RSV009', '2026-11-10', 'Cancelled', 'Allergy rash on arms',                        'PAT001', 'PRC003'),
  ('RSV010', '2026-12-07', 'Booked',    'High blood pressure consultation',            'PAT007', 'PRC004'),
  ('RSV011', '2026-12-08', 'Booked',    'Child vaccination consultation',              'PAT003', 'PRC007'),
  ('RSV012', '2026-12-11', 'Booked',    'Palpitations at night',                       'PAT006', 'PRC006');

-- 9) Medical records (only completed reservations produce a record)
INSERT INTO Medical_Record (record_ID, diagnosis, prescribed_medication, reservation_ID) VALUES
  ('MR001', 'Acute pharyngitis',                 'Paracetamol 500 mg, Amoxicillin 500 mg', 'RSV001'),
  ('MR002', 'Stable angina',                     'Nitroglycerin, Aspirin 80 mg',           'RSV002'),
  ('MR003', 'Upper respiratory tract infection', 'Pediatric cough syrup',                  'RSV003'),
  ('MR004', 'Tension-type headache',             'Ibuprofen 400 mg',                       'RSV005'),
  ('MR005', 'Mild knee sprain',                  NULL,                                     'RSV006'),
  ('MR006', 'Angina - improving',                'Continue Aspirin 80 mg',                 'RSV007'),
  ('MR007', 'Gastritis',                         'Omeprazole 20 mg, Antacid',              'RSV008');
