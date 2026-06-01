# Lab 8 — EXISTS, EXCEPT, Relational Division, NULL & LIKE

**Database:** `sem4_dbms`

## Concepts
Correlated subqueries with `EXISTS` / `NOT EXISTS`, `EXCEPT`, relational division (supplies-all-parts), `IS NULL` / `IS NOT NULL`, and `LIKE` / `NOT LIKE`.

## Tasks
- **Q1.** `sid`s of suppliers who supplied some red part.
- **Q2.** Parts which are not supplied by any supplier.
- **Q3.** `sid`s of suppliers who supplied a proper subset of parts (EXISTS with EXCEPT).
- **Q4.** `sid`s of suppliers who supplied all parts (both via nested `NOT EXISTS` and `NOT EXISTS` with `EXCEPT`).
- **Q5.** Retrieve `sid`s of suppliers whose rating > 10 and who supplied every red part.
- **Q6.** Query on comparison with NULL (`IS` / `IS NOT`).
- **Q7.** Query using a regular-expression pattern (`LIKE` / `NOT LIKE`).

See [`solution.sql`](solution.sql) for the answers.
