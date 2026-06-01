-- ============================================================
-- LAB 5 — Foreign-Key Delete Actions & Aggregates
-- Database: sem4_work1
-- WARNING: destructive. Re-run setup/dbms_lab_setup.sql to reset.
-- Run ONE scenario at a time, resetting between scenarios.
-- ============================================================
USE sem4_work1;

-- ----- Q1: safely delete course 101 with a plain (RESTRICT) FK -----
-- delete child rows first, then the parent
DELETE FROM enrollement WHERE c_id = 101;
DELETE FROM course      WHERE c_id = 101;

-- ----- Q2: auto-delete enrollments when a course is deleted -> CASCADE -----
ALTER TABLE enrollement DROP FOREIGN KEY enrollement_ibfk_2;
ALTER TABLE enrollement
  ADD CONSTRAINT fk_cid FOREIGN KEY (c_id) REFERENCES course(c_id)
  ON DELETE CASCADE;
DELETE FROM course WHERE c_id = 102;        -- enrollments with c_id=102 vanish
SELECT * FROM enrollement;

-- ----- Q3: keep enrollment but null the student -> SET NULL -----
ALTER TABLE enrollement DROP FOREIGN KEY enrollement_ibfk_1;
ALTER TABLE enrollement
  ADD CONSTRAINT fk_sid FOREIGN KEY (s_id) REFERENCES student(s_id)
  ON DELETE SET NULL;
DELETE FROM student WHERE s_id = 1;         -- rows with s_id=1 now show NULL
SELECT * FROM enrollement;
-- Tip: SHOW CREATE TABLE enrollement;  reveals the exact FK names.

-- ----- Q4: aggregate functions -----
SELECT COUNT(s_id)  AS TotalEnrollments FROM enrollement;
SELECT SUM(payment) AS TotalPayment     FROM enrollement;
SELECT AVG(payment) AS AvgPayment       FROM enrollement;
SELECT MAX(payment) AS HighestPayment   FROM enrollement;
SELECT MIN(payment) AS LowestPayment    FROM enrollement;

-- youngest student (Students table lives in sem4_work):
-- USE sem4_work; SELECT Sname, Sage FROM Students ORDER BY Sage ASC LIMIT 1;
