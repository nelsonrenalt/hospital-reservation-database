-- One-file import for phpMyAdmin: schema + sample data
-- =====================================================================
--  Hospital Reservation System - Database Schema
--  Target  : MySQL 8 / MariaDB 10.4+ (XAMPP / phpMyAdmin compatible)
--  Author  : Nelson Renalt Handoko
--  Source  : Logical design (ERD, Crow's Foot) in docs/
-- =====================================================================

DROP DATABASE IF EXISTS hospital_reservation;
CREATE DATABASE hospital_reservation
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;
USE hospital_reservation;

-- ---------------------------------------------------------------------
-- Department
--   head_ID is a 1:1 "heads" relationship to Doctor (UNIQUE).
--   Its FOREIGN KEY is added at the end of this file because Doctor and
--   Department reference each other (circular dependency).
-- ---------------------------------------------------------------------
CREATE TABLE Department (
  department_name VARCHAR(50) NOT NULL,
  floor_location  INT         NOT NULL,
  head_ID         VARCHAR(20) NULL,
  CONSTRAINT pk_department        PRIMARY KEY (department_name),
  CONSTRAINT uq_department_head   UNIQUE (head_ID),
  CONSTRAINT ck_department_floor  CHECK (floor_location >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Doctor  (works in exactly one Department -> total participation)
-- ---------------------------------------------------------------------
CREATE TABLE Doctor (
  doctor_ID           VARCHAR(20) NOT NULL,
  doctor_name         VARCHAR(50) NOT NULL,
  specialization      VARCHAR(50) NOT NULL,
  practice_start_date DATE        NOT NULL,
  department_name     VARCHAR(50) NOT NULL,
  CONSTRAINT pk_doctor            PRIMARY KEY (doctor_ID),
  CONSTRAINT fk_doctor_department FOREIGN KEY (department_name)
    REFERENCES Department (department_name)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Referral  (unary M:N relationship Doctor <-> Doctor)
-- ---------------------------------------------------------------------
CREATE TABLE Referral (
  referring_doctor_ID VARCHAR(20) NOT NULL,
  referred_doctor_ID  VARCHAR(20) NOT NULL,
  CONSTRAINT pk_referral           PRIMARY KEY (referring_doctor_ID, referred_doctor_ID),
  CONSTRAINT fk_referral_referring FOREIGN KEY (referring_doctor_ID)
    REFERENCES Doctor (doctor_ID) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_referral_referred  FOREIGN KEY (referred_doctor_ID)
    REFERENCES Doctor (doctor_ID) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_referral_not_self  CHECK (referring_doctor_ID <> referred_doctor_ID)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Practice_Schedule  (belongs to exactly one Doctor)
-- ---------------------------------------------------------------------
CREATE TABLE Practice_Schedule (
  practice_ID VARCHAR(20) NOT NULL,
  day         VARCHAR(10) NOT NULL,
  start_time  TIME        NOT NULL,
  end_time    TIME        NOT NULL,
  doctor_ID   VARCHAR(20) NOT NULL,
  CONSTRAINT pk_practice_schedule PRIMARY KEY (practice_ID),
  CONSTRAINT fk_schedule_doctor   FOREIGN KEY (doctor_ID)
    REFERENCES Doctor (doctor_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_schedule_day      CHECK (day IN ('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday')),
  CONSTRAINT ck_schedule_time     CHECK (end_time > start_time)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Patient
--   patient_name is a composite attribute -> first_name + last_name.
--   age is a derived attribute -> computed in view v_patient (not stored).
--   phone_number is multivalued -> moved to table Phone.
-- ---------------------------------------------------------------------
CREATE TABLE Patient (
  patient_ID    VARCHAR(20) NOT NULL,
  first_name    VARCHAR(50) NOT NULL,
  last_name     VARCHAR(50) NOT NULL,
  date_of_birth DATE        NOT NULL,
  CONSTRAINT pk_patient PRIMARY KEY (patient_ID)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Phone  (multivalued attribute of Patient)
-- ---------------------------------------------------------------------
CREATE TABLE Phone (
  phone_number VARCHAR(20) NOT NULL,
  patient_ID   VARCHAR(20) NOT NULL,
  CONSTRAINT pk_phone         PRIMARY KEY (phone_number, patient_ID),
  CONSTRAINT fk_phone_patient FOREIGN KEY (patient_ID)
    REFERENCES Patient (patient_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Reservation  (owned by one Patient, refers to one Practice_Schedule)
-- ---------------------------------------------------------------------
CREATE TABLE Reservation (
  reservation_ID        VARCHAR(20)  NOT NULL,
  reservation_date      DATE         NOT NULL,
  reservation_status    VARCHAR(10)  NOT NULL,
  complaint_description VARCHAR(100) NOT NULL,
  patient_ID            VARCHAR(20)  NOT NULL,
  practice_ID           VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_reservation          PRIMARY KEY (reservation_ID),
  CONSTRAINT fk_reservation_patient  FOREIGN KEY (patient_ID)
    REFERENCES Patient (patient_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reservation_schedule FOREIGN KEY (practice_ID)
    REFERENCES Practice_Schedule (practice_ID) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_reservation_status   CHECK (reservation_status IN ('Booked','Completed','Cancelled'))
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Medical_Record  (1:1 with Reservation -> reservation_ID is UNIQUE)
-- ---------------------------------------------------------------------
CREATE TABLE Medical_Record (
  record_ID             VARCHAR(20)  NOT NULL,
  diagnosis             VARCHAR(100) NOT NULL,
  prescribed_medication VARCHAR(100) NULL,
  reservation_ID        VARCHAR(20)  NOT NULL,
  CONSTRAINT pk_medical_record      PRIMARY KEY (record_ID),
  CONSTRAINT uq_record_reservation  UNIQUE (reservation_ID),
  CONSTRAINT fk_record_reservation  FOREIGN KEY (reservation_ID)
    REFERENCES Reservation (reservation_ID) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Circular foreign key: Department.head_ID -> Doctor.doctor_ID
-- ---------------------------------------------------------------------
ALTER TABLE Department
  ADD CONSTRAINT fk_department_head FOREIGN KEY (head_ID)
    REFERENCES Doctor (doctor_ID) ON UPDATE CASCADE ON DELETE SET NULL;

-- ---------------------------------------------------------------------
-- Derived attribute: Patient.age
-- ---------------------------------------------------------------------
CREATE VIEW v_patient AS
SELECT
  p.patient_ID,
  p.first_name,
  p.last_name,
  CONCAT(p.first_name, ' ', p.last_name)              AS full_name,
  p.date_of_birth,
  TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE())    AS age
FROM Patient p;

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
