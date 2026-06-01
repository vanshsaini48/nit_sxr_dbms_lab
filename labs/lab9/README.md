# Lab 9 — All Joins, Nested Queries, Self-Join & Triggers

**Database:** `sem4_work`

## Concepts
Every join type, aggregation, nested subqueries, self-join, `NATURAL JOIN`, `FULL OUTER JOIN` (emulated), and triggers (`BEFORE`/`AFTER`, `INSERT`/`UPDATE`, `SIGNAL SQLSTATE`).

> The original assignment text used column names `Name`, `City`, `DepartmentID`, `DepartmentName`. The actual schema uses `Sname`, `Scity`, `DeptID`, `DeptName` — the solutions use the correct names.

## Part 1 — Joins & Aggregations
- **Q1.** (INNER JOIN + HAVING) Each student's name, total courses enrolled, and average attendance. Only students with average attendance strictly greater than 80%. Sort by average attendance descending.
- **Q2.** (LEFT JOIN) All students with their enrolled course title and grade; students with zero enrollments still appear with NULLs.
- **Q3.** (RIGHT JOIN) Every course title and the students enrolled; courses with zero students still appear.
- **Q4.** (LEFT JOIN + GROUP BY) All department names and their student counts (zero counts included), sorted highest to lowest.

## Part 2 — Nested Queries & Self Joins
- **Q5.** (Nested subquery) Students taking more courses than the university-wide enrollment average.
- **Q6.** (Self-join) Pairs of students in the same city; no self-pairs, no duplicate pairs.
- **Q7.** (NATURAL JOIN) Link `Students` and `Departments` on their shared department attribute automatically.
- **Q8.** (FULL OUTER JOIN) Master listing of all students and all departments, filling missing values with NULL.

## Part 3 — Triggers
- **T1.** (AFTER INSERT) Maintain a course-capacity tracker — increment the count whenever a student enrolls.
- **T2.** (BEFORE INSERT) Enforce maximum course capacity; raise an error with `SIGNAL SQLSTATE '45000'` if full.
- **T3.** (BEFORE INSERT) Prevent duplicate enrollments; raise an error if the student already has that course.
- **T4.** (AFTER UPDATE) Student major audit trail — log old major, new major, student id, and timestamp to `MajorHistory`.

See [`solution.sql`](solution.sql) for the answers.
