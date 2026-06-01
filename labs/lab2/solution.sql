-- ============================================================
-- LAB 2 — CRUD, Foreign Keys & JOIN
-- Database: sem4_basics   (tables: course [parent], student [child])
-- ============================================================
USE sem4_basics;

-- 1/2. Retrieve selected columns with a filter
SELECT stud_name, stud_age, course FROM student WHERE stud_name = 'PRINCE';

-- 3. Update existing data
UPDATE student SET course = 'B-TECH IT' WHERE stud_id = 1;

-- 4. Delete a record
DELETE FROM student WHERE stud_name = 'RAKESH';

-- 5/6/7. The parent (course) and child (student with FK) tables already
--        exist via the setup script. The child's FK is:
--          FOREIGN KEY (c_id) REFERENCES course(cid)

-- 8. Main task: fetch each student's course name using JOIN + foreign key
SELECT student.stud_name, course.cname
FROM student
JOIN course ON student.c_id = course.cid;
