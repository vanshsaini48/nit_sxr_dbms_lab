-- ============================================================
-- LAB 7 — Subqueries, IN & ANY
-- Database: sem4_dbms
-- ============================================================
USE sem4_dbms;

-- Q2: sid of student with the highest marks
SELECT sid FROM student
WHERE marks = (SELECT MAX(marks) FROM student);

-- Q3: sid of student with the second-highest marks
SELECT sid FROM student
WHERE marks = (
    SELECT MAX(marks) FROM student
    WHERE marks != (SELECT MAX(marks) FROM student)
);

-- Q4a: departments whose avg salary > company-wide avg
SELECT dname FROM employee1
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1);

-- Q4b: departments where male avg salary > company-wide male avg
SELECT dname FROM employee1
WHERE gender = 'M'
GROUP BY dname
HAVING AVG(salary) > (SELECT AVG(salary) FROM employee1 WHERE gender = 'M');

-- Q6: sids of suppliers who supplied some red part
SELECT sid FROM catalog
WHERE pid IN (SELECT pid FROM parts WHERE color = 'red');

-- Q7: eids whose salary > ANY employee salary in dept 5
SELECT eid, ename FROM employee2
WHERE salary > ANY (SELECT salary FROM employee2 WHERE deptid = 5);
