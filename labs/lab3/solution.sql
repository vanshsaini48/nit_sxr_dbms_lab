-- ============================================================
-- LAB 3 — CRUD on a University Schema & DISTINCT
-- Database: sem4_work
-- The 6 tables are created and populated by the setup script.
-- ============================================================
USE sem4_work;

-- 1. Read examples
SELECT * FROM Departments;
SELECT * FROM Students;

-- (Update / Delete examples)
UPDATE Students SET Scity = 'Jaipur' WHERE StudentID = 4;
-- DELETE FROM Students WHERE StudentID = 10;   -- (FK-safe: no child rows)

-- 2. Main task: isolate the unique city names with DISTINCT
SELECT DISTINCT Scity FROM Students;
