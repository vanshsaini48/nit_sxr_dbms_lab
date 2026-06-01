# DBMS Lab Exam — Complete Study Guide

### NIT Srinagar | Sem 4 | MySQL

---

> **How to use this doc:** Every section has the **syntax**, an **example using your own lab tables**, and a short **"why it works"** note. Viva questions are at the end.
> Before running any query, start with `USE <database_name>;`

---

## PART 1 — DDL (Data Definition Language)

DDL commands define, modify, and remove database structures. They auto-commit — you can't ROLLBACK them.

---

### 1.1 CREATE DATABASE & USE

```sql
CREATE DATABASE sem4_work;
USE sem4_work;
```

`CREATE DATABASE` makes a new schema. `USE` switches your session to it so every subsequent query runs against that database.

---

### 1.2 CREATE TABLE

```sql
CREATE TABLE Departments (
    DeptID   INT PRIMARY KEY,
    DeptName VARCHAR(100),
    Budget   DECIMAL(15,2),
    Capacity DECIMAL(10,2)
);
```

**Key points:**

- Every table needs at least one column.
- `PRIMARY KEY` = uniquely identifies each row; cannot be NULL.
- Data types you'll use most: `INT`, `VARCHAR(n)`, `DECIMAL(p,s)`, `FLOAT`, `DATE`, `DATETIME`.

---

### 1.3 CREATE TABLE with FOREIGN KEY

A foreign key links a child table to a parent table. The parent must already exist.

```sql
-- Parent must exist first
CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    Sname     VARCHAR(100),
    DeptID    INT,
    FOREIGN KEY (DeptID) REFERENCES Departments(DeptID)
);
```

**Why it works:** `DeptID` in Students can only hold values that already exist in `Departments.DeptID`. This enforces **referential integrity**.

---

### 1.4 ALTER TABLE

Used to change a table's structure after creation.

**Add a column:**
```sql
ALTER TABLE Students
ADD COLUMN Major VARCHAR(100);
```

**Modify a column's data type or constraint:**
```sql
ALTER TABLE Students
MODIFY COLUMN Sage INT NOT NULL;
```

**Drop a column:**
```sql
ALTER TABLE Students
DROP COLUMN Major;
```

**Add a foreign key constraint:**
```sql
ALTER TABLE enrollement
ADD CONSTRAINT fk_course
FOREIGN KEY (c_id) REFERENCES course(c_id)
ON DELETE CASCADE;
```

**Drop a foreign key constraint:**
```sql
-- First find the constraint name:
SHOW CREATE TABLE enrollement;

-- Then drop it:
ALTER TABLE enrollement
DROP CONSTRAINT enrollement_ibfk_2;
```

---

### 1.5 DROP & TRUNCATE

```sql
DROP TABLE student;       -- deletes table + all data permanently
DROP DATABASE geeks;      -- deletes entire database

TRUNCATE TABLE student;   -- deletes all rows but keeps the table structure
```

**DROP vs TRUNCATE vs DELETE:**

| Feature | DROP | TRUNCATE | DELETE |
|---------|------|----------|--------|
| Removes structure? | Yes | No | No |
| Removes data? | Yes | Yes | Yes (with WHERE) |
| Can use WHERE? | No | No | Yes |
| Can ROLLBACK? | No | No | Yes (if in a transaction) |
| Speed | Fast | Fast | Slower (row-by-row) |

---

### 1.6 DESCRIBE / SHOW CREATE TABLE

```sql
DESCRIBE Students;              -- shows column names, types, nullability, keys
SHOW CREATE TABLE enrollement;  -- shows the full CREATE statement including FK names
```

Use `SHOW CREATE TABLE` when you need to find the auto-generated foreign key constraint name before dropping it.

---

## PART 2 — DML (Data Manipulation Language)

DML commands manipulate the data inside tables.

---

### 2.1 INSERT

**Single row:**
```sql
INSERT INTO student (stud_id, stud_name, stud_age, c_id, course)
VALUES (1, 'HARSHIT', 19, 3, 'B-TECH');
```

**Multiple rows:**
```sql
INSERT INTO Departments (DeptID, DeptName, Building, HOD, Budget, Capacity)
VALUES
(1, 'Information Technology', 'IT Block', 'Dr. Sharma', 5000000.00, 500.00),
(2, 'Computer Science',      'CSE Block','Dr. Khan',   7400000.00, 500.00);
```

**Rule:** If a column has `NOT NULL` and no `DEFAULT`, you must supply a value. If it has `DEFAULT 'GENERAL'`, omitting it gives 'GENERAL'.

---

### 2.2 UPDATE

```sql
UPDATE enrollement
SET payment = 89000
WHERE s_id = 4;
```

**Update multiple columns:**
```sql
UPDATE student
SET stud_age = 17, stud_name = 'YASH'
WHERE stud_id = 3;
```

**Caution:** Without `WHERE`, every row gets updated.

---

### 2.3 DELETE

```sql
DELETE FROM student
WHERE stud_id = 6;
```

**Caution:** Without `WHERE`, every row is deleted (but table structure stays).

**FK conflict:** You cannot delete a parent row if a child row references it, unless you have `ON DELETE CASCADE` or `ON DELETE SET NULL`.

---

## PART 3 — Constraints

### Summary Table

| Constraint | Purpose | Example |
|------------|---------|---------|
| `PRIMARY KEY` | Unique + NOT NULL identifier | `StudentID INT PRIMARY KEY` |
| `FOREIGN KEY` | Links to another table's PK | `FOREIGN KEY (DeptID) REFERENCES Departments(DeptID)` |
| `NOT NULL` | Column cannot be empty | `Sname VARCHAR(100) NOT NULL` |
| `UNIQUE` | No duplicate values (NULL allowed) | `StudentID INT UNIQUE` |
| `DEFAULT` | Auto-fills if no value given | `course VARCHAR(50) DEFAULT 'GENERAL'` |
| `CHECK` | Validates a condition | `CHECK (Sage >= 0)` |

---

### 3.1 ON DELETE Actions (Lab 5)

When a parent row is deleted, what happens to child rows?

```sql
-- CASCADE: child rows are automatically deleted too
ALTER TABLE enrollement
ADD CONSTRAINT fk_cid
FOREIGN KEY (c_id) REFERENCES course(c_id)
ON DELETE CASCADE;

-- SET NULL: child FK column becomes NULL
ALTER TABLE enrollement
ADD CONSTRAINT fk_sid
FOREIGN KEY (s_id) REFERENCES student(s_id)
ON DELETE SET NULL;
```

**Example flow:**
```sql
-- With ON DELETE CASCADE on c_id:
DELETE FROM course WHERE c_id = 101;
-- All enrollement rows where c_id = 101 are automatically deleted

-- With ON DELETE SET NULL on s_id:
DELETE FROM student WHERE s_id = 1;
-- All enrollement rows where s_id = 1 now have s_id = NULL
```

**Other options:** `ON DELETE RESTRICT` (default — blocks deletion), `ON DELETE NO ACTION` (same as RESTRICT in MySQL).

---

## PART 4 — SELECT Queries & Filtering

---

### 4.1 Basic SELECT

```sql
-- All columns, all rows
SELECT * FROM Students;

-- Specific columns
SELECT Sname, Scity FROM Students;

-- With a condition
SELECT Sname, Sage FROM Students
WHERE Scity = 'Srinagar';
```

---

### 4.2 DISTINCT

Removes duplicate values from results.

```sql
SELECT DISTINCT Scity FROM Students;
```

From your 14 students, this returns the unique city list: Mandsaur, Mathura, Ranthambore, Kota, Samistipur, Srinagar, Delhi, Mumbai, Lucknow.

---

### 4.3 WHERE Clause Operators

| Operator | Meaning | Example |
|----------|---------|---------|
| `=` | Equal | `WHERE DeptID = 1` |
| `!=` or `<>` | Not equal | `WHERE branch != 'EC'` |
| `>`, `<`, `>=`, `<=` | Comparison | `WHERE Salary > 80000` |
| `AND` | Both true | `WHERE gender = 'M' AND salary > 50000` |
| `OR` | Either true | `WHERE DeptID = 1 OR DeptID = 2` |
| `NOT` | Negation | `WHERE NOT DeptID = 3` |
| `BETWEEN` | Range | `WHERE Salary BETWEEN 50000 AND 90000` |
| `IN` | Match a list | `WHERE DeptID IN (1, 2, 3)` |
| `IS NULL` | Check for NULL | `WHERE sname IS NULL` |
| `IS NOT NULL` | Check for not NULL | `WHERE sname IS NOT NULL` |

---

### 4.4 LIKE — Pattern Matching (Lab 8)

```sql
-- Names starting with 'H'
SELECT * FROM supplier WHERE sname LIKE 'H%';

-- Names NOT starting with 'H'
SELECT * FROM supplier WHERE sname NOT LIKE 'H%';

-- Names with 'a' as second character
SELECT * FROM supplier WHERE sname LIKE '_a%';
```

**Wildcards:** `%` = any number of characters, `_` = exactly one character.

---

### 4.5 IS NULL / IS NOT NULL (Lab 8)

```sql
-- Suppliers with no name recorded
SELECT * FROM supplier WHERE sname IS NULL;

-- Suppliers with a name
SELECT * FROM supplier WHERE sname IS NOT NULL;
```

**Important:** `WHERE sname = NULL` does NOT work. Always use `IS NULL`.

---

### 4.6 ORDER BY

```sql
-- Ascending (default)
SELECT * FROM Employees ORDER BY Salary;

-- Descending
SELECT * FROM Employees ORDER BY Salary DESC;

-- Multiple columns
SELECT * FROM Students ORDER BY DeptID ASC, Sage DESC;
```

---

## PART 5 — Aggregate Functions (Labs 5 & 6)

Aggregates collapse multiple rows into a single summary value.

| Function | Purpose | Example |
|----------|---------|---------|
| `COUNT(col)` | Number of non-NULL values | `SELECT COUNT(s_id) FROM enrollement;` |
| `COUNT(*)` | Number of rows | `SELECT COUNT(*) FROM Students;` |
| `SUM(col)` | Total | `SELECT SUM(payment) FROM enrollement;` |
| `AVG(col)` | Average | `SELECT AVG(Salary) FROM Employees;` |
| `MAX(col)` | Maximum | `SELECT MAX(payment) FROM enrollement;` |
| `MIN(col)` | Minimum | `SELECT MIN(Salary) FROM Employees;` |

---

### 5.1 GROUP BY

Groups rows that share a value, then applies the aggregate per group.

```sql
-- Total salary payout per department
SELECT DeptID, SUM(Salary) AS TotalPayout
FROM Employees
GROUP BY DeptID;
```

**Rule:** Every column in SELECT that is NOT inside an aggregate function MUST appear in GROUP BY.

---

### 5.2 HAVING

Filters groups AFTER aggregation (WHERE filters rows BEFORE aggregation).

```sql
-- Departments where total salary > 100000
SELECT d.DeptName, SUM(e.Salary) AS TotalPayout
FROM Departments d
JOIN Employees e ON d.DeptID = e.DeptID
GROUP BY d.DeptID, d.DeptName
HAVING SUM(e.Salary) > 100000;
```

**WHERE vs HAVING:**

| | WHERE | HAVING |
|---|-------|--------|
| Filters | Individual rows | Groups |
| Runs | Before GROUP BY | After GROUP BY |
| Can use aggregates? | No | Yes |

```sql
-- Combined example: senior employees only, then filter by avg
SELECT d.DeptName, AVG(e.Salary) AS AvgSalary
FROM Departments d
JOIN Employees e ON d.DeptID = e.DeptID
WHERE e.Salary > 50000              -- row-level filter first
GROUP BY d.DeptID, d.DeptName
HAVING AVG(e.Salary) > 80000        -- group-level filter second
ORDER BY AvgSalary DESC;            -- sort last
```

**Execution order:** FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY

---

## PART 6 — JOINs (Labs 3, 6, 9)

JOINs combine rows from two or more tables based on a related column.

---

### 6.1 INNER JOIN

Returns only rows that have a match in BOTH tables.

```sql
-- Students with their department names (only students who have a dept)
SELECT s.Sname, d.DeptName
FROM Students s
INNER JOIN Departments d ON s.DeptID = d.DeptID;
```

---

### 6.2 LEFT JOIN (LEFT OUTER JOIN)

Returns ALL rows from the left table + matching rows from the right. Unmatched right side = NULL.

```sql
-- All students with their enrolled courses (students with no enrollment show NULL)
SELECT s.Sname, c.Title, e.Grade
FROM Students s
LEFT JOIN Enrollments e ON s.StudentID = e.StudentID
LEFT JOIN Courses c ON e.CourseID = c.CourseID;
```

Students 1–10 have no enrollments, so their Title and Grade columns will show NULL. This is useful for finding "students with zero enrollments."

---

### 6.3 RIGHT JOIN (RIGHT OUTER JOIN)

Returns ALL rows from the right table + matching rows from the left. Unmatched left side = NULL.

```sql
-- Every course and who's enrolled (courses with no students still appear)
SELECT c.Title, s.Sname
FROM Students s
RIGHT JOIN Enrollments e ON s.StudentID = e.StudentID
RIGHT JOIN Courses c ON e.CourseID = c.CourseID;
```

---

### 6.4 FULL OUTER JOIN

Returns ALL rows from BOTH tables. MySQL doesn't support `FULL OUTER JOIN` natively, so simulate it with UNION:

```sql
SELECT s.Sname, d.DeptName
FROM Students s
LEFT JOIN Departments d ON s.DeptID = d.DeptID

UNION

SELECT s.Sname, d.DeptName
FROM Students s
RIGHT JOIN Departments d ON s.DeptID = d.DeptID;
```

---

### 6.5 CROSS JOIN

Every row of table A paired with every row of table B (Cartesian product). Rarely useful, but know it for viva.

```sql
SELECT s.Sname, c.Title
FROM Students s
CROSS JOIN Courses c;
-- 14 students × 4 courses = 56 rows
```

---

### 6.6 SELF JOIN (Lab 9 — Q6)

A table joined with itself. Common for finding pairs.

```sql
-- Pairs of students living in the same city (no self-pair, no duplicate pairs)
SELECT a.Sname AS StudentA, b.Sname AS StudentB, a.Scity AS City
FROM Students a
JOIN Students b
  ON a.Scity = b.Scity
  AND a.StudentID < b.StudentID;
```

**Why `a.StudentID < b.StudentID`?** It prevents (Alice, Bob) AND (Bob, Alice) from both appearing, and prevents (Alice, Alice).

---

### 6.7 NATURAL JOIN (Lab 9 — Q7)

Automatically joins on columns with the SAME name in both tables. No ON clause needed.

```sql
SELECT *
FROM Students
NATURAL JOIN Departments;
```

This auto-matches on `DeptID` since both tables have that column. Convenient but risky — if tables share an unintended column name, the join is wrong. Prefer explicit JOINs in production.

---

### 6.8 JOIN with Aggregation (Lab 6 & 9)

```sql
-- Department headcount (including departments with zero students)
SELECT d.DeptName, COUNT(s.StudentID) AS StudentCount
FROM Departments d
LEFT JOIN Students s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName
ORDER BY StudentCount DESC;
```

```sql
-- High-attendance students: name, course count, avg attendance > 80
SELECT s.Sname, COUNT(e.CourseID) AS TotalCourses, AVG(e.Attendance) AS AvgAtt
FROM Students s
INNER JOIN Enrollments e ON s.StudentID = e.StudentID
GROUP BY s.StudentID, s.Sname
HAVING AVG(e.Attendance) > 80
ORDER BY AvgAtt DESC;
```

---

### Quick Reference: Which JOIN returns what?

| JOIN Type | Left Table Rows | Right Table Rows |
|-----------|----------------|-----------------|
| INNER | Only matched | Only matched |
| LEFT | ALL | Only matched (NULL if no match) |
| RIGHT | Only matched (NULL if no match) | ALL |
| FULL OUTER | ALL | ALL |
| CROSS | ALL × ALL | ALL × ALL |

---

## PART 7 — Subqueries & Nested Queries (Labs 7 & 8)

A subquery is a SELECT inside another SQL statement.

---

### 7.1 Subquery in WHERE

**Highest marks:**
```sql
SELECT sid FROM student
WHERE marks = (SELECT MAX(marks) FROM student);
```

**Second highest marks:**
```sql
SELECT sid FROM student
WHERE marks = (
    SELECT MAX(marks) FROM student
    WHERE marks != (SELECT MAX(marks) FROM student)
);
```

---

### 7.2 Subquery with IN / NOT IN

```sql
-- Suppliers who supplied some red part
SELECT sid FROM catalog
WHERE pid IN (SELECT pid FROM parts WHERE color = 'red');

-- Parts not supplied by any supplier
SELECT pid FROM parts
WHERE pid NOT IN (SELECT pid FROM catalog);
```

---

### 7.3 Subquery with ANY / ALL

```sql
-- Employees whose salary is greater than ANY employee in dept 5
-- (i.e., greater than the MINIMUM salary in dept 5)
SELECT eid, ename FROM employee2
WHERE salary > ANY (SELECT salary FROM employee2 WHERE deptid = 5);

-- Employees whose salary is greater than ALL employees in dept 5
-- (i.e., greater than the MAXIMUM salary in dept 5)
SELECT eid, ename FROM employee2
WHERE salary > ALL (SELECT salary FROM employee2 WHERE deptid = 5);
```

---

### 7.4 Correlated Subquery with EXISTS / NOT EXISTS (Lab 8)

A correlated subquery runs once per row of the outer query (it references the outer query).

```sql
-- Suppliers who supplied some red part (using EXISTS)
SELECT sid FROM catalog c
WHERE EXISTS (
    SELECT * FROM parts p
    WHERE c.pid = p.pid AND p.color = 'red'
);

-- Parts not supplied by anyone (using NOT EXISTS)
SELECT pid FROM parts p
WHERE NOT EXISTS (
    SELECT * FROM catalog c WHERE c.pid = p.pid
);
```

---

### 7.5 Relational Division — "Supplied ALL parts" (Lab 8)

This is the hardest pattern. "Find suppliers who supply every part" = no part exists that this supplier doesn't supply.

**Double NOT EXISTS:**
```sql
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts p
    WHERE NOT EXISTS (
        SELECT * FROM catalog c2
        WHERE c2.sid = c1.sid AND c2.pid = p.pid
    )
);
```

**Read it inside-out:**
1. Inner: "Does supplier c1.sid supply part p.pid?"
2. Middle: "Find parts that supplier c1.sid does NOT supply"
3. Outer: "Keep suppliers where NO such unsupplied part exists" → they supply everything.

**Using EXCEPT (MySQL 8.0.31+):**
```sql
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts
    EXCEPT
    SELECT c2.pid FROM catalog c2 WHERE c2.sid = c1.sid
);
```

---

### 7.6 Subquery with Aggregation (Lab 7)

```sql
-- Departments where avg salary > company-wide avg salary
SELECT dname FROM employee1
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1);

-- Same but only for male employees
SELECT dname FROM employee1
WHERE gender = 'M'
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1 WHERE gender = 'M');
```

---

### 7.7 Subquery in FROM (Derived Table)

```sql
-- Students taking more courses than the average student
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

The inner `(SELECT ... GROUP BY StudentID) AS AvgSub` is a **derived table** — a subquery in the FROM clause that must be aliased.

---

## PART 8 — Triggers (Lab 9)

A trigger is a block of SQL that runs automatically when an INSERT, UPDATE, or DELETE happens on a table.

---

### 8.1 Syntax

```sql
DELIMITER $$

CREATE TRIGGER trigger_name
{BEFORE | AFTER} {INSERT | UPDATE | DELETE}
ON table_name
FOR EACH ROW
BEGIN
    -- SQL statements
    -- Use NEW.column for incoming values (INSERT/UPDATE)
    -- Use OLD.column for existing values (UPDATE/DELETE)
END$$

DELIMITER ;
```

**Why DELIMITER?** The trigger body contains semicolons. `DELIMITER $$` tells MySQL "don't treat `;` as end-of-statement until you see `$$`."

---

### 8.2 AFTER INSERT — Auto-update a counter

```sql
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

**When it fires:** After a new row is inserted into Enrollments, it increments the count in CourseCapacity for that course.

**Test it:**
```sql
INSERT INTO Enrollments VALUES (406, 201, 303, 'B+', 82.0);
-- Now check: SELECT * FROM CourseCapacity WHERE CourseID = 303;
-- CurrentCount should be 2 (was 1)
```

---

### 8.3 BEFORE INSERT — Enforce a business rule

```sql
DELIMITER $$

CREATE TRIGGER trg_before_enrollment_capacity_check
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    DECLARE v_current INT;
    DECLARE v_max INT;

    SELECT CurrentCount, MaxCapacity
    INTO v_current, v_max
    FROM CourseCapacity
    WHERE CourseID = NEW.CourseID;

    IF v_current >= v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Course has reached maximum capacity.';
    END IF;
END$$

DELIMITER ;
```

**SIGNAL SQLSTATE '45000':** This is how you raise a custom error in MySQL. The insert is cancelled and the error message is shown.

---

### 8.4 BEFORE INSERT — Prevent duplicates

```sql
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
            SET MESSAGE_TEXT = 'Student is already enrolled in this course.';
    END IF;
END$$

DELIMITER ;
```

---

### 8.5 AFTER UPDATE — Audit trail / history log

```sql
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

**`<=>` (NULL-safe equals):** `OLD.Major <=> NEW.Major` returns TRUE even if both are NULL. `NOT (<=>)` means "they differ, including NULL-to-value changes."

**Test it:**
```sql
UPDATE Students SET Major = 'Computer Science' WHERE StudentID = 1;
UPDATE Students SET Major = 'Data Science' WHERE StudentID = 1;
-- Now check: SELECT * FROM MajorHistory;
-- Two rows showing the old→new transitions
```

---

### 8.6 Trigger Cheat Sheet

| Timing | Access | Use Case |
|--------|--------|----------|
| BEFORE INSERT | `NEW.col` | Validate / block bad data |
| AFTER INSERT | `NEW.col` | Update counters, log actions |
| BEFORE UPDATE | `OLD.col`, `NEW.col` | Validate changes |
| AFTER UPDATE | `OLD.col`, `NEW.col` | Audit trails |
| BEFORE DELETE | `OLD.col` | Prevent deletion if conditions |
| AFTER DELETE | `OLD.col` | Cascade cleanup, logging |

---

## PART 9 — Set Operations

### UNION / UNION ALL

```sql
-- UNION: combines results and removes duplicates
SELECT Sname FROM Students WHERE DeptID = 1
UNION
SELECT Sname FROM Students WHERE Scity = 'Srinagar';

-- UNION ALL: keeps duplicates (faster)
SELECT Sname FROM Students WHERE DeptID = 1
UNION ALL
SELECT Sname FROM Students WHERE Scity = 'Srinagar';
```

### EXCEPT (MySQL 8.0.31+)

```sql
-- Parts that exist but are NOT in the catalog
SELECT pid FROM parts
EXCEPT
SELECT pid FROM catalog;
```

---

## PART 10 — Query Execution Order

Knowing this helps you debug and write correct queries:

```
1. FROM        — which tables?
2. JOIN / ON   — combine tables
3. WHERE       — filter individual rows
4. GROUP BY    — group the rows
5. HAVING      — filter groups
6. SELECT      — pick columns, compute aggregates
7. DISTINCT    — remove duplicate result rows
8. ORDER BY    — sort
9. LIMIT       — cap the output
```

**Common mistake:** Using a column alias from SELECT in WHERE. It won't work because WHERE runs before SELECT. Use HAVING instead, or repeat the expression.

---

## PART 11 — Your Databases at a Glance

| DB Name | `USE` command | Tables | What it covers |
|---------|---------------|--------|----------------|
| `sem4_basics` | `USE sem4_basics;` | course, student | CRUD, FK basics, ALTER, simple JOINs |
| `sem4_work` | `USE sem4_work;` | Departments, Employees, Students, Courses, Enrollments, Medical_Records, CourseCapacity, MajorHistory | JOINs, GROUP BY, HAVING, aggregation, NATURAL JOIN, self-join, FULL OUTER JOIN, triggers |
| `sem4_work1` | `USE sem4_work1;` | student, course, enrollement | ON DELETE CASCADE/SET NULL, ALTER constraints, SUM/AVG/MAX/MIN/COUNT |
| `sem4_dbms` | `USE sem4_dbms;` | student, employee1, employee2, supplier, parts, catalog | Nested subqueries, IN/NOT IN, EXISTS/NOT EXISTS, ANY/ALL, LIKE, IS NULL, relational division |

---

## PART 12 — VIVA Questions & Answers

---

### DDL & Basics

**Q: What is the difference between DDL and DML?**
DDL (Data Definition Language) defines structures — CREATE, ALTER, DROP, TRUNCATE. DML (Data Manipulation Language) manipulates data — INSERT, UPDATE, DELETE, SELECT. DDL auto-commits; DML can be rolled back inside a transaction.

**Q: What is the difference between DROP, DELETE, and TRUNCATE?**
DROP removes the table entirely (structure + data). TRUNCATE removes all rows but keeps the structure. DELETE removes rows (can use WHERE to target specific ones). TRUNCATE is faster because it doesn't log individual row deletions. DELETE can be rolled back; TRUNCATE cannot.

**Q: What is a schema?**
A schema is the logical structure/blueprint of a database — the collection of tables, columns, data types, constraints, relationships, views, and other objects.

**Q: What are the different data types in SQL?**
Numeric (INT, FLOAT, DECIMAL), String (VARCHAR, CHAR, TEXT), Date/Time (DATE, DATETIME, TIMESTAMP), Boolean (BOOL/TINYINT in MySQL). VARCHAR is variable-length; CHAR is fixed-length.

---

### Keys & Constraints

**Q: What is a Primary Key?**
A column (or set of columns) that uniquely identifies each row. It is automatically NOT NULL and UNIQUE. A table can have only one primary key.

**Q: What is a Foreign Key?**
A column that references the primary key of another table, enforcing referential integrity. The referenced (parent) table must have the value before the child can use it.

**Q: What is the difference between PRIMARY KEY and UNIQUE?**
PRIMARY KEY = UNIQUE + NOT NULL, and there can be only one per table. UNIQUE allows NULL values (one NULL in MySQL) and a table can have multiple UNIQUE constraints.

**Q: What are ON DELETE CASCADE and ON DELETE SET NULL?**
CASCADE: when a parent row is deleted, all child rows referencing it are automatically deleted. SET NULL: the FK column in child rows is set to NULL instead. Default behavior (RESTRICT) blocks the deletion entirely.

**Q: What is a composite key?**
A primary key made of two or more columns together. Example: `PRIMARY KEY (StudentID, CourseID)` in an enrollment table.

---

### JOINs

**Q: What is a JOIN? Name the types.**
A JOIN combines rows from two or more tables based on a related column. Types: INNER JOIN, LEFT (OUTER) JOIN, RIGHT (OUTER) JOIN, FULL OUTER JOIN, CROSS JOIN, SELF JOIN, NATURAL JOIN.

**Q: What is the difference between INNER JOIN and LEFT JOIN?**
INNER JOIN returns only rows that match in both tables. LEFT JOIN returns all rows from the left table; if there's no match in the right table, the right-side columns are NULL.

**Q: Why doesn't MySQL have FULL OUTER JOIN?**
MySQL doesn't support the syntax natively. You simulate it with LEFT JOIN UNION RIGHT JOIN. PostgreSQL and SQL Server support it directly.

**Q: What is a SELF JOIN? Give an example.**
A table joined with itself. Use case: finding pairs of students in the same city. You alias the same table twice (a and b) and join on the shared attribute.

**Q: What is a NATURAL JOIN? What's the risk?**
It automatically joins on all columns with the same name in both tables — no ON clause needed. Risk: if tables share a column name that isn't meant for joining (e.g., both have a `Name` column), the join produces wrong results silently.

**Q: What is a CROSS JOIN?**
The Cartesian product — every row of table A paired with every row of table B. If A has m rows and B has n rows, the result has m × n rows. Rarely useful in practice.

---

### Aggregation & Grouping

**Q: What is the difference between WHERE and HAVING?**
WHERE filters individual rows before grouping. HAVING filters groups after GROUP BY and can use aggregate functions. You can use both in the same query.

**Q: Can you use an aggregate in WHERE?**
No. `WHERE SUM(salary) > 100000` is invalid. Use HAVING instead.

**Q: What does GROUP BY do?**
It groups rows that have the same value in the specified column(s), so aggregate functions (COUNT, SUM, etc.) are applied per group rather than on the whole table.

**Q: What is the SQL execution order?**
FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT.

---

### Subqueries

**Q: What is a subquery?**
A SELECT statement nested inside another SQL statement (in WHERE, FROM, or SELECT). It runs first, and its result is used by the outer query.

**Q: What is a correlated subquery?**
A subquery that references columns from the outer query, so it runs once per row of the outer query. Example: `WHERE EXISTS (SELECT ... WHERE inner.id = outer.id)`.

**Q: Difference between IN and EXISTS?**
IN compares a value against a list returned by the subquery. EXISTS checks whether the subquery returns any rows at all (returns TRUE/FALSE). EXISTS is generally faster for large datasets because it stops at the first match.

**Q: How do you find the second highest value?**
`SELECT MAX(marks) FROM student WHERE marks != (SELECT MAX(marks) FROM student);` — exclude the max, then find the max of what's left.

**Q: What is relational division?**
"Find X that is related to ALL Y." Example: suppliers who supply every part. Solved with double NOT EXISTS: "no part exists that this supplier doesn't supply."

---

### Triggers

**Q: What is a trigger?**
A stored procedure that automatically executes when a specified event (INSERT, UPDATE, DELETE) occurs on a table.

**Q: What is BEFORE vs AFTER trigger?**
BEFORE triggers fire before the operation — used to validate or modify incoming data, or block the operation entirely. AFTER triggers fire after the operation — used for logging, updating other tables, audit trails.

**Q: What are NEW and OLD in triggers?**
NEW refers to the incoming row (available in INSERT and UPDATE triggers). OLD refers to the existing row (available in UPDATE and DELETE triggers). In an UPDATE trigger, both are available so you can compare old vs new values.

**Q: What does SIGNAL SQLSTATE '45000' do?**
It raises a user-defined error in MySQL, which cancels the triggering operation and returns the custom error message. '45000' is the standard SQLSTATE for "unhandled user-defined exception."

**Q: Why do we use DELIMITER $$ with triggers?**
Because the trigger body contains semicolons (`;`) which MySQL would normally interpret as end-of-statement. `DELIMITER $$` tells MySQL to use `$$` as the statement terminator instead, so the entire trigger body is treated as one statement.

**Q: What is the NULL-safe equals operator `<=>`?**
`a <=> b` returns TRUE if both are equal OR both are NULL. Regular `=` returns NULL (not TRUE) when either side is NULL. Useful in triggers when comparing columns that might be NULL.

**Q: Can a table have multiple triggers for the same event?**
Yes, in MySQL 5.7.2+ you can have multiple triggers for the same timing and event (e.g., two BEFORE INSERT triggers). They fire in creation order unless you use FOLLOWS/PRECEDES.

---

### Normalization (Common Viva Topic)

**Q: What is normalization?**
The process of organizing tables to reduce redundancy and dependency. Each normal form has stricter rules.

**Q: What are the normal forms?**
**1NF:** Each column holds atomic (single) values. No repeating groups.
**2NF:** 1NF + no partial dependency (every non-key column depends on the whole primary key, not just part of it).
**3NF:** 2NF + no transitive dependency (non-key columns don't depend on other non-key columns).
**BCNF:** Every determinant is a candidate key.

**Q: Give an example of a 1NF violation.**
A `Courses` column that stores `"DBMS, OS, CN"` in a single cell. Fix: make separate rows or a separate enrollment table.

---

### Transactions & ACID (Common Viva Topic)

**Q: What is a transaction?**
A sequence of SQL operations treated as a single unit. Either all succeed (COMMIT) or all fail (ROLLBACK).

**Q: What is ACID?**
**A**tomicity: all-or-nothing.
**C**onsistency: DB goes from one valid state to another.
**I**solation: concurrent transactions don't interfere.
**D**urability: committed changes survive crashes.

---

### Miscellaneous

**Q: What is an ER diagram?**
An Entity-Relationship diagram showing entities (tables), attributes (columns), and relationships (foreign keys) visually. Rectangles = entities, ovals = attributes, diamonds = relationships.

**Q: Difference between UNION and UNION ALL?**
UNION removes duplicate rows from the combined result. UNION ALL keeps all rows including duplicates (faster).

**Q: What is an alias?**
A temporary name given to a table or column using `AS`. Example: `SELECT s.Sname AS StudentName FROM Students AS s;`

**Q: What is a view?**
A virtual table based on a SELECT query. It doesn't store data — it runs the query every time it's accessed. Created with `CREATE VIEW view_name AS SELECT ...;`

**Q: What is an index?**
A data structure that speeds up lookups on a column, like a book's index. Primary keys are automatically indexed. Trade-off: faster reads, slower writes (index must be updated on every INSERT/UPDATE).

---

## Quick Revision Checklist

Before walking into the exam, make sure you can write these from memory:

- [ ] CREATE TABLE with PRIMARY KEY, FOREIGN KEY, NOT NULL, DEFAULT
- [ ] INSERT single row and multiple rows
- [ ] UPDATE with WHERE (and know what happens without WHERE)
- [ ] DELETE with FK awareness (CASCADE vs SET NULL)
- [ ] ALTER TABLE — ADD COLUMN, MODIFY COLUMN, ADD/DROP CONSTRAINT
- [ ] SELECT with WHERE, DISTINCT, ORDER BY, LIKE, IS NULL
- [ ] All 5 aggregate functions: COUNT, SUM, AVG, MAX, MIN
- [ ] GROUP BY + HAVING (and know the difference from WHERE)
- [ ] INNER JOIN, LEFT JOIN, RIGHT JOIN
- [ ] FULL OUTER JOIN using UNION trick
- [ ] SELF JOIN with `a.id < b.id` to avoid duplicates
- [ ] Subquery in WHERE with IN, NOT IN, EXISTS, NOT EXISTS, ANY
- [ ] Nested NOT EXISTS for "find all who supply every part"
- [ ] Second-highest pattern: `MAX(x) WHERE x != (SELECT MAX(x))`
- [ ] BEFORE INSERT trigger with SIGNAL SQLSTATE '45000'
- [ ] AFTER INSERT trigger updating another table
- [ ] AFTER UPDATE trigger with OLD and NEW, logging to history table
- [ ] DELIMITER $$ ... END$$ ... DELIMITER ;

---

*Good luck with the exam!*
