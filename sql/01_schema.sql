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
