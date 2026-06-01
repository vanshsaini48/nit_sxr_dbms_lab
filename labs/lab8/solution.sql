-- ============================================================
-- LAB 8 — EXISTS, EXCEPT, Relational Division, NULL & LIKE
-- Database: sem4_dbms
-- ============================================================
USE sem4_dbms;

-- Q1: suppliers who supplied some red part (two ways)
SELECT sid FROM catalog
WHERE pid IN (SELECT pid FROM parts WHERE color = 'red');

SELECT sid FROM catalog c
WHERE EXISTS (SELECT * FROM parts p WHERE c.pid = p.pid AND p.color = 'red');

-- Q2: parts not supplied by any supplier (two ways)
SELECT pid FROM parts
WHERE pid NOT IN (SELECT pid FROM catalog);

SELECT pid FROM parts p
WHERE NOT EXISTS (SELECT * FROM catalog c WHERE c.pid = p.pid);

-- Q3: suppliers who supplied a PROPER SUBSET of parts (EXISTS + EXCEPT)
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE EXISTS (
    SELECT pid FROM parts
    EXCEPT
    SELECT c2.pid FROM catalog c2 WHERE c2.sid = c1.sid
);

-- Q4: suppliers who supplied ALL parts (relational division)
--  (a) nested NOT EXISTS
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts p
    WHERE NOT EXISTS (
        SELECT * FROM catalog c2 WHERE c2.sid = c1.sid AND c2.pid = p.pid
    )
);
--  (b) NOT EXISTS with EXCEPT
SELECT DISTINCT c1.sid
FROM catalog c1
WHERE NOT EXISTS (
    SELECT pid FROM parts
    EXCEPT
    SELECT c2.pid FROM catalog c2 WHERE c2.sid = c1.sid
);

-- Q5: suppliers whose rating > 10 AND who supply every red part
SELECT s.sid
FROM supplier s
WHERE s.rating > 10
  AND NOT EXISTS (
      SELECT pid FROM parts p
      WHERE p.color = 'red'
        AND NOT EXISTS (
            SELECT * FROM catalog c WHERE c.sid = s.sid AND c.pid = p.pid
        )
  );

-- Q6: comparison with NULL
SELECT * FROM supplier WHERE sname IS NOT NULL;
SELECT * FROM supplier WHERE sname IS NULL;

-- Q7: pattern matching
SELECT * FROM supplier WHERE sname LIKE 'H%';
SELECT * FROM supplier WHERE sname NOT LIKE 'H%';
