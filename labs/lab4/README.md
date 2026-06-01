# Lab 4 — Parent/Child Tables, ALTER, JOIN & Aggregate

**Database:** `sem4_work1`

## Concepts
Parent tables, a child table with two foreign keys, `ALTER`, multi-table `JOIN`, and an aggregate function.

## Tasks
1. Create table `student` (`s_id`, `s_name`, `s_phone`) — parent.
2. Create table `course` (`c_id`, `c_name`, `c_fee`) — parent.
3. Create child table `enrollement` (`s_id` FK, `c_id` FK, `e_date`, `payment`).
4. Alter and update records of the table.
5. Retrieve students whose payment is greater than 9000.
6. Display student name, course name, and enrollment date (use JOIN).
7. Calculate total revenue from the enrollement table (use an aggregate function).
8. Draw the ER diagram.

See [`solution.sql`](solution.sql) for the answers.
