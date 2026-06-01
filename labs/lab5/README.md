# Lab 5 — Foreign-Key Delete Actions & Aggregates

**Database:** `sem4_work1`

> WARNING: This lab deletes and modifies data. Re-run `setup/dbms_lab_setup.sql` afterwards to restore the original data.

## Concepts
Referential integrity on delete: manual delete order, `ON DELETE CASCADE`, `ON DELETE SET NULL`, and aggregate functions.

## Tasks
- **Q1.** `enrollement` is a child of `student` and `course`. How can you safely delete course 101 without triggering a constraint error? (Hint: delete from the child table first, then the parent.)
- **Q2.** If the system should automatically wipe out all enrollments when a course is deleted, which constraint should you use? (`ON DELETE NO ACTION` / `ON DELETE SET NULL` / `ON DELETE CASCADE`)
- **Q3.** If a student is deleted, how do you keep the enrollment record but mark the student id as empty?
- **Q4.** How many students are there? What is the total of all course payments / average / highest / lowest? Who is the youngest student?

See [`solution.sql`](solution.sql) for the answers.
