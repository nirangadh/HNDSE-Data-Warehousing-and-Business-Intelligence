# Lab 2: Build the star in SQL

You build the star schema in schema `warehouse`, draw its diagram, load a small seed, and ask it the first questions.

| | |
|---|---|
| Learning outcomes | LO2 |
| You build | component 3, Star schema |
| Input | your three questions from Day 1, and the database `thara` as Day 1 left it |
| Today's deliverable | working star schema, ERD screenshot and one query result |

## Before you start

1. **Check your setup.** Double-click `setup\0_check_setup.bat`. *Expected:* every line says PASS, including the lines for `days\day-1\sql\d1_registration.sql` and `days\day-2\reference\d2_schema_and_seed.sql`. If a line says FAIL, do what it says, then run the check again.
2. **Start PostgreSQL.** Double-click `setup\1_start_postgres.bat`, and keep its window open. *Expected:* a PASS line that says `thara` holds the registration system.
3. **Start DBeaver.** Double-click `setup\2_start_dbeaver.bat`, then open the connection **thara (DWBI kit)**. *Expected:* the database `thara`, with the schemas `registration` and `warehouse`.
4. **Check your input.** Open an SQL editor on `thara` and run `SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'warehouse';` *Expected:* `0`, as at the end of Day 1. If it returns more than 0, tables were made earlier. Run the clean start, `DROP TABLE IF EXISTS fact_enrollment, dim_student, dim_course, dim_date;` then run the check again.

## Objective

At the end of this lab, schema `warehouse` holds a working star: three dimensions, one fact table and the keys between them. It holds a small seed, and it answers its first questions.

In this lab, the registration system and the warehouse share one database, `thara`, in two schemas. That is only so one portable server runs both. At the institute, the warehouse runs on its own server.

> **Quick check.** After step 7, `dim_student` holds 6 rows. Which student has `student_key` 1?
>
> - [ ] Student 1, because the key copies the student's number
> - [x] Whichever student was inserted first, which is student 3010
> - [ ] The student with the lowest `student_id`, whatever the order of loading
>
> **Why:** A SERIAL key is a counter that the warehouse runs. It gives 1 to the first row inserted, 2 to the next, and so on. It is not the student's number.

## Steps

Every step says what to run, what you should see, and what to do if you do not see it. If you do not see the expected result, stop and fix that step before you go on. Run every step in the same SQL editor, one statement at a time, with Ctrl+Enter.

Results are written the way psql prints them. In DBeaver, a row such as `dim_student | 6` is one row of the result grid, and an error starts with SQL Error. [Getting started](../../getting-started.md#running-sql-in-dbeaver) shows how each result looks in DBeaver.

> **Note.** Two commands put things right, and the steps name them when you need them. The clean start, `DROP TABLE IF EXISTS fact_enrollment, dim_student, dim_course, dim_date;`, removes the four tables, for when a table is wrong. The reset, `TRUNCATE fact_enrollment, dim_student, dim_course, dim_date RESTART IDENTITY;`, empties them and starts every key at 1 again, for when the rows are wrong.

*Exercise 1: Create the star*

1. **Point the editor at the warehouse.** Open an SQL editor on the database `thara`, and run:
   `SET search_path TO warehouse;`
   *Expected:* psql prints `SET`. In DBeaver, no error appears.
   *If it fails:* `syntax error at or near "warehouse"` means the word TO is missing. Type the line exactly: SET search_path TO warehouse;
2. **Create the student dimension.**
   ```sql
   CREATE TABLE dim_student (
       student_key    SERIAL PRIMARY KEY,   -- surrogate key
       student_id     INTEGER NOT NULL,     -- natural key from OLTP
       first_name     VARCHAR(50),
       last_name      VARCHAR(50),
       email          VARCHAR(120),
       date_of_birth  DATE,
       nationality    VARCHAR(50)
   );
   ```
   *Expected:* psql prints `CREATE TABLE`. In DBeaver, no error appears.
   *If it fails:* `relation "dim_student" already exists` means the tables are there from an earlier try. Run the clean start, `DROP TABLE IF EXISTS fact_enrollment, dim_student, dim_course, dim_date;` Then run steps 2 to 5 again.
3. **Create the course dimension.**
   ```sql
   CREATE TABLE dim_course (
       course_key     SERIAL PRIMARY KEY,   -- surrogate key
       course_id      INTEGER NOT NULL,     -- natural key from OLTP
       course_name    VARCHAR(120),
       department     VARCHAR(80),          -- denormalised onto every row
       credits        INTEGER,
       level          VARCHAR(20)
   );
   ```
   *Expected:* psql prints `CREATE TABLE`. In DBeaver, no error appears.
   *If it fails:* `syntax error at or near "course_name"` means a comma is missing at the end of the line before. Every column but the last ends with a comma.
4. **Create the date dimension: one row per academic term.** `full_date` is the first day of each term.
   ```sql
   CREATE TABLE dim_date (           -- one row per academic term
       date_key       SERIAL PRIMARY KEY,
       full_date      DATE NOT NULL,     -- the first day of the term
       semester       VARCHAR(20),
       academic_year  VARCHAR(9),        -- e.g. '2023/2024'
       month          INTEGER,           -- month of full_date
       year           INTEGER,           -- calendar year of full_date
       quarter        INTEGER            -- calendar quarter of full_date
   );
   ```
   *Expected:* psql prints `CREATE TABLE`. In DBeaver, no error appears.
   *If it fails:* `type "dtae" does not exist` means a type name is mistyped. Check each type against the command: DATE, VARCHAR, INTEGER.
5. **Create the fact table last, because its foreign keys point at the three dimensions.** Its last line writes the grain as a rule.
   ```sql
   CREATE TABLE fact_enrollment (
       enrollment_key    SERIAL PRIMARY KEY,
       student_key       INTEGER NOT NULL REFERENCES dim_student(student_key),
       course_key        INTEGER NOT NULL REFERENCES dim_course(course_key),
       date_key          INTEGER NOT NULL REFERENCES dim_date(date_key),
       grade             VARCHAR(2),          -- outcome: a letter, never added; empty until entered
       enrollment_count  INTEGER NOT NULL DEFAULT 1,  -- additive measure: 1 on every row
       CONSTRAINT fact_enrollment_one_per_grain
           UNIQUE (student_key, course_key, date_key) -- the grain: one row per student, course and term
   );
   ```
   *Expected:* psql prints `CREATE TABLE`. In DBeaver, no error appears.
   *If it fails:* `relation "dim_students" does not exist` means a table name in REFERENCES is mistyped. The dimensions are dim_student, dim_course and dim_date.

*Exercise 2: Draw the diagram and load the seed*

6. **Open the diagram of schema `warehouse` and save it.** In the Database Navigator, open **thara (DWBI kit)**, then **Schemas**. Right-click `warehouse`, then choose **View Diagram**. On the diagram's toolbar, choose **Save diagram in external format**. Choose PNG and save the file as `erd.png`.
   *Expected:* four tables. `fact_enrollment` has three lines, one to each of `dim_student`, `dim_course` and `dim_date`, and no line joins two dimensions. The file `erd.png` is saved.
   *If it fails:* tables with no lines between them mean the foreign keys are missing. Run the clean start, `DROP TABLE IF EXISTS fact_enrollment, dim_student, dim_course, dim_date;` Then run steps 2 to 5 again.

   ![The diagram of schema warehouse. fact_enrollment has three key lines: to dim_student, to dim_course and to dim_date. No line joins two dimensions.](img/warehouse-erd.svg "The star: one fact, three dimensions, three lines.")
7. **Load the student rows of the seed: 6 of the institute's 24 students.** Their dates of birth come from the admissions registry, which Day 3 integrates. One date of birth is empty, written NULL: Day 3 shows why.
   ```sql
   INSERT INTO dim_student (student_id, first_name, last_name, email, date_of_birth, nationality) VALUES
   (3010, 'Lahiru', 'Peiris', 'lahiru.p@thara.example', NULL, 'Sri Lankan'),
   (3011, 'Achini', 'Rajapaksa', 'achini.r@thara.example', '2003-03-12', 'Sri Lankan'),
   (3012, 'Kasun', 'Dissanayake', 'kasun.d@thara.example', '1999-10-21', 'Sri Lankan'),
   (3013, 'Nadeesha', 'Ekanayake', 'nadeesha.e@thara.example', '2000-08-13', 'Sri Lankan'),
   (3014, 'Buddhika', 'Karunaratne', 'buddhika.k@thara.example', '2003-01-08', 'Sri Lankan'),
   (3015, 'Hansi', 'Weerasinghe', 'hansi.w@thara.example', '1999-04-19', 'Sri Lankan');
   ```
   *Expected:* psql prints `INSERT 0 6`, and DBeaver shows Updated Rows 6. The 0 in psql's line is always 0.
   *If it fails:* `date/time field value out of range` means a date is not a real date or not written year-month-day. Copy the dates exactly.
8. **Load the course rows.**
   ```sql
   INSERT INTO dim_course (course_id, course_name, department, credits, level) VALUES
   (2001, 'Database Systems', 'Computing', 15, 'Level 4'),
   (2002, 'Web Development', 'Computing', 15, 'Level 4'),
   (2003, 'Object Oriented Programming', 'Computing', 20, 'Level 4'),
   (2004, 'Data Warehousing and Business Intelligence', 'Computing', 15, 'Level 4'),
   (2005, 'Financial Accounting', 'Business', 15, 'Level 4'),
   (2006, 'Marketing Principles', 'Business', 15, 'Level 4'),
   (2007, 'Networking Fundamentals', 'Computing', 20, 'Level 4');
   ```
   *Expected:* psql prints `INSERT 0 7`, and DBeaver shows Updated Rows 7.
   *If it fails:* `syntax error at or near "Computing"` means the value before it lost its closing quote mark. Every name sits between two single quotes.
9. **Load the four terms.**
   ```sql
   INSERT INTO dim_date (full_date, semester, academic_year, month, year, quarter) VALUES
   ('2023-09-01', 'Semester 1', '2023/2024', 9, 2023, 3),
   ('2024-02-01', 'Semester 2', '2023/2024', 2, 2024, 1),
   ('2024-09-01', 'Semester 1', '2024/2025', 9, 2024, 3),
   ('2025-02-01', 'Semester 2', '2024/2025', 2, 2025, 1);
   ```
   *Expected:* psql prints `INSERT 0 4`, and DBeaver shows Updated Rows 4.
   *If it fails:* `null value in column "full_date"` means a row has no date. full_date is NOT NULL: every term needs its date.
10. **Load the fact rows last: all 19 enrollments of those 6 students.** Each row names a student, a course and a term by their surrogate keys.
    ```sql
    INSERT INTO fact_enrollment (student_key, course_key, date_key, grade, enrollment_count) VALUES
    (1, 1, 3, 'A', 1),
    (1, 2, 4, NULL, 1),
    (2, 4, 3, 'D', 1),
    (2, 5, 3, 'F', 1),
    (2, 7, 4, NULL, 1),
    (3, 1, 3, 'F', 1),
    (3, 3, 4, NULL, 1),
    (4, 2, 3, 'A', 1),
    (4, 4, 4, NULL, 1),
    (5, 1, 1, 'A', 1),
    (5, 6, 3, 'A', 1),
    (6, 3, 3, 'C', 1),
    (6, 7, 4, NULL, 1),
    (1, 4, 1, 'F', 1),
    (2, 5, 2, 'F', 1),
    (3, 1, 2, 'A', 1),
    (4, 7, 2, 'C', 1),
    (5, 3, 1, 'B', 1),
    (6, 1, 2, 'C', 1);
    ```
    *Expected:* psql prints `INSERT 0 19`, and DBeaver shows Updated Rows 19.
    *If it fails:* `is not present in table "dim_date"` means a fact row points at a key that does not exist. Load all three dimensions first, and copy the keys exactly. `Key (student_key)=(1) is not present` after a second try means the keys moved past 1. Run the reset, `TRUNCATE fact_enrollment, dim_student, dim_course, dim_date RESTART IDENTITY;` Then run steps 7 to 10 once each. `violates unique constraint "fact_enrollment_one_per_grain"` means the fact rows are loaded already. Run step 11 to check the counts.
11. **Count the rows in each table of the star.**
    ```sql
    SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
    UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
    UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
    UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;
    ```
    *Expected:* `dim_student | 6`, `dim_course | 7`, `dim_date | 4` and `fact_enrollment | 19`.
    *If it fails:* `relation "dim_student" does not exist` means the editor is not pointed at the warehouse. Run step 1 again. A count above 6, 7, 4 or 19, such as `dim_student | 12`, means a load step ran twice. Run the reset, `TRUNCATE fact_enrollment, dim_student, dim_course, dim_date RESTART IDENTITY;` Then run steps 7 to 10 once each.

*Exercise 3: Ask the first questions*

12. **Run the first analytical query: enrollments per term, the sum of the measure.** The totals are smaller than Day 1's, because the seed holds 6 students, not 24.
    ```sql
    SELECT dd.semester, dd.academic_year,
           SUM(fe.enrollment_count) AS total_enrollments
    FROM fact_enrollment fe
    JOIN dim_date dd ON fe.date_key = dd.date_key
    GROUP BY dd.semester, dd.academic_year
    ORDER BY dd.academic_year, dd.semester;
    ```
    *Expected:* four rows: `Semester 1 | 2023/2024 | 3`, `Semester 2 | 2023/2024 | 4`, `Semester 1 | 2024/2025 | 7` and `Semester 2 | 2024/2025 | 5`.
    *If it fails:* `must appear in the GROUP BY clause` means a selected column is missing from GROUP BY. Group by semester and academic_year.
13. **Ask a question by department.** It needs 1 join, because department sits on dim_course. COUNT(*) gives the same totals as SUM(enrollment_count), because every row counts once.
    ```sql
    SELECT dc.department, COUNT(*) AS total_enrollments
    FROM fact_enrollment fe
    JOIN dim_course dc ON fe.course_key = dc.course_key
    GROUP BY dc.department
    ORDER BY dc.department;
    ```
    *Expected:* `Business | 3` and `Computing | 16`.
    *If it fails:* `missing FROM-clause entry for table "dc"` means the JOIN to dim_course is missing. The alias dc must be defined before it is used.

Now test the star against your questions. Work on your own. Take your three Day 1 questions. For each one, write which dimensions it groups by and which measure it adds up.

You are finished when each question names its dimensions and its measure, or names the dimension or column the star still lacks.

If you are stuck: a question about lecturers needs a fourth dimension, and the extension below adds it. Campus belongs on `dim_student`, but the registration system does not hold it, so Day 4 adds it from the admissions registry.

**Optional extension.** Add `dim_instructor`, and a key for it on the fact. Write the SQL yourself, from steps 2 and 5. The registration system's `instructors` table has the columns to copy.

## Prove it

Run these two checks in the same editor, and paste the output into your evidence.

```sql
SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;
```

*Expected:* `dim_student | 6`, `dim_course | 7`, `dim_date | 4`, `fact_enrollment | 19`.

```sql
SELECT dd.semester, dd.academic_year,
       SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dd.semester, dd.academic_year
ORDER BY dd.academic_year, dd.semester;
```

*Expected:* `(4 rows)`, one row per term, with `Semester 1 | 2024/2025 | 7` the largest.

## Break it

First, insert a fact row whose student does not exist yet.

```sql
INSERT INTO fact_enrollment (student_key, course_key, date_key, grade, enrollment_count)
VALUES (99, 1, 1, 'A', 1);
```

You see `violates foreign key constraint "fact_enrollment_student_key_fkey"` and `Key (student_key)=(99) is not present`. The error names the foreign key and the missing key value. There is nothing to undo: the row was refused. Load dimensions before facts.

Second, record the same enrollment twice in the fact table.

```sql
INSERT INTO fact_enrollment (student_key, course_key, date_key, grade, enrollment_count)
VALUES (1, 1, 3, 'A', 1);
```

You see `violates unique constraint "fact_enrollment_one_per_grain"`. The error names the grain rule: one student, one course and one term may have one row only. There is nothing to undo: the row was refused. On Day 3, the ETL removes duplicates before they reach the warehouse.

## If your result is wrong

The correct output of today is in `reference/`: [d2_schema_and_seed.sql](reference/d2_schema_and_seed.sql) builds the finished star with its seed. You may use it whenever you need to, and it costs you no marks. It means one bad result never blocks the rest of the module.

To run it, double-click `setup\open_psql.bat` and run `psql -d thara -f ..\days\day-2\reference\d2_schema_and_seed.sql`. *Expected:* the last lines are `INSERT 0 19` and `RESET`. It drops and rebuilds the four tables in schema `warehouse` only, so you can run it again. Then go back to step 11 in DBeaver and check the counts.

## Today's deliverable

The plan names it: working star schema, ERD screenshot and one query result.

That is three things, made by you alone. The working star is the four tables in your schema `warehouse`, with the seed, as Prove it shows. The ERD screenshot is `erd.png` from step 6. ERD means entity relationship diagram. The one query result is a screenshot of step 12's result. Save it as `day-2/step-12.png`.

## Evidence

Keep these in folder `day-2` of your evidence repository. [Getting started](../../getting-started.md#your-evidence-repository) shows how to make it.

- The diagram of schema `warehouse`, saved as `day-2/erd.png`.
- The result of step 12, saved as `day-2/step-12.png`.
- The output of the two Prove it checks.

## Thara connection

The Head of Computing asked how many enrollments ended in a fail in each department. Today you built the star that answers it with one join, from `fact_enrollment` to `dim_course`. The Dean will look at your diagram and ask whether it can be read without help. Day 4 empties the star and loads every enrollment into it.
