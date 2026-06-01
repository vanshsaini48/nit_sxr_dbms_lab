-- ============================================================
-- LAB 6 — GROUP BY, HAVING & ORDER BY
-- Database: sem4_work   (Departments, Employees)
-- ============================================================
USE sem4_work;

-- Q1: total salary payout for each department
SELECT DeptID, SUM(Salary) AS TotalPayout
FROM Employees
GROUP BY DeptID;

-- Q2: departments whose total salary payout > 1 lakh
SELECT Departments.DeptName, SUM(Employees.Salary) AS TotalPayout
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING SUM(Employees.Salary) > 100000;

-- Q3: departments whose average salary > 80k
SELECT Departments.DeptName, AVG(Employees.Salary) AS AvgSalary
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING AVG(Employees.Salary) > 80000;

-- Q4: same as Q3 sorted highest -> lowest
SELECT Departments.DeptID, Departments.DeptName, AVG(Employees.Salary) AS AvgSalary
FROM Departments
JOIN Employees ON Departments.DeptID = Employees.DeptID
GROUP BY Departments.DeptID, Departments.DeptName
HAVING AVG(Employees.Salary) > 80000
ORDER BY AvgSalary DESC;
