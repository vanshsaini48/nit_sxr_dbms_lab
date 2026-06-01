# NIT SXR — DBMS Lab (Semester 4)

A complete, runnable collection of the **Database Management Systems** lab work for Semester 4 at NIT Srinagar — every lab's questions, model-answer SQL, a one-shot database setup script, and an exam study guide.

All code targets **MySQL 8.0+**.

---

## Repository structure

```
nit_sxr_dbms_lab/
├── README.md                  ← you are here
├── LICENSE
├── .gitignore
├── setup/
│   └── dbms_lab_setup.sql     ← creates ALL databases + tables + data (run this first)
├── docs/
│   ├── study_guide.md         ← full concept guide + viva Q&A
│   └── solutions.md           ← all lab solutions in one document
└── labs/
    ├── lab1/  (README.md = questions, solution.sql = answers)
    ├── lab2/
    ├── lab3/
    ├── lab4/
    ├── lab5/
    ├── lab6/
    ├── lab7/
    ├── lab8/
    └── lab9/
```

---

## Quick start

1. **Install/connect to MySQL** (MySQL Workbench, `mysql` CLI, or any client).
2. **Run the setup script once** — it builds every database, table, and seed row:
   ```bash
   mysql -u root -p < setup/dbms_lab_setup.sql
   ```
   or open `setup/dbms_lab_setup.sql` in MySQL Workbench and execute it.
3. **Open any lab folder** and run the queries in its `solution.sql`. Each file begins with the correct `USE <database>;`.

> The setup script is **idempotent** — it drops and recreates each database, so you can re-run it any time to reset to a clean state. This is handy after Lab 5, which deletes and modifies data.

---

## Databases created by the setup script

| Database | Used by | Tables |
|----------|---------|--------|
| `sem4_basics` | Lab 1, 2 | course, student |
| `sem4_work` | Lab 3, 6, 9 | Departments, Employees, Students, Courses, Enrollments, Medical_Records, CourseCapacity, MajorHistory |
| `sem4_work1` | Lab 4, 5 | student, course, enrollement |
| `sem4_dbms` | Lab 7, 8 | student, employee1, employee2, supplier, parts, catalog |

---

## Lab index

| Lab | Topic | Database |
|-----|-------|----------|
| [Lab 1](labs/lab1) | DDL, DML, DEFAULT, ALTER | `sem4_basics` |
| [Lab 2](labs/lab2) | DELETE, FOREIGN KEY, JOIN | `sem4_basics` |
| [Lab 3](labs/lab3) | CRUD on a 6-table schema, DISTINCT | `sem4_work` |
| [Lab 4](labs/lab4) | ALTER, multi-table JOIN, aggregate | `sem4_work1` |
| [Lab 5](labs/lab5) | FK delete actions (CASCADE / SET NULL), aggregates | `sem4_work1` |
| [Lab 6](labs/lab6) | GROUP BY, HAVING, ORDER BY | `sem4_work` |
| [Lab 7](labs/lab7) | Subqueries, IN, ANY | `sem4_dbms` |
| [Lab 8](labs/lab8) | EXISTS / NOT EXISTS, EXCEPT, relational division, IS NULL, LIKE | `sem4_dbms` |
| [Lab 9](labs/lab9) | All JOIN types, self-join, nested queries, triggers | `sem4_work` |

---

## Study material

- **[docs/study_guide.md](docs/study_guide.md)** — concepts (DDL, DML, constraints, joins, subqueries, triggers, normalization, ACID) with syntax, examples, and ~30 viva questions and answers.
- **[docs/solutions.md](docs/solutions.md)** — every lab's solution queries in a single document.

---

## Notes

- Built and tested against **MySQL 8.0+**. `FULL OUTER JOIN` is emulated with `UNION`, and `EXCEPT` requires MySQL 8.0.31+.
- Each lab folder is self-contained: the `README.md` lists the questions, and `solution.sql` holds the runnable answers.
- Topics covered across all labs: DDL · DML · constraints · referential integrity · filtering · aggregation · all join types · nested & correlated subqueries · set operations · triggers.
