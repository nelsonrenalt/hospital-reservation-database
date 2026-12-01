-- =====================================================================
--  Hospital Reservation System - Example Queries
-- =====================================================================
USE hospital_reservation;

-- Q1. Patient list with computed age (derived attribute) and all phone numbers
SELECT v.patient_ID,
       v.full_name,
       v.age,
       GROUP_CONCAT(ph.phone_number ORDER BY ph.phone_number SEPARATOR ', ') AS phone_numbers
FROM v_patient v
LEFT JOIN Phone ph ON ph.patient_ID = v.patient_ID
GROUP BY v.patient_ID, v.full_name, v.age
ORDER BY v.patient_ID;

-- Q2. Weekly practice schedule with doctor and department
SELECT ps.day,
       ps.start_time,
       ps.end_time,
       d.doctor_name,
       d.specialization,
       d.department_name
FROM Practice_Schedule ps
JOIN Doctor d ON d.doctor_ID = ps.doctor_ID
ORDER BY FIELD(ps.day, 'Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'),
         ps.start_time;

-- Q3. Each department with its floor, head doctor, and number of doctors
SELECT dep.department_name,
       dep.floor_location,
       head.doctor_name          AS head_of_department,
       COUNT(doc.doctor_ID)      AS total_doctors
FROM Department dep
LEFT JOIN Doctor head ON head.doctor_ID = dep.head_ID
LEFT JOIN Doctor doc  ON doc.department_name = dep.department_name
GROUP BY dep.department_name, dep.floor_location, head.doctor_name
ORDER BY dep.floor_location;

-- Q4. Upcoming (Booked) reservations with patient, doctor, and time slot
SELECT r.reservation_ID,
       r.reservation_date,
       ps.start_time,
       v.full_name     AS patient,
       d.doctor_name   AS doctor,
       r.complaint_description
FROM Reservation r
JOIN v_patient v          ON v.patient_ID   = r.patient_ID
JOIN Practice_Schedule ps ON ps.practice_ID = r.practice_ID
JOIN Doctor d             ON d.doctor_ID    = ps.doctor_ID
WHERE r.reservation_status = 'Booked'
ORDER BY r.reservation_date, ps.start_time;

-- Q5. Full medical history of one patient
SELECT r.reservation_date,
       d.doctor_name,
       d.specialization,
       mr.diagnosis,
       COALESCE(mr.prescribed_medication, '-') AS prescribed_medication
FROM Medical_Record mr
JOIN Reservation r        ON r.reservation_ID = mr.reservation_ID
JOIN Practice_Schedule ps ON ps.practice_ID   = r.practice_ID
JOIN Doctor d             ON d.doctor_ID      = ps.doctor_ID
WHERE r.patient_ID = 'PAT002'
ORDER BY r.reservation_date;

-- Q6. Doctor workload: reservations per status
SELECT d.doctor_name,
       SUM(r.reservation_status = 'Completed') AS completed,
       SUM(r.reservation_status = 'Booked')    AS booked,
       SUM(r.reservation_status = 'Cancelled') AS cancelled,
       COUNT(r.reservation_ID)                 AS total
FROM Doctor d
LEFT JOIN Practice_Schedule ps ON ps.doctor_ID  = d.doctor_ID
LEFT JOIN Reservation r        ON r.practice_ID = ps.practice_ID
GROUP BY d.doctor_ID, d.doctor_name
ORDER BY total DESC, d.doctor_name;

-- Q7. Referral network (unary relationship): who refers to whom
SELECT a.doctor_name AS referring_doctor,
       b.doctor_name AS referred_to,
       b.specialization
FROM Referral rf
JOIN Doctor a ON a.doctor_ID = rf.referring_doctor_ID
JOIN Doctor b ON b.doctor_ID = rf.referred_doctor_ID
ORDER BY a.doctor_name, b.doctor_name;

-- Q8. Doctors with no active practice schedule (e.g. on leave)
SELECT d.doctor_ID, d.doctor_name, d.department_name
FROM Doctor d
WHERE NOT EXISTS (SELECT 1 FROM Practice_Schedule ps WHERE ps.doctor_ID = d.doctor_ID);

-- Q9. Completed reservations that are still missing a medical record (data-quality check)
SELECT r.reservation_ID, r.reservation_date, r.patient_ID
FROM Reservation r
LEFT JOIN Medical_Record mr ON mr.reservation_ID = r.reservation_ID
WHERE r.reservation_status = 'Completed'
  AND mr.record_ID IS NULL;

-- Q10. Registered patients who have never made a reservation
SELECT v.patient_ID, v.full_name
FROM v_patient v
WHERE v.patient_ID NOT IN (SELECT patient_ID FROM Reservation);
