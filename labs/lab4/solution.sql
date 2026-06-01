-- ============================================================
-- LAB 4 — Parent/Child Tables, ALTER, JOIN & Aggregate
-- Database: sem4_work1   (student, course, enrollement)
-- Tables + data created by the setup script.
-- ============================================================
USE sem4_work1;

-- 4. ALTER - add a column (run once) + UPDATE records
ALTER TABLE enrollement ADD COLUMN github_uname VARCHAR(100);
UPDATE enrollement SET payment = 89000 WHERE s_id = 4;
UPDATE enrollement SET github_uname = 'HarshitKamriya' WHERE s_id = 1;

-- 5. Students whose payment is greater than 9000
SELECT s_id FROM enrollement WHERE payment > 9000;

-- 6. Student name, course name, and enrollment date (JOIN of all 3 tables)
SELECT student.s_name, course.c_name, enrollement.e_date
FROM enrollement
JOIN student ON enrollement.s_id = student.s_id
JOIN course  ON enrollement.c_id = course.c_id;

-- 7. Total revenue (aggregate)
SELECT SUM(payment) AS TotalRevenue FROM enrollement;
