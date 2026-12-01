# 🏥 Hospital Reservation System — Database Design & SQL

A relational database for a **hospital outpatient reservation system**. Patients book a doctor's practice slot, doctors belong to and lead departments, doctors refer patients to each other, and every completed visit produces a medical record.

The project goes from **conceptual modelling** (entities, attribute types, cardinality, participation) to a **Crow's Foot ERD** and a fully working **MySQL/MariaDB implementation** with sample data and analytical queries.

> Assessment — **Database Technology (COMP6799001)**, BINUS University, Odd Semester 2026/2027. Individual work.

---

## 🗺️ Entity Relationship Diagram

<p align="center">
  <img src="docs/erd.png" alt="Hospital Reservation ERD (Crow's Foot notation)" width="100%">
</p>

### Entities

| Entity | Purpose | Key design notes |
|--------|---------|------------------|
| **Patient** | Registered patients | `patient_name` is **composite** (first/last name); `age` is **derived** (computed, not stored) |
| **Phone** | Patient phone numbers | Resolves the **multivalued** phone attribute; composite PK `(phone_number, patient_ID)` |
| **Doctor** | Doctors and their specialisation | Works in exactly one department |
| **Department** | Hospital departments and floor | `head_ID` is a **UNIQUE FK** to Doctor (1:1 "heads") |
| **Referral** | Doctor-to-doctor referrals | **Unary M:N** relationship on Doctor |
| **Practice_Schedule** | A doctor's weekly practice slot | Day, start and end time |
| **Reservation** | A patient's booking for a slot | Status: `Booked`, `Completed`, `Cancelled` |
| **Medical_Record** | Diagnosis and prescription | **1:1** with Reservation (`reservation_ID` is UNIQUE) |

### Relationships

| Relationship | Cardinality | Participation |
|--------------|:-----------:|---------------|
| Patient – Phone | 1 : N | Both *total* (every patient has at least one contact number) |
| Patient – Reservation | 1 : N | Patient *partial* (may never book) · Reservation *total* |
| Reservation – Medical_Record | 1 : 1 | Reservation *partial* (only completed visits) · Record *total* |
| Practice_Schedule – Reservation | 1 : N | Schedule *partial* (a slot can be empty) · Reservation *total* |
| Doctor – Practice_Schedule | 1 : N | Doctor *partial* (a doctor on leave has no schedule) · Schedule *total* |
| Department – Doctor (*works*) | 1 : N | Both *total* |
| Department – Doctor (*heads*) | 1 : 1 | Department *total* · Doctor *partial* |
| Doctor – Doctor (*refers*) | M : N (unary) | Both *partial* |

The full justification for each choice (in Bahasa Indonesia) is in [`docs/Assessment-ERD-Design.docx`](docs/Assessment-ERD-Design.docx).

---

## 🛠️ SQL Implementation

| File | Contents |
|------|----------|
| [`sql/01_schema.sql`](sql/01_schema.sql) | `CREATE DATABASE`, 8 tables, primary/foreign/unique keys, CHECK constraints, and the `v_patient` view |
| [`sql/02_seed.sql`](sql/02_seed.sql) | Fictional sample data: 5 departments, 8 doctors, 10 schedules, 8 patients, 12 reservations, 7 medical records |
| [`sql/03_queries.sql`](sql/03_queries.sql) | 10 example queries (joins, aggregation, `NOT EXISTS`, data-quality checks) |
| [`sql/hospital_reservation_full.sql`](sql/hospital_reservation_full.sql) | Schema + data in one file, for a one-click phpMyAdmin import |

### Implementation highlights

- **Circular foreign key.** Doctor references Department and Department references Doctor (head). The `head_ID` constraint is added afterwards with `ALTER TABLE`, and the seed script inserts departments, then doctors, then assigns heads. In the ERD every department must have a head (`head_ID` NOT NULL); in SQL the column is nullable only so this two-step insert can work.
- **Derived attribute.** `age` is never stored; the `v_patient` view computes it with `TIMESTAMPDIFF(YEAR, date_of_birth, CURDATE())`, so it is always correct.
- **Integrity rules as constraints.**
  - a doctor cannot refer to themselves: `CHECK (referring_doctor_ID <> referred_doctor_ID)`
  - a practice slot must end after it starts, on a valid weekday
  - reservation status must be `Booked`, `Completed` or `Cancelled`
  - one medical record per reservation (`UNIQUE`)
- **Referential actions.** `ON DELETE CASCADE` for dependent data (phones, referrals) and `RESTRICT` where history must be kept (reservations, records).
- **Realistic sample data.** Every reservation date falls on the weekday of its practice slot. One doctor is on leave (no schedule) and one patient has never booked, so the partial participations are visible in the data.

### Example queries

| # | Question answered |
|---|-------------------|
| Q1 | Patients with computed age and all phone numbers (`GROUP_CONCAT`) |
| Q2 | Weekly practice timetable by doctor and department |
| Q3 | Departments with floor, head of department, and number of doctors |
| Q4 | Upcoming booked reservations with patient, doctor, and time slot |
| Q5 | Full medical history of a patient |
| Q6 | Doctor workload by reservation status |
| Q7 | Referral network between doctors (self-join) |
| Q8 | Doctors without an active schedule (on leave) |
| Q9 | Completed visits missing a medical record (data-quality check) |
| Q10 | Registered patients who never booked |

---

## 🚀 How to Run

**phpMyAdmin (XAMPP):** open *Import*, choose `sql/hospital_reservation_full.sql`, then click *Go*. Run the queries from `sql/03_queries.sql` in the *SQL* tab.

**MySQL / MariaDB CLI:**

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed.sql
mysql -u root -p hospital_reservation < sql/03_queries.sql
```

> ⚠️ `01_schema.sql` starts with `DROP DATABASE IF EXISTS hospital_reservation`.

---

## 🧰 Skills Demonstrated

`SQL` · `MySQL / MariaDB` · Conceptual & Logical Data Modelling · ERD (Crow's Foot) · Normalisation of composite, multivalued & derived attributes · Constraints & Referential Integrity · Joins, Aggregation & Subqueries · Views

## 👤 Author

**Nelson Renalt Handoko**, Computer Science, BINUS University
