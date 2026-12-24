-- Name: Riya Rani
-- Roll Number (ERP): RU-25-11190
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic
-- Run with psql:  psql -U postgres -d dbms_lab -a -f Unit_1_Q1_2.sql

DROP SCHEMA IF EXISTS q1_2 CASCADE;
CREATE SCHEMA q1_2;
SET search_path TO q1_2;

CREATE TABLE patient (patient_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, dob DATE NOT NULL, phone VARCHAR(15) UNIQUE);
CREATE TABLE doctor (doctor_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, specialization VARCHAR(50) NOT NULL);
CREATE TABLE appointment (appt_id INT PRIMARY KEY, patient_id INT NOT NULL REFERENCES patient,
  doctor_id INT NOT NULL REFERENCES doctor, appt_time TIMESTAMP NOT NULL,
  status VARCHAR(10) NOT NULL DEFAULT 'Booked' CHECK (status IN ('Booked','Done','Cancelled')),
  UNIQUE (doctor_id, appt_time));
CREATE TABLE prescription (presc_id INT PRIMARY KEY, appt_id INT NOT NULL REFERENCES appointment,
  medicine VARCHAR(50) NOT NULL, dosage VARCHAR(50) NOT NULL);
CREATE TABLE bill (bill_id INT PRIMARY KEY, appt_id INT NOT NULL UNIQUE REFERENCES appointment,
  amount NUMERIC(8,2) NOT NULL CHECK (amount >= 0), paid BOOLEAN NOT NULL DEFAULT FALSE);

-- Sample instance
INSERT INTO patient VALUES (1,'Ravi','1990-05-10','9100000001'),(2,'Sana','2001-08-21','9100000002');
INSERT INTO doctor VALUES (1,'Dr. Mehta','General'),(2,'Dr. Khan','Dental');
INSERT INTO appointment VALUES (1,1,1,'2026-12-01 10:00','Done'),(2,2,2,'2026-12-01 11:00','Booked');
INSERT INTO prescription VALUES (1,1,'Paracetamol','As directed by doctor');
INSERT INTO bill VALUES (1,1,500,TRUE);

SELECT a.appt_id, p.name AS patient, d.name AS doctor, a.status
FROM appointment a JOIN patient p USING (patient_id) JOIN doctor d USING (doctor_id) ORDER BY 1;

-- Schema (structure), as opposed to instance (rows)
SELECT table_name, column_name, data_type FROM information_schema.columns
WHERE table_schema = 'q1_2' ORDER BY table_name, ordinal_position;

-- Consistency: this double booking must fail
INSERT INTO appointment VALUES (3,1,1,'2026-12-01 10:00','Booked');

-- Recovery: rolled back change is not kept
BEGIN;
UPDATE bill SET amount = 0 WHERE bill_id = 1;
ROLLBACK;
SELECT * FROM bill;
