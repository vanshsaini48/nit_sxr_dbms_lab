# Lab 7 — Subqueries, IN & ANY

**Database:** `sem4_dbms`

## Concepts
Scalar subqueries, second-highest pattern, `GROUP BY ... HAVING` with a subquery, `IN`, and `ANY`.

## Tables
`student`, `employee1`, `employee2`, `supplier`, `parts`, `catalog`

## Tasks
- **Q1.** Create a `student` table (`sid`, `marks`, `branch`).
- **Q2.** Retrieve the student (`sid`) who scored the highest marks.
- **Q3.** Retrieve the student (`sid`) who scored the second-highest marks.
- **Q4.** Create table `Emp` (`name`, `gender`, `salary`, `dname`):
  - **(a)** Names of departments whose average salary is more than the company-wide average.
  - **(b)** Departments where the average salary of male employees is more than the company-wide male average.
- **Q5.** Create `supplier(sid, sname, rating)`, `parts(pid, pname, color)`, `catalog(sid, pid, cost)`.
- **Q6.** Retrieve the `sid` of suppliers who supplied some red part.
- **Q7.** `Emp(Eid, Ename, salary, Dept)` — retrieve `Eid`s whose salary is greater than any employee's salary in dept 5.

See [`solution.sql`](solution.sql) for the answers.
