-- =====================================================================
--  NIT SXR — DBMS SEM 4  |  COMPLETE LAB SETUP SCRIPT (MySQL)
--  Creates EVERY database + table from all labs and fills them with data.
--  Re-runnable (drops & recreates each DB). NO standalone SELECT queries.
--  Run top-to-bottom in MySQL Workbench / mysql CLI. Throws no errors.
-- =====================================================================


-- =====================================================================
--  DATABASE 1 :  sem4_basics   (Lab 1 & Lab 2 — intro CRUD + 1 FK)
--  Tables: course (parent), student (child, FK -> course)
--  NOTE: original Lab-2 FK pointed to a non-existent "courses(c_id)";
--        fixed here to course(cid).
-- =====================================================================
DROP DATABASE IF EXISTS sem4_basics;
CREATE DATABASE sem4_basics;
USE sem4_basics;

CREATE TABLE course (
    cid   INT PRIMARY KEY,
    cname VARCHAR(50)
);

CREATE TABLE student (
    stud_id   INT PRIMARY KEY,
    stud_name VARCHAR(100) NOT NULL,
    stud_age  INT,
    c_id      INT,
    course    VARCHAR(50) DEFAULT 'GENERAL',
    FOREIGN KEY (c_id) REFERENCES course(cid)
);

INSERT INTO course (cid, cname) VALUES
(1, 'MATHEMATICS'),
(2, 'DATA STRUCTURE'),
(3, 'MACHINE LEARNING'),
(4, 'DATA SCIENCE'),
(5, 'WEB DEVELOPMENT'),
(6, 'LOW LEVEL DESIGN'),
(7, 'HIGH LEVEL DESIGN');

INSERT INTO student (stud_id, stud_name, stud_age, c_id, course) VALUES
(1, 'HARSHIT', 19, 3, 'B-TECH'),
(2, 'PRINCE',  19, 3, 'B-TECH'),
(3, 'AKSHAT',  19, 2, 'B-TECH'),
(4, 'SANJEEV', 19, 1, 'B-TECH'),
(5, 'VANSH',   19, 3, 'B-TECH'),
(6, 'PIYUSH',  19, 5, 'B-TECH'),
(7, 'AMAN',    19, 6, 'B-TECH'),
(8, 'RAKESH',  19, 7, 'B-TECH'),
(9, 'MILAND',  19, 4, 'B-TECH');


-- =====================================================================
--  DATABASE 2 :  sem4_work   (University schema — Labs 3, 6 & 9)
--  Tables: Departments, Employees, Students, Courses, Enrollments,
--          Medical_Records, CourseCapacity, MajorHistory  + 4 TRIGGERS
--  Data from Lab 3, Lab 6 and Lab 9 merged with NO key collisions.
--  A "Major" column is added to Students so Trigger 4 compiles.
-- =====================================================================
DROP DATABASE IF EXISTS sem4_work;
CREATE DATABASE sem4_work;
USE sem4_work;

-- ---- parent / lookup tables -----------------------------------------
CREATE TABLE Departments (
    DeptID   INT PRIMARY KEY,
    DeptName VARCHAR(100),
    Building VARCHAR(100),
    HOD      VARCHAR(100),
    Budget   DECIMAL(15,2),
    Capacity DECIMAL(10,2)
);

CREATE TABLE Employees (
    EmpID     INT PRIMARY KEY,
    FirstName VARCHAR(100),
    LastName  VARCHAR(100),
    JobTitle  VARCHAR(100),
    Salary    DECIMAL(12,2),
    DeptID    INT,
    FOREIGN KEY (DeptID) REFERENCES Departments(DeptID)
);

CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    Sname     VARCHAR(100),
    Sage      INT,
    Semail    VARCHAR(100),
    Scity     VARCHAR(100),
    DeptID    INT,
    Major     VARCHAR(100),
    FOREIGN KEY (DeptID) REFERENCES Departments(DeptID)
);

CREATE TABLE Courses (
    CourseID  INT PRIMARY KEY,
    Title     VARCHAR(100),
    Credits   INT,
    Professor VARCHAR(100),
    RoomNo    INT,
    Semester  INT
);

CREATE TABLE Enrollments (
    EnrollID   INT PRIMARY KEY,
    StudentID  INT,
    CourseID   INT,
    Grade      VARCHAR(10),
    Attendance DECIMAL(5,2),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID)  REFERENCES Courses(CourseID)
);

CREATE TABLE Medical_Records (
    RecordID    INT PRIMARY KEY,
    StudentID   INT UNIQUE,
    BloodGroup  VARCHAR(10),
    Allergy     VARCHAR(100),
    LastCheckup DATE,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID)
);

-- ---- trigger-support tables -----------------------------------------
CREATE TABLE CourseCapacity (
    CourseID     INT PRIMARY KEY,
    CurrentCount INT DEFAULT 0,
    MaxCapacity  INT NOT NULL
);

CREATE TABLE MajorHistory (
    HistoryID INT AUTO_INCREMENT PRIMARY KEY,
    StudentID INT NOT NULL,
    OldMajor  VARCHAR(100),
    NewMajor  VARCHAR(100),
    ChangedAt DATETIME NOT NULL
);

-- ---- data : Departments (4 depts, used by all three labs) ------------
INSERT INTO Departments (DeptID, DeptName, Building, HOD, Budget, Capacity) VALUES
(1, 'Information Technology',            'IT Block',    'Dr. Sharma', 5000000.00, 500.00),
(2, 'Computer Science and Engineering', 'CSE Block',   'Dr. Khan',   7400000.00, 500.00),
(3, 'Chemical Engineering',             'CHE Block',   'Dr. Verma',  6000000.00, 500.00),
(4, 'Petroleum Engineering',            'Petro Block', 'Dr. Gupta',  8400000.00, 500.00);

-- ---- data : Employees (Lab 6 ids 1-7  +  Lab 9 ids 101-104) ----------
INSERT INTO Employees (EmpID, FirstName, LastName, JobTitle, Salary, DeptID) VALUES
(1,   'Harshit', 'Kamriya', 'IT HOD',              80000.00,  1),
(2,   'Prince',  'Kamriya', 'Petro HOD',           70000.00,  4),
(3,   'Sanjay',  'Saini',   'CHE HOD',             60000.00,  3),
(4,   'Anmol',   'Agrawal', 'CHE Faculty',         90000.00,  3),
(5,   'Anand',   'Agrawal', 'CSE HOD',             72000.00,  2),
(6,   'Dev',     'Bahradwaj','CSE Faculty',        50000.00,  2),
(7,   'Sanjeev', 'Kumar',   'CSE Faculty',         63000.00,  2),
(101, 'Amit',    'Singh',   'Professor',          120000.00,  1),
(102, 'Riya',    'Mehta',   'Assistant Professor', 90000.00,  2),
(103, 'Arjun',   'Patel',   'Lab Technician',      60000.00,  3),
(104, 'Sneha',   'Rao',     'Professor',          110000.00,  4);

-- ---- data : Students (Lab 3 ids 1-10  +  Lab 9 ids 201-204) ----------
-- (cities repeat on purpose, for DISTINCT / self-join practice)
INSERT INTO Students (StudentID, Sname, Sage, Semail, Scity, DeptID) VALUES
(1,   'Harshit Kamriya', 19, 'harshitkamriya9@gmail.com', 'Mandsaur',    1),
(2,   'Prince Kamriya',  18, 'princekamriya1@gmail.com',  'Mandsaur',    4),
(3,   'Dev Bharavdvaj',  19, 'dev9@gmail.com',            'Mathura',     2),
(4,   'Sanjay Saini',    19, 'sanjay@gmail.com',          'Ranthambore', 3),
(5,   'Anomal Agrawal',  19, 'anmol9@gmail.com',          'Kota',        3),
(6,   'Anand Agrawal',   19, 'anand9@gmail.com',          'Samistipur',  2),
(7,   'Mukund Johri',    19, 'mukund9@gmail.com',         'Mathura',     2),
(8,   'Rajveer Singh',   19, 'rajveer9@gmail.com',        'Kota',        1),
(9,   'Sanjeev patel',   19, 'sanjeev9@gmail.com',        'Srinagar',    2),
(10,  'Naveen Manuka',   19, 'naveen9@gmail.com',         'Srinagar',    2),
(201, 'Priya',           20, 'priya@nitsrinagar.ac.in',   'Delhi',       1),
(202, 'Kabir',           22, 'kabir@nitsrinagar.ac.in',   'Mumbai',      3),
(203, 'Ayesha',          19, 'ayesha@nitsrinagar.ac.in',  'Lucknow',     4),
(204, 'Rohan',           21, 'rohan@nitsrinagar.ac.in',   'Srinagar',    2);

-- ---- data : Courses (Lab 9) -----------------------------------------
INSERT INTO Courses (CourseID, Title, Credits, Professor, RoomNo, Semester) VALUES
(301, 'Data Structures',  4, 'Dr. Sharma', 101, 3),
(302, 'Database Systems', 3, 'Dr. Khan',   102, 4),
(303, 'Thermodynamics',   4, 'Dr. Verma',  201, 5),
(304, 'Circuit Analysis', 3, 'Dr. Gupta',  301, 2);

-- ---- data : Enrollments (Lab 9) -------------------------------------
INSERT INTO Enrollments (EnrollID, StudentID, CourseID, Grade, Attendance) VALUES
(401, 201, 301, 'A',  92.5),
(402, 201, 302, 'B+', 85.0),
(403, 202, 301, 'A-', 88.0),
(404, 203, 303, 'B',  80.0),
(405, 204, 304, 'A',  95.0);

-- ---- data : Medical_Records (Lab 9) ---------------------------------
INSERT INTO Medical_Records (RecordID, StudentID, BloodGroup, Allergy, LastCheckup) VALUES
(501, 201, 'B+', 'None',    '2026-01-15'),
(502, 202, 'O-', 'Dust',    '2026-02-10'),
(503, 203, 'A+', 'Peanuts', '2026-03-05'),
(504, 204, 'AB-','None',    '2026-04-20');

-- ---- data : CourseCapacity (counts match the seed Enrollments) -------
INSERT INTO CourseCapacity (CourseID, CurrentCount, MaxCapacity) VALUES
(301, 2, 50),
(302, 1, 50),
(303, 1, 50),
(304, 1, 50);

-- ---- TRIGGERS (created AFTER data load so seed rows don't fire them) -
DELIMITER $$

-- Trigger 1 : keep CourseCapacity count in sync (AFTER INSERT)
CREATE TRIGGER trg_after_enrollment_insert
AFTER INSERT ON Enrollments
FOR EACH ROW
BEGIN
    UPDATE CourseCapacity
    SET    CurrentCount = CurrentCount + 1
    WHERE  CourseID = NEW.CourseID;
END$$

-- Trigger 2 : block enrollment past max capacity (BEFORE INSERT)
CREATE TRIGGER trg_before_enrollment_capacity_check
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    DECLARE v_current INT;
    DECLARE v_max     INT;

    SELECT CurrentCount, MaxCapacity
    INTO   v_current, v_max
    FROM   CourseCapacity
    WHERE  CourseID = NEW.CourseID;

    IF v_current >= v_max THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment failed: course has reached maximum capacity.';
    END IF;
END$$

-- Trigger 3 : prevent duplicate enrollment of same course (BEFORE INSERT)
CREATE TRIGGER trg_before_enrollment_duplicate_check
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    DECLARE v_exists INT;

    SELECT COUNT(*) INTO v_exists
    FROM   Enrollments
    WHERE  StudentID = NEW.StudentID
      AND  CourseID  = NEW.CourseID;

    IF v_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment failed: student is already enrolled in this course.';
    END IF;
END$$

-- Trigger 4 : audit trail of Major changes (AFTER UPDATE)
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


-- =====================================================================
--  DATABASE 3 :  sem4_work1   (Lab 4 & Lab 5 — enrollment / FK actions)
--  Tables: student (parent), course (parent), enrollement (child, 2 FKs)
-- =====================================================================
DROP DATABASE IF EXISTS sem4_work1;
CREATE DATABASE sem4_work1;
USE sem4_work1;

CREATE TABLE student (
    s_id    INT PRIMARY KEY,
    s_name  VARCHAR(100),
    s_phone VARCHAR(100)
);

CREATE TABLE course (
    c_id   INT PRIMARY KEY,
    c_name VARCHAR(100),
    c_fee  DECIMAL(12,2)
);

CREATE TABLE enrollement (
    s_id    INT,
    c_id    INT,
    e_date  DATE,
    payment DECIMAL(12,2),
    FOREIGN KEY (s_id) REFERENCES student(s_id),
    FOREIGN KEY (c_id) REFERENCES course(c_id)
);

INSERT INTO student (s_id, s_name, s_phone) VALUES
(1,  'Harshit Kamriya', '+91-000111222'),
(2,  'Prince Kamriya',  '+91-000111222'),
(3,  'Dev Bharavdvaj',  '+91-000111222'),
(4,  'Sanjay Saini',    '+91-000111222'),
(5,  'Anomal Agrawal',  '+91-000111222'),
(6,  'Anand Agrawal',   '+91-000111222'),
(7,  'Mukund Johri',    '+91-000111222'),
(8,  'Rajveer Singh',   '+91-000111222'),
(9,  'Sanjeev patel',   '+91-000111222'),
(10, 'Naveen Manuka',   '+91-000111222');

-- Lab 4 courses (1-6) + Lab 5 courses (101-103)
INSERT INTO course (c_id, c_name, c_fee) VALUES
(1,   'MACHINE LEARNING',             900.00),
(2,   'DEEP LEARNING',              99000.00),
(3,   'COMPUTER VISION',            19000.00),
(4,   'FULL STACK DEVELOPMENT',     90000.00),
(5,   'DATA SCIENCE',                7000.00),
(6,   'DATA STRUCTURE AND ALGORITHM',8000.00),
(101, 'DBMS',                          55.00),
(102, 'OS',                            99.00),
(103, 'Computer Network',              44.00);

-- Lab 4 enrollements + Lab 5 enrollements (no PK, duplicates allowed)
INSERT INTO enrollement (s_id, c_id, e_date, payment) VALUES
(1, 1,   '2026-01-01',   900.00),
(1, 2,   '2026-01-01', 99000.00),
(2, 3,   '2026-02-01', 19000.00),
(3, 2,   '2026-01-05', 99000.00),
(4, 5,   '2026-01-01',  7000.00),
(5, 6,   '2026-01-01',  8000.00),
(6, 4,   '2026-01-01', 90000.00),
(7, 3,   '2026-01-01', 19000.00),
(1, 101, '2026-01-01',   900.00),
(2, 102, '2026-01-01', 99000.00),
(3, 101, '2026-02-01', 19000.00),
(4, 102, '2026-01-05', 99000.00);


-- =====================================================================
--  DATABASE 4 :  sem4_dbms   (Lab 7 & Lab 8 — nested queries / sets)
--  Tables: student, employee1, employee2, supplier, parts, catalog
--  All Lab-7 and Lab-8 inserts merged (catalog has no PK, so the
--  duplicate (sid,pid) rows from the labs are allowed by design).
-- =====================================================================
DROP DATABASE IF EXISTS sem4_dbms;
CREATE DATABASE sem4_dbms;
USE sem4_dbms;

CREATE TABLE student (
    sid    INT PRIMARY KEY,
    marks  FLOAT,
    branch VARCHAR(20)
);

CREATE TABLE employee1 (
    eid    INT PRIMARY KEY,
    gender VARCHAR(2),
    salary FLOAT,
    dname  VARCHAR(50)
);

CREATE TABLE employee2 (
    eid    INT PRIMARY KEY,
    ename  VARCHAR(50),
    salary FLOAT,
    deptid INT
);

CREATE TABLE supplier (
    sid    INT PRIMARY KEY,
    sname  VARCHAR(50),
    rating FLOAT
);

CREATE TABLE parts (
    pid   INT PRIMARY KEY,
    pname VARCHAR(50),
    color VARCHAR(10)
);

CREATE TABLE catalog (
    sid  INT,
    pid  INT,
    cost FLOAT,
    FOREIGN KEY (sid) REFERENCES supplier(sid),
    FOREIGN KEY (pid) REFERENCES parts(pid)
);

INSERT INTO student (sid, marks, branch) VALUES
(1, 40,   'EC'),
(2, 80,   'CS'),
(3, 40,   'IT'),
(4, 60,   'CS'),
(5, 80,   'IT'),
(6, NULL, 'EC');

INSERT INTO employee1 (eid, gender, salary, dname) VALUES
(1, 'M',  50000, 'ECE'),
(2, 'F',  60000, 'IT'),
(3, 'M',  70000, 'ECE'),
(4, 'F',  80000, 'IT'),
(5, 'M',  90000, 'CSE'),
(6, 'M', 100000, 'IT'),
(7, 'F', 450000, 'CSE');

INSERT INTO employee2 (eid, ename, salary, deptid) VALUES
(1, 'Harshit', 50000, 1),
(2, 'Prince',  60000, 2),
(3, 'Vansh',   70000, 3),
(4, 'Sanjay',   5000, 4),
(5, 'Sanjeev',  8000, 5),
(6, 'Naman',   90000, 5);

-- suppliers: Lab 7 (1-5) + Lab 8 (6,7 rated, 8,9 NULL for IS NULL tests)
INSERT INTO supplier (sid, sname, rating) VALUES
(1, 'Harshit',  10),
(2, 'Prince',    9),
(3, 'Sanjeev',   8),
(4, 'Sanjay',    9),
(5, 'Mukunt',    8),
(6, 'Miland',   12),
(7, 'Irnfan',   11),
(8, NULL,     NULL),
(9, NULL,     NULL);

-- parts: Lab 7 (1-5) + Lab 8 (6,7)
INSERT INTO parts (pid, pname, color) VALUES
(1, 'laptop',       'grey'),
(2, 'mouse',        'black'),
(3, 'shirt',        'red'),
(4, 'chair',        'red'),
(5, 'cap',          'blue'),
(6, 'pant',         'grey'),
(7, 'laptop cover', 'grey');

-- catalog: all Lab 7 + Lab 8 rows (parents above already exist)
INSERT INTO catalog (sid, pid, cost) VALUES
(1, 1, 5000),
(1, 3,  500),
(2, 3,  600),
(3, 4, 6000),
(4, 5,70000),
(5, 3,45000),
(1, 6, 5000),
(1, 2,  500),
(1, 3,  600),
(1, 4, 6000),
(1, 5,70000),
(1, 7,45000),
(6, 3, 5000),
(6, 4,  500),
(7, 3,  600),
(7, 4, 6000);

-- =====================================================================
--  END OF SETUP — all 4 databases created, populated, ready for queries
-- =====================================================================
