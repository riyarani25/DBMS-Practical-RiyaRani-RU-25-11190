-- Name: Riya Rani
-- Roll Number (ERP): RU-25-11190
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys and Integrity Constraints
-- Run with psql:  psql -U postgres -d dbms_lab -a -f Unit_2_Q2_2.sql

DROP SCHEMA IF EXISTS q2_2 CASCADE;
CREATE SCHEMA q2_2;
SET search_path TO q2_2;

CREATE TABLE student (student_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, email VARCHAR(80) NOT NULL UNIQUE);
CREATE TABLE subject (subject_id INT PRIMARY KEY, subject_code VARCHAR(10) NOT NULL UNIQUE, subject_name VARCHAR(50) NOT NULL);
CREATE TABLE exam (exam_id INT PRIMARY KEY, subject_id INT NOT NULL REFERENCES subject, exam_date DATE NOT NULL,
  max_marks INT NOT NULL CHECK (max_marks > 0), UNIQUE (subject_id, exam_date));
CREATE TABLE question (question_id INT PRIMARY KEY, exam_id INT NOT NULL REFERENCES exam,
  question_text VARCHAR(200) NOT NULL, correct_option CHAR(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
  marks INT NOT NULL CHECK (marks > 0));
CREATE TABLE student_response (student_id INT REFERENCES student, question_id INT REFERENCES question,
  chosen_option CHAR(1) CHECK (chosen_option IN ('A','B','C','D')), PRIMARY KEY (student_id, question_id));

INSERT INTO student VALUES (1,'Aman','aman@ex.com'),(2,'Neha','neha@ex.com');
INSERT INTO subject VALUES (1,'CS101','DBMS');
INSERT INTO exam VALUES (1,1,'2026-12-10',50);
INSERT INTO question VALUES (1,1,'Which key uniquely identifies a row?','A',2);
INSERT INTO student_response VALUES (1,1,'A'),(2,1,'B');
SELECT * FROM student_response ORDER BY student_id;

-- Invalid 1 (entity integrity): duplicate primary key
INSERT INTO student VALUES (1,'Ravi','ravi@ex.com');
-- Invalid 2 (referential integrity): student 99 does not exist
INSERT INTO student_response VALUES (99,1,'A');
-- Invalid 3 (domain integrity): option Z is not allowed
UPDATE student_response SET chosen_option = 'Z' WHERE student_id = 1;
-- Data is unchanged
SELECT * FROM student_response ORDER BY student_id;
