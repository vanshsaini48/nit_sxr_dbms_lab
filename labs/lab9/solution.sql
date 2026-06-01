-- ============================================================
-- LAB 9 — All Joins, Nested Queries, Self-Join & Triggers
-- Database: sem4_work
-- ============================================================
USE sem4_work;

-- ===================== PART 1: JOINS & AGGREGATIONS =====================

-- Q1: INNER JOIN + HAVING, avg attendance > 80, sorted desc
SELECT s.Sname,
       COUNT(e.CourseID) AS TotalCourses,
       AVG(e.Attendance) AS AvgAttendance
FROM Students s
INNER JOIN Enrollments e ON s.StudentID = e.StudentID
GROUP BY s.StudentID, s.Sname
HAVING AVG(e.Attendance) > 80
ORDER BY AvgAttendance DESC;

-- Q2: LEFT JOIN - student registration ledger
SELECT s.Sname, c.Title, e.Grade
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c     ON e.CourseID  = c.CourseID;

-- Q3: RIGHT JOIN - course roster audit
SELECT c.Title, s.Sname
FROM Students s
RIGHT JOIN Enrollments e ON s.StudentID = e.StudentID
RIGHT JOIN Courses c     ON e.CourseID  = c.CourseID;

-- Q4: LEFT JOIN + GROUP BY - department headcount, sorted desc
SELECT d.DeptName, COUNT(s.StudentID) AS StudentCount
FROM Departments d
LEFT JOIN Students s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName
ORDER BY StudentCount DESC;

-- ===================== PART 2: NESTED & SELF JOINS =====================

-- Q5: students taking more courses than the university-wide average
SELECT s.Sname
FROM Students s
WHERE (
    SELECT COUNT(*) FROM Enrollments e WHERE e.StudentID = s.StudentID
) > (
    SELECT AVG(EnrollCount) FROM (
        SELECT COUNT(*) AS EnrollCount
        FROM Enrollments
        GROUP BY StudentID
    ) AS AvgSub
);

-- Q6: self-join - pairs of students in the same city
SELECT a.Sname AS StudentA, b.Sname AS StudentB, a.Scity AS City
FROM Students a
JOIN Students b ON a.Scity = b.Scity AND a.StudentID < b.StudentID;

-- Q7: NATURAL JOIN on the shared DeptID column
SELECT *
FROM Students
NATURAL JOIN Departments;

-- Q8: FULL OUTER JOIN (emulated with UNION)
SELECT s.Sname, d.DeptName
FROM Students s
LEFT JOIN Departments d ON s.DeptID = d.DeptID
UNION
SELECT s.Sname, d.DeptName
FROM Students s
RIGHT JOIN Departments d ON s.DeptID = d.DeptID;

-- ===================== PART 3: TRIGGERS =====================
-- (DROP IF EXISTS first so they can be re-created without error)

-- T1: AFTER INSERT - maintain course-capacity tracker
DROP TRIGGER IF EXISTS trg_after_enrollment_insert;
DELIMITER $$
CREATE TRIGGER trg_after_enrollment_insert
AFTER INSERT ON Enrollments
FOR EACH ROW
BEGIN
    UPDATE CourseCapacity
    SET CurrentCount = CurrentCount + 1
    WHERE CourseID = NEW.CourseID;
END$$
DELIMITER ;

-- T2: BEFORE INSERT - enforce maximum course capacity
DROP TRIGGER IF EXISTS trg_before_enrollment_capacity_check;
DELIMITER $$
CREATE TRIGGER trg_before_enrollment_capacity_check
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    DECLARE v_current INT;
    DECLARE v_max INT;
    SELECT CurrentCount, MaxCapacity INTO v_current, v_max
    FROM CourseCapacity WHERE CourseID = NEW.CourseID;
    IF v_current >= v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment failed: course has reached maximum capacity.';
    END IF;
END$$
DELIMITER ;

-- T3: BEFORE INSERT - prevent duplicate enrollments
DROP TRIGGER IF EXISTS trg_before_enrollment_duplicate_check;
DELIMITER $$
CREATE TRIGGER trg_before_enrollment_duplicate_check
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    DECLARE v_exists INT;
    SELECT COUNT(*) INTO v_exists
    FROM Enrollments
    WHERE StudentID = NEW.StudentID AND CourseID = NEW.CourseID;
    IF v_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment failed: student is already enrolled in this course.';
    END IF;
END$$
DELIMITER ;

-- T4: AFTER UPDATE - student major audit trail
DROP TRIGGER IF EXISTS trg_after_student_major_update;
DELIMITER $$
CREATE TRIGGER trg_after_student_major_update
AFTER UPDATE ON Students
FOR EACH ROW
BEGIN
    IF NOT (OLD.Major <=> NEW.Major) THEN
        INSERT INTO MajorHistory (StudentID, OldMajor, NewMajor, ChangedAt)
        VALUES (OLD.StudentID, OLD.Major, NEW.Major, NOW());
    END IF;
END$$
DELIMITER ;

-- ---- optional trigger tests ----
-- INSERT INTO Enrollments VALUES (406, 201, 303, 'B+', 82.0);  -- T1 increments capacity
-- UPDATE Students SET Major = 'Data Science' WHERE StudentID = 201;  -- T4 logs history
-- SELECT * FROM MajorHistory;
