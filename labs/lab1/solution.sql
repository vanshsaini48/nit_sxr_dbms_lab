-- ============================================================
-- LAB 1 — Introduction to SQL (DDL & DML)
-- Database: sem4_basics   (table: student)
-- Run setup/dbms_lab_setup.sql first.
-- ============================================================
USE sem4_basics;

-- 1. Insert a single row (fresh id, since seed data is preloaded)
INSERT INTO student (stud_id, stud_name, stud_age, c_id, course)
VALUES (10, 'ROHIT', 19, 3, 'B-TECH');

-- 2. View all records / specific columns
SELECT * FROM student;
SELECT stud_name, course FROM student;
SELECT stud_age FROM student;

-- 3. Insert multiple rows
INSERT INTO student (stud_id, stud_name, stud_age, c_id, course)
VALUES
(11, 'NEHA',  19, 2, 'B-TECH'),
(12, 'KARAN', 20, 1, 'B-TECH');

-- 4. DEFAULT keyword (omit course -> auto-fills 'GENERAL')
INSERT INTO student (stud_id, stud_name, stud_age)
VALUES (13, 'TESTUSER', 19);

-- 5. UPDATE single column
UPDATE student SET stud_age = 18 WHERE stud_name = 'HARSHIT';

-- 6. UPDATE multiple columns
UPDATE student SET stud_age = 17, stud_name = 'YASH' WHERE stud_id = 3;

-- 7. ALTER - add a new column (run once)
ALTER TABLE student ADD COLUMN s_phone VARCHAR(15);

-- 8. ALTER - modify a column to NOT NULL
ALTER TABLE student MODIFY COLUMN stud_age INT NOT NULL;
