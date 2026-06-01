# DBMS Lab Exam — Lab-wise Solution Queries

### NIT Srinagar | Sem 4 | MySQL

> **Important:** Run `dbms_lab_setup.sql` first so every database, table, and row exists.
> Each lab below starts with the correct `USE <db>;`. All queries use the **exact** table/column names from the setup script, so they throw no errors.
> Labs that **modify or delete data** are marked ⚠️ — re-run the setup script afterward to restore the original data.

---

# LAB1

**Database:** `sem4_basics` — CRUD operations, DEFAULT, ALTER (table `student`, `course`)

```sql
USE sem4_basics;
```

**1. Insert a single row** (data is preloaded, so use a fresh id to avoid a duplicate-key error)
```sql
INSERT INTO student (stud_id, stud_name, stud_age, c_id, course)
VALUES (10, 'ROHIT', 19, 3, 'B-TECH');
```

**2. View all records / specific columns**
```sql
SELECT * FROM student;
SELECT stud_name, course FROM student;
SELECT stud_age FROM student;
```

**3. Insert multiple rows**
```sql
INSERT INTO student (stud_id, stud_name, stud_age, c_id, course)
VALUES
(11, 'NEHA',  19, 2, 'B-TECH'),
(12, 'KARAN', 20, 1, 'B-TECH');
```

**4. DEFAULT keyword** (omit `course` → it auto-fills 'GENERAL')
```sql
INSERT INTO student (stud_id, stud_name, stud_age)
VALUES (13, 'TESTUSER', 19);
```

**5. UPDATE a single column**
```sql
UPDATE student SET stud_age = 18 WHERE stud_name = 'HARSHIT';
```

**6. UPDATE multiple columns**
```sql
UPDATE student SET stud_age = 17, stud_name = 'YASH' WHERE stud_id = 3;
```

**7. ALTER — add a new column** (run once)
```sql
ALTER TABLE student ADD COLUMN s_phone VARCHAR(15);
```

**8. ALTER — modify a column to NOT NULL**
```sql
ALTER TABLE student MODIFY COLUMN stud_age INT NOT NULL;
```

---

# LAB2

**Database:** `sem4_basics` — Retrieve, Delete, Foreign Key, JOIN

```sql
USE sem4_basics;
```

**1. Retrieve selected columns with a filter**
```sql
SELECT stud_name, stud_age, course FROM student WHERE stud_name = 'PRINCE';
```

**2. ⚠️ DELETE a record**
```sql
DELETE FROM student WHERE stud_name = 'RAKESH';
```

**3. The course / student tables are already linked by a FOREIGN KEY** (`student.c_id → course.cid`). This is the schema answer:
```sql
-- (already created by the setup script)
-- CREATE TABLE student ( ..., FOREIGN KEY (c_id) REFERENCES course(cid) );
```

**4. Main task — fetch each student's course name using JOIN + foreign key**
```sql
SELECT student.stud_name, course.cname
FROM student
JOIN course ON student.c_id = course.cid;
```

---

# LAB3

**Database:** `sem4_work` — CRUD on the 6 university tables + DISTINCT

```sql
USE sem4_work;
```

**1. The six tables (Departments, Employees, Students, Courses, Enrollments, Medical_Records) are already created and populated by the setup script.** Verify any of them:
```sql
SELECT * FROM Departments;
SELECT * FROM Students;
```

**2. Main task — use DISTINCT to isolate the unique city names** (several students share a city)
```sql
SELECT DISTINCT Scity FROM Students;
```

**3. (Bonus) Read a specific student's details**
```sql
SELECT Sname, Scity, DeptID FROM Students WHERE StudentID = 1;
```

---

# LAB4

**Database:** `sem4_work1` — parent/child tables, ALTER, JOIN, aggregate

```sql
USE sem4_work1;
```

**1. The parent tables (`student`, `course`) and child table (`enrollement`, two FKs) are already created and populated.**

**2. ALTER — add a column** (run once)
```sql
ALTER TABLE enrollement ADD COLUMN github_uname VARCHAR(100);
```

**3. UPDATE records**
```sql
UPDATE enrollement SET payment = 89000 WHERE s_id = 4;

-- after the ALTER above:
UPDATE enrollement SET github_uname = 'HarshitKamriya' WHERE s_id = 1;
```

**4. Retrieve students whose payment is greater than 9000**
```sql
SELECT s_id FROM enrollement WHERE payment > 9000;
```

**5. Display student name, course name, and enrollment date (JOIN of all 3 tables)**
```sql
SELECT student.s_name, course.c_name, enrollement.e_date
FROM enrollement
JOIN student ON enrollement.s_id = student.s_id
JOIN course  ON enrollement.c_id = course.c_id;
```

**6. Calculate total revenue (aggregate function)**
```sql
SELECT SUM(payment) AS TotalRevenue FROM enrollement;
```

---

# LAB5  ⚠️ (this whole lab modifies/deletes data — re-run setup afterwards)

**Database:** `sem4_work1` — Foreign-key delete actions (CASCADE / SET NULL) + aggregates

```sql
USE sem4_work1;
```

**Q1 — Safely delete course 101 with a plain (RESTRICT) foreign key → delete child rows first, then the parent**
```sql
DELETE FROM enrollement WHERE c_id = 101;   -- child first
DELETE FROM course      WHERE c_id = 101;   -- then parent
```

**Q2 — Make the system auto-delete enrollments when a course is deleted → `ON DELETE CASCADE`**
```sql
-- Drop the existing auto-named FK on c_id and re-add it with CASCADE
ALTER TABLE enrollement DROP FOREIGN KEY enrollement_ibfk_2;

ALTER TABLE enrollement
ADD CONSTRAINT fk_cid FOREIGN KEY (c_id) REFERENCES course(c_id)
ON DELETE CASCADE;

-- Now deleting a course auto-removes its enrollments:
DELETE FROM course WHERE c_id = 102;
SELECT * FROM enrollement;   -- rows with c_id = 102 are gone automatically
```

**Q3 — Keep the enrollment row but blank the student when a student is deleted → `ON DELETE SET NULL`**
```sql
-- Drop the existing auto-named FK on s_id and re-add it with SET NULL
ALTER TABLE enrollement DROP FOREIGN KEY enrollement_ibfk_1;

ALTER TABLE enrollement
ADD CONSTRAINT fk_sid FOREIGN KEY (s_id) REFERENCES student(s_id)
ON DELETE SET NULL;

-- Now deleting a student sets s_id to NULL in enrollement (row kept):
DELETE FROM student WHERE s_id = 1;
SELECT * FROM enrollement;   -- rows that had s_id = 1 now show NULL
```

> Tip: `SHOW CREATE TABLE enrollement;` reveals the exact foreign-key constraint names if `enrollement_ibfk_1/2` differ on your machine.

**Q4 — Aggregate functions**
```sql
SELECT COUNT(s_id)  AS TotalEnrollments FROM enrollement;
SELECT SUM(payment) AS TotalPayment     FROM enrollement;
SELECT AVG(payment) AS AvgPayment       FROM enrollement;
SELECT MAX(payment) AS HighestPayment   FROM enrollement;
SELECT MIN(payment) AS LowestPayment    FROM enrollement;

-- youngest student is in sem4_work (Students table):
-- USE sem4_work;  SELECT Sname, Sage FROM Students ORDER BY Sage ASC LIMIT 1;
```

---

# LAB6

**Database:** `sem4_work` — GROUP BY, HAVING, JOIN, ORDER BY (Departments + Employees)

```sql
USE sem4_work;
```

**Q1 — Total salary payout for each department**
```sql
SELECT DeptID, SUM(Salary) AS TotalPayout
FROM Employees
GROUP BY DeptID;
```

**Q2 — Departments whose total salary payout is more than 1 lakh**
```sql
SELECT Departments.DeptName, SUM(Employees.Salary) AS TotalPayout
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING SUM(Employees.Salary) > 100000;
```

**Q3 — Departments whose average salary is over 80k**
```sql
SELECT Departments.DeptName, AVG(Employees.Salary) AS AvgSalary
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING AVG(Employees.Salary) > 80000;
```

**Q4 — Same as Q3 but sorted from highest to lowest salary**
```sql
SELECT Departments.DeptID, Departments.DeptName, AVG(Employees.Salary) AS AvgSalary
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING AVG(Employees.Salary) > 80000
ORDER BY AvgSalary DESC;
```

---

# LAB7

**Database:** `sem4_dbms` — subqueries, IN, ANY (student, employee1, employee2, supplier, parts, catalog)

```sql
USE sem4_dbms;
```

**Q2 — sid of student who scored the highest marks**
```sql
SELECT sid FROM student
WHERE marks = (SELECT MAX(marks) FROM student);
```

**Q3 — sid of student who scored the second-highest marks**
```sql
SELECT sid FROM student
WHERE marks = (
    SELECT MAX(marks) FROM student
    WHERE marks != (SELECT MAX(marks) FROM student)
);
```

**Q4a — departments whose average salary is higher than the company-wide average**
```sql
SELECT dname FROM employee1
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1);
```

**Q4b — departments where the male average salary beats the company-wide male average**
```sql
SELECT dname FROM employee1
WHERE gender = 'M'
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1 WHERE gender = 'M');
```

**Q6 — sid of suppliers who supplied some red part**
```sql
SELECT sid FROM catalog
WHERE pid IN (SELECT pid FROM parts WHERE color = 'red');
```

**Q7 — eids whose salary is greater than ANY employee's salary in dept 5**
```sql
SELECT eid, ename FROM employee2
WHERE salary > ANY (SELECT salary FROM employee2 WHERE deptid = 5);
```

---

# LAB8

**Database:** `sem4_dbms` — EXISTS / NOT EXISTS, EXCEPT, relational division, IS NULL, LIKE

```sql
USE sem4_dbms;
```

**Q1 — sids of suppliers who supplied some red part (two ways)**
```sql
-- using IN
SELECT sid FROM catalog
WHERE pid IN (SELECT pid FROM parts WHERE color = 'red');

-- using EXISTS (correlated)
SELECT sid FROM catalog c
WHERE EXISTS (SELECT * FROM parts p WHERE c.pid = p.pid AND p.color = 'red');
```

**Q2 — parts not supplied by any supplier (two ways)**
```sql
-- using NOT IN
SELECT pid FROM parts
WHERE pid NOT IN (SELECT pid FROM catalog);

-- using NOT EXISTS
SELECT pid FROM parts p
WHERE NOT EXISTS (SELECT * FROM catalog c WHERE c.pid = p.pid);
```

**Q3 — sids of suppliers who supplied a proper subset of parts (EXISTS … EXCEPT)**
```sql
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE EXISTS (
    SELECT pid FROM parts
    EXCEPT
    SELECT c2.pid FROM catalog c2 WHERE c2.sid = c1.sid
);
```

**Q4 — sids of suppliers who supplied ALL parts (two ways)**
```sql
-- using nested NOT EXISTS (relational division)
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts p
    WHERE NOT EXISTS (
        SELECT * FROM catalog c2 WHERE c2.sid = c1.sid AND c2.pid = p.pid
    )
);

-- using NOT EXISTS with EXCEPT
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts
    EXCEPT
    SELECT c2.pid FROM catalog c2 WHERE c2.sid = c1.sid
);
```

**Q5 — sids of suppliers whose rating > 10 AND who supply every red part**
```sql
SELECT s.sid
FROM supplier s
WHERE s.rating > 10
  AND NOT EXISTS (
      SELECT pid FROM parts p
      WHERE p.color = 'red'
        AND NOT EXISTS (
            SELECT * FROM catalog c WHERE c.sid = s.sid AND c.pid = p.pid
        )
  );
```

**Q6 — comparison with NULL (IS NULL / IS NOT NULL)**
```sql
SELECT * FROM supplier WHERE sname IS NOT NULL;
SELECT * FROM supplier WHERE sname IS NULL;
```

**Q7 — pattern matching (LIKE / NOT LIKE)**
```sql
SELECT * FROM supplier WHERE sname LIKE 'H%';
SELECT * FROM supplier WHERE sname NOT LIKE 'H%';
```

---

# LAB9

**Database:** `sem4_work` — all JOIN types, nested queries, self-join, triggers
*(Original assignment used names like `Name`, `City`, `DepartmentID`. The real columns are `Sname`, `Scity`, `DeptID`, `DeptName` — corrected below.)*

```sql
USE sem4_work;
```

### Part 1 — Joins & Aggregations

**Q1 — High attendance analysis (INNER JOIN + HAVING), avg attendance > 80, sorted desc**
```sql
SELECT s.Sname,
       COUNT(e.CourseID) AS TotalCourses,
       AVG(e.Attendance) AS AvgAttendance
FROM Students s
INNER JOIN Enrollments e ON s.StudentID = e.StudentID
GROUP BY s.StudentID, s.Sname
HAVING AVG(e.Attendance) > 80
ORDER BY AvgAttendance DESC;
```

**Q2 — Student registration ledger (LEFT JOIN; students with no enrollment still appear)**
```sql
SELECT s.Sname, c.Title, e.Grade
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c     ON e.CourseID  = c.CourseID;
```

**Q3 — Course roster audit (RIGHT JOIN; courses with no students still appear)**
```sql
SELECT c.Title, s.Sname
FROM Students s
RIGHT JOIN Enrollments e ON s.StudentID = e.StudentID
RIGHT JOIN Courses c     ON e.CourseID  = c.CourseID;
```

**Q4 — Department headcount (LEFT JOIN + GROUP BY; zero counts included, sorted desc)**
```sql
SELECT d.DeptName, COUNT(s.StudentID) AS StudentCount
FROM Departments d
LEFT JOIN Students s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName
ORDER BY StudentCount DESC;
```

### Part 2 — Nested Queries & Self Joins

**Q5 — Students taking more courses than the university-wide average (nested subquery)**
```sql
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
```

**Q6 — Pairs of students in the same city (self-join, no self-pairs, no duplicates)**
```sql
SELECT a.Sname AS StudentA, b.Sname AS StudentB, a.Scity AS City
FROM Students a
JOIN Students b ON a.Scity = b.Scity AND a.StudentID < b.StudentID;
```

**Q7 — Link Students and Departments automatically (NATURAL JOIN on shared DeptID)**
```sql
SELECT *
FROM Students
NATURAL JOIN Departments;
```

**Q8 — Master roster of all students and all departments (FULL OUTER JOIN via UNION)**
```sql
SELECT s.Sname, d.DeptName
FROM Students s
LEFT JOIN Departments d ON s.DeptID = d.DeptID
UNION
SELECT s.Sname, d.DeptName
FROM Students s
RIGHT JOIN Departments d ON s.DeptID = d.DeptID;
```

### Part 3 — Triggers

> The setup script already created these four triggers. Each block below starts with `DROP TRIGGER IF EXISTS` so you can re-create them in the exam without an "already exists" error.

**Trigger 1 — Maintain course-capacity tracker (AFTER INSERT)**
```sql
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
```

**Trigger 2 — Enforce maximum course capacity (BEFORE INSERT, SIGNAL)**
```sql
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
```

**Trigger 3 — Prevent duplicate course enrollments (BEFORE INSERT, SIGNAL)**
```sql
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
```

**Trigger 4 — Student major audit trail (AFTER UPDATE)**
```sql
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
```

**Test the triggers (optional):**
```sql
-- Trigger 1 fires (CourseCapacity for 303 goes 1 → 2):
INSERT INTO Enrollments VALUES (406, 201, 303, 'B+', 82.0);

-- Trigger 3 fires (duplicate → error raised):
-- INSERT INTO Enrollments VALUES (407, 201, 303, 'A', 90.0);

-- Trigger 4 fires (logs a row into MajorHistory):
UPDATE Students SET Major = 'Data Science' WHERE StudentID = 201;
SELECT * FROM MajorHistory;
```

---

## Lab → Database quick map

| Lab | Database | Focus |
|-----|----------|-------|
| LAB1 | `sem4_basics` | CRUD, DEFAULT, ALTER |
| LAB2 | `sem4_basics` | DELETE, FOREIGN KEY, JOIN |
| LAB3 | `sem4_work` | CRUD on 6 tables, DISTINCT |
| LAB4 | `sem4_work1` | ALTER, JOIN, SUM |
| LAB5 | `sem4_work1` | ON DELETE CASCADE / SET NULL, aggregates ⚠️ |
| LAB6 | `sem4_work` | GROUP BY, HAVING, ORDER BY |
| LAB7 | `sem4_dbms` | subqueries, IN, ANY |
| LAB8 | `sem4_dbms` | EXISTS, EXCEPT, division, IS NULL, LIKE |
| LAB9 | `sem4_work` | all JOINs, self-join, nested, triggers |

*Good luck!*
