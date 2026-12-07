# Lab 5: OLAP operations

You restore the warehouse, then write each OLAP operation as a query: slice, dice, drill down, roll up and pivot. Then you return several levels in one pass, read every empty cell, and sketch the dashboard Day 6 builds.

| | |
|---|---|
| Learning outcomes | LO4, LO5 |
| You build | component 6, OLAP query shapes, and component 7, Dashboard |
| Input | `dw_complete.sql`, restored from `days\day-4\reference` by the launcher |
| Today's deliverable | five OLAP queries, one per operation, and a dashboard sketch |

## Before you start

Today's queries only read the warehouse. You make no files in `days`, and only your evidence in `work`.

1. **Check your setup.** Double-click `setup\0_check_setup.bat`. *Expected:* every line says PASS, including the lines for `days\day-4\reference\dw_complete.sql` and `days\day-5\reference\d5_olap_queries.sql`. If a line says FAIL, do what it says, then run the check again.
2. **Start PostgreSQL.** Double-click `setup\1_start_postgres.bat`. *Expected:* a line that says `PASS  PostgreSQL is running`, or `PASS  PostgreSQL is already running`. Keep its window open.

## Objective

At the end of this lab, you have written each OLAP operation as one query, on the same 73 enrollments. You can read a roll-up's empty cells, and tell a subtotal from a grade nobody entered. And you have a paper sketch of the Dean's dashboard, ready for Day 6.

> **Quick check.** You and a classmate run step 13. In your psql window, two grade cells are blank. On the classmate's screen in DBeaver, the same two cells say [NULL]. Who has the right result?
>
> - [x] Both of you: psql leaves a missing value blank, and DBeaver writes [NULL] in its place
> - [ ] Only you, because a total never shows [NULL]
> - [ ] Only the classmate, because a blank cell means the query failed
>
> **Why:** Both tools show the same result: two rows with no grade. Only the is_total column tells them apart: 1 on the total, 73, and 0 on the 18 grades not entered yet.

## Steps

Every step says what to run, what you should see, and what to do if you do not see it. If you do not see the expected result, stop and fix that step before you go on.

Today runs in psql, in the window that `setup\open_psql.bat` opens. psql prints each result as text, in the `name | value` form these steps show. A cell with no value is blank. DBeaver shows the same results in a grid, and writes [NULL] in a cell with no value. [Getting started](../../getting-started.md#running-sql-in-dbeaver) shows how each result looks in DBeaver.

To run a query of more than one line, copy it from this sheet and paste it at the `thara=#` prompt with Ctrl+V. psql runs it when it reaches the semicolon.

*Exercise 1: Restore and check*

Step 1 runs a launcher from the `setup` folder. From step 2 on, type or paste each command at the `thara=#` prompt and press Enter.

1. **Restore the warehouse: double-click setup\restore_warehouse.bat, so everyone starts from the same rows.**
   *Expected:* The window shows some setval tables, then `Rows: dim_student, dim_course, dim_date, fact_enrollment = 20 7 4 73` and `PASS  The warehouse is restored: 20, 7, 4 and 73 rows.` Press any key to close it.
   *If it fails:* `FAIL  PostgreSQL is not running` means the server is stopped. Double-click setup\1_start_postgres.bat, then restore again. If you typed psql -d thara -f dw_complete.sql at the `thara=#` prompt, psql shows `thara-#` and waits. Type \r and press Enter, then \q, and use the launcher.
2. **Double-click setup\open_psql.bat, type psql -d thara and press Enter. Then point psql at the warehouse.**
   `SET search_path TO warehouse;`
   *Expected:* psql prints `SET`.
   *If it fails:* `Connection refused` means PostgreSQL is not running. Double-click setup\1_start_postgres.bat, then type psql -d thara again. `syntax error at or near "warehouse"` means the word TO is missing. Type the line exactly.
3. **Check the restore: count the rows in each table.**
   ```sql
   SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
   UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
   UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
   UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;
   ```
   *Expected:* `dim_student | 20`, `dim_course | 7`, `dim_date | 4` and `fact_enrollment | 73`.
   *If it fails:* `dim_student | 6` and `fact_enrollment | 19` mean the warehouse still holds the Day 2 seed, so the restore did not run. Go back to step 1. `relation "dim_student" does not exist` means psql is not pointed at the warehouse. Run step 2 again.

*Exercise 2: Slice and dice*

A slice fixes one value of one dimension. A dice fixes values on several dimensions at once.

4. **Slice: fix one term, Semester 1 of 2024/2025, and compare departments.**
   ```sql
   SELECT dc.department, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_student ds ON fe.student_key = ds.student_key
   JOIN dim_course dc ON fe.course_key = dc.course_key
   JOIN dim_date dd ON fe.date_key = dd.date_key
   WHERE dd.academic_year = '2024/2025' AND dd.semester = 'Semester 1'
   GROUP BY dc.department
   ORDER BY dc.department;
   ```
   *Expected:* `Business | 6` and `Computing | 25`.
   *If it fails:* `Computing | 41` means the semester condition is missing, so you sliced a year, not a term. Fix both academic_year and semester.
5. **Dice: Computing courses in 2024/2025 at the Colombo and Kandy campuses, by campus and semester.**
   ```sql
   SELECT ds.campus, dd.semester, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_student ds ON fe.student_key = ds.student_key
   JOIN dim_course dc ON fe.course_key = dc.course_key
   JOIN dim_date dd ON fe.date_key = dd.date_key
   WHERE dc.department = 'Computing'
     AND dd.academic_year = '2024/2025'
     AND ds.campus IN ('Colombo', 'Kandy')
   GROUP BY ds.campus, dd.semester
   ORDER BY ds.campus, dd.semester;
   ```
   *Expected:* Four rows, from `Colombo | Semester 1 | 7` to `Kandy | Semester 2 | 2`.
   *If it fails:* `(2 rows)` means a campus name does not match the data. Campus values start with a capital letter: Colombo, Kandy.

*Exercise 3: Drill down and roll up*

Drill down adds detail, one level at a time. Roll up removes it again, and ROLLUP gives every level in one query.

6. **Drill down, level 1: enrollments per academic year.**
   ```sql
   SELECT dd.academic_year, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_date dd ON fe.date_key = dd.date_key
   GROUP BY dd.academic_year
   ORDER BY dd.academic_year;
   ```
   *Expected:* `2023/2024 | 21` and `2024/2025 | 52`.
   *If it fails:* `missing FROM-clause entry for table "dd"` means the JOIN to dim_date is missing. Join it before you group by its columns.
7. **Drill down, level 2: split each year into its semesters.**
   ```sql
   SELECT dd.academic_year, dd.semester, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_date dd ON fe.date_key = dd.date_key
   GROUP BY dd.academic_year, dd.semester
   ORDER BY dd.academic_year, dd.semester;
   ```
   *Expected:* Four rows, including `2024/2025 | Semester 1 | 31`.
   *If it fails:* `must appear in the GROUP BY clause` means semester is selected but not grouped. Add dd.semester to GROUP BY.
8. **Drill down, level 3: split one term into its courses.**
   ```sql
   SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_course dc ON fe.course_key = dc.course_key
   JOIN dim_date dd ON fe.date_key = dd.date_key
   WHERE dd.academic_year = '2024/2025' AND dd.semester = 'Semester 1'
   GROUP BY dc.course_name
   ORDER BY enrollments DESC, dc.course_name;
   ```
   *Expected:* Six rows, from `Database Systems | 9` to `Marketing Principles | 3`.
   *If it fails:* `Database Systems | 11` means the semester condition is missing, so you see the whole year. Fix the term with both conditions.
9. **Roll up: courses into departments into the total, in one query.**
   ```sql
   SELECT dc.department, dc.course_name, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_course dc ON fe.course_key = dc.course_key
   GROUP BY ROLLUP (dc.department, dc.course_name)
   ORDER BY dc.department, dc.course_name;
   ```
   *Expected:* Ten rows, including the subtotals `Business | | 18` and `Computing | | 55` and the total `| | 73`. psql leaves the rolled-up cells empty, and DBeaver shows [NULL] in them.
   *If it fails:* `(15 rows)` means the ROLLUP columns are in the wrong order. Write the coarser level first: ROLLUP (dc.department, dc.course_name). `must appear in the GROUP BY clause` means ROLLUP leaves out a column the SELECT shows. Name both columns in ROLLUP.

*Exercise 4: Pivot*

A pivot turns the values of one column into columns of their own.

10. **Pivot: one row per course, one column per academic year.**
    ```sql
    SELECT dc.course_name,
           SUM(fe.enrollment_count) FILTER (WHERE dd.academic_year = '2023/2024') AS "2023/2024",
           SUM(fe.enrollment_count) FILTER (WHERE dd.academic_year = '2024/2025') AS "2024/2025"
    FROM fact_enrollment fe
    JOIN dim_course dc ON fe.course_key = dc.course_key
    JOIN dim_date dd ON fe.date_key = dd.date_key
    GROUP BY dc.course_name
    ORDER BY dc.course_name;
    ```
    *Expected:* Seven rows, including `Database Systems | 7 | 11`.
    *If it fails:* `Database Systems | | 11` means a FILTER value does not match the data, so the cell is empty. The academic year is written 2023/2024, with a slash. `syntax error at or near "dd"` means FILTER is missing the word WHERE. Write FILTER (WHERE ...).

*Exercise 5: Many levels in one pass*

These three steps return several levels in one pass. Read every empty cell: is it a subtotal, or a value nobody entered?

11. **GROUPING SETS: department totals, campus totals and the grand total in one pass.**
    ```sql
    SELECT dc.department, ds.campus, SUM(fe.enrollment_count) AS enrollments
    FROM fact_enrollment fe
    JOIN dim_student ds ON fe.student_key = ds.student_key
    JOIN dim_course dc ON fe.course_key = dc.course_key
    GROUP BY GROUPING SETS ((dc.department), (ds.campus), ())
    ORDER BY dc.department, ds.campus;
    ```
    *Expected:* Seven rows, including `Business | | 18`, `| Unknown | 11` and the total `| | 73`. psql leaves a cell empty where its column is totalled, and DBeaver shows [NULL] there.
    *If it fails:* `(6 rows)` means the empty set () is missing, so there is no grand total. Add () to GROUPING SETS. If the total `| | 73` is the first row, the ORDER BY line is missing. Without ORDER BY, rows come in any order.
12. **CUBE with GROUPING(): every combination of department and campus, each subtotal marked.**
    ```sql
    SELECT dc.department, ds.campus,
           GROUPING(dc.department) AS all_departments,
           GROUPING(ds.campus) AS all_campuses,
           SUM(fe.enrollment_count) AS enrollments
    FROM fact_enrollment fe
    JOIN dim_student ds ON fe.student_key = ds.student_key
    JOIN dim_course dc ON fe.course_key = dc.course_key
    GROUP BY CUBE (dc.department, ds.campus)
    ORDER BY dc.department, ds.campus;
    ```
    *Expected:* 15 rows, ending with the total `| | 1 | 1 | 73`. In DBeaver, the empty department and campus cells show [NULL].
    *If it fails:* `arguments to GROUPING must be grouping expressions` means GROUPING() names a column that is not in the CUBE. Use only dc.department and ds.campus.
13. **Tell a subtotal from a grade not entered yet, with GROUPING().**
    ```sql
    SELECT fe.grade, GROUPING(fe.grade) AS is_total, SUM(fe.enrollment_count) AS enrollments
    FROM fact_enrollment fe
    GROUP BY ROLLUP (fe.grade)
    ORDER BY fe.grade;
    ```
    *Expected:* Two rows with an empty grade. `| 0 | 18` is the 18 grades not entered yet: 14 in the term still running and 4 in terms that have ended. `| 1 | 73` is the total. DBeaver shows [NULL] in both grade cells.
    *If it fails:* `(7 rows)` means ROLLUP is missing, so there is no total row to mark. Write GROUP BY ROLLUP (fe.grade).

*Exercise 6: Sketch a dashboard*

Work on your own, on paper. The group sketch from the theory session was practice; this one is yours. Sketch the Dean's dashboard, the one Day 6 builds in Metabase. The Dean decides where to open another intake, and which courses grow. The dashboard answers five questions, with two filters for the whole page: academic year and department.

- How do enrollments change from term to term?
- How many enrollments has each course?
- How many enrollments has each campus?
- Which five courses have the most enrollments?
- What are the total enrollments, and how many grades are missing for terms that have ended?

For each question, draw one visual. Beside it, write the question, the measure, the grouping, the kind of chart, and the step whose query gives its numbers. For the missing-grades card, write its target too.

![A dashboard sketch on one page. At the top, the title, the Dean's decision and two filters, academic year and department. Below them, five boxes, one per visual. The first is filled in as an example: a line chart of enrollments by term, from step 7. The others list what to write: question, measure, grouping, chart and step. The fifth box holds two number cards: total enrollments, and missing grades with the target 0.](img/dashboard-sketch.svg "One page, five visuals, two filters. Day 6 builds it.")

You are finished when one page holds five visuals, each with its question, measure, grouping, chart and step, and the two filters. If you are stuck, reuse today's steps: 7 for the trend, 9 and 11 for the bars and the top five. The number cards are in the notes, Idea 2.

## Prove it

Run these two queries in psql after step 13. They check today's totals against the fact table itself. Copy their output into your evidence.

```sql
SELECT COUNT(*) AS fact_rows FROM fact_enrollment;

SELECT dc.department, ds.campus,
       GROUPING(dc.department) AS all_departments,
       GROUPING(ds.campus) AS all_campuses,
       SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
GROUP BY CUBE (dc.department, ds.campus)
ORDER BY dc.department, ds.campus;
```

*Expected:* `73`: the same total as every roll-up. Then the total row: psql prints `| | 1 | 1 | 73`, and DBeaver shows [NULL] in its first two cells.

## Break it

Roll up the grades and read the empty rows without GROUPING().

```sql
SELECT fe.grade, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
GROUP BY ROLLUP (fe.grade)
ORDER BY fe.grade;
```

You see two rows with an empty grade: `| 18` and `| 73`. In DBeaver both show [NULL]. Nothing on screen says which one is the total.

To check, run step 13: GROUPING() is 1 on the total and 0 on the grades not entered yet. The fix: always add GROUPING() when a column can hold real empty values.

## If your result is wrong

First, check the warehouse. If step 3 does not show 20, 7, 4 and 73, do step 1 again: the launcher restores the warehouse from `days\day-4\reference\dw_complete.sql`. Then do step 2 again.

If a query's result is still wrong, the correct output of today is in `reference/`. [d5_olap_queries.sql](reference/d5_olap_queries.sql) holds steps 3 to 13. To see every correct result, type this at the `thara=#` prompt:

`\i ../days/day-5/reference/d5_olap_queries.sql`

psql runs each query and prints its result under its step number, so you can compare. The file is in `days\day-5\reference`, and it only reads the warehouse. You may use it whenever you need to, and it costs you no marks. One bad result never blocks the rest of the module.

## Today's deliverable

The plan names it: five OLAP queries, one per operation, and a dashboard sketch.

That is two things, made by you alone. The five queries are steps 4, 5, 7, 9 and 10: slice, dice, drill down, roll up and pivot. Keep each one with its psql output. The dashboard sketch is your page from Exercise 6. Day 6 builds it in Metabase, so it is your plan for that day.

## Evidence

Keep these in folder `day-5` of your evidence repository. [Getting started](../../getting-started.md#your-evidence-repository) shows how to make it.

- `five-operations.txt`: the five queries, each with its psql output, then the output of Prove it. To copy from the psql window, drag across the text with the mouse, then press Enter. Paste into Notepad, and save the file in your `work` folder before you upload it.
- `dashboard-sketch.jpg`: a photograph of your dashboard sketch.

## Thara connection

The Dean asked for totals by department, by campus and in total. Step 11 gives all three in one pass, and each adds up to 73. The Registrar can now tell a grade not entered yet from a total. On Day 6, the Dean's dashboard reads these same rows.
