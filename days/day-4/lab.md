# Lab 4: Load the warehouse

You reduce yesterday's conformed file to the four tables of the star, and give every row a key that belongs to the warehouse. Then you load them with psql, and ask the warehouse its first roll-up question.

| | |
|---|---|
| Learning outcomes | LO3, LO4 |
| You build | component 5, Loaded warehouse, and component 6, OLAP query shapes |
| Input | `enrollments_conformed.csv`, from `work\day-3` or `days\day-3\reference` |
| Today's deliverable | populated warehouse, before and after quality table, first roll-up query |

## Before you start

You work in your own folder, `work\day-4`, never in `days`. A new download of the module files replaces everything in `days`.

1. **Check your setup.** Double-click `setup\0_check_setup.bat`. *Expected:* every line says PASS, including the lines for `days\day-2\reference\d2_schema_and_seed.sql`, `days\day-3\reference\enrollments_conformed.csv` and `days\day-4\reference\dw_complete.sql`. If a line says FAIL, do what it says, then run the check again.
2. **Make your Day 4 folder.** In File Explorer, open your kit folder, then `work`. Press Ctrl+Shift+N to make a new folder, type `day-4`, and press Enter. *Expected:* an empty folder, `work\day-4`.
3. **Copy your conformed file.** Open `work\day-3`. Click `enrollments_conformed.csv`, press Ctrl+C, open `work\day-4` and press Ctrl+V. Copy it, never move it: it is part of your Day 3 evidence. *Expected:* `enrollments_conformed.csv` in `work\day-4`, and still in `work\day-3`. If you have no file of your own, copy `days\day-3\reference\enrollments_conformed.csv` instead. Both give the same warehouse.
4. **Copy the skeleton notebook.** Open `days\day-4\notebooks`. Click `d4_load_skeleton.ipynb`, press Ctrl+C, open `work\day-4` and press Ctrl+V. Work only in this copy. *Expected:* two files in `work\day-4`.
5. **Start Jupyter, open the notebook and run its first cell.** Double-click `setup\3_start_jupyter.bat`, and keep its window open. In the file list on the left, double-click `day-4`, then `d4_load_skeleton.ipynb`. Click the first code cell, Checkpoint 0, and press Shift+Enter. *Expected:* `Checkpoint 0 passed: enrollments_conformed.csv has 73 rows and 24 columns.` If it stops with an error, the error says which file to copy. Copy it, then run the reset.

![Where the Day 4 files go. Copy enrollments_conformed.csv from work\day-3, and the skeleton notebook from days\day-4\notebooks, into work\day-4. The notebook saves four CSV files beside them. psql moves into work\day-4 and loads the four files into the warehouse. The restore reads dw_complete.sql from days\day-4\reference.](img/files-journey.svg "Copy, never move. The notebook and psql both work in work\day-4.")

## Objective

At the end of this lab, the warehouse holds 20 students, 7 courses, 4 terms and 73 enrollments. You load them yourself, then restore the reference copy. Your quality table shows what the load did to Day 3's checks. And the warehouse has answered its first roll-up question: enrollments per term, per year and in total.

> **Quick check.** At step 11, a classmate's psql prints `dim_student.csv: No such file or directory`. The notebook saved all four files, and step 5 printed `(20, 11)`. What happened?
>
> - [ ] The files were saved with their index, so psql cannot read them
> - [x] psql is still in `work`, because step 7 was skipped, so it looks for the file in the wrong folder
> - [ ] Step 10 was skipped, so the table still holds the Day 2 rows
>
> **Why:** Backslash-copy reads the file from the folder psql is in. `open_psql` starts in `work`, and the files are in `work\day-4`. Step 7, `\cd day-4`, moves psql there.

## Steps

Every step says what to run, what you should see, and what to do if you do not see it. If you do not see the expected result, stop and fix that step before you go on.

Today uses two tools. Steps 1 to 5 run in your notebook, one cell each: copy the step's command into the empty cell below it, then press Shift+Enter. Steps 6 to 20 run in psql, in the window that `setup\open_psql.bat` opens, apart from step 17, which runs a launcher. psql is not DBeaver: backslash-copy runs only in psql. psql prints its results as text, in the `name | value` form these steps show.

> **Note.** Two commands put things right, and the steps name them when you need them. In the notebook, the reset is **Kernel**, then **Restart Kernel and Run All Cells**, then **Restart**. In psql, the Day 2 rebuild is one line, typed at the `thara=#` prompt once step 7 has moved psql into `work\day-4`:
>
> `\i ../../days/day-2/reference/d2_schema_and_seed.sql`
>
> It puts the four warehouse tables back as Day 2 left them, with 6, 7, 4 and 19 rows, and ends with `RESET`. Then go on from step 8, because the rebuild also resets where psql points.

*Part 1: Reduction and load*

*Exercise 1: Check and reduce*

These steps run in your notebook, at the `[ ]:` prompt. Step 1 goes in the empty cell after Checkpoint 0.

1. **Check yesterday's output against the Day 3 numbers.**
   ```python
   import pandas as pd
   conf = pd.read_csv("enrollments_conformed.csv")
   conf = conf.sort_values("enrollment_id")
   conf.shape
   ```
   *Expected:* `(73, 24)`
   *If it fails:* `No such file or directory` means enrollments_conformed.csv is not beside the notebook. Copy your own file from work\day-3 into work\day-4, as Before you start says. `(78, 24)` means your file still holds the 5 repeated enrollments. Copy days\day-3\reference\enrollments_conformed.csv into work\day-4, let it replace yours, then run the reset.
2. **Reduce to the student dimension: one row per student, a blank filled from another row of the same student, keys from 1.**
   ```python
   dim_student = (conf.groupby("student_id", as_index=False)
                  [["first_name", "last_name", "student_email", "date_of_birth", "nationality",
                    "gender", "campus", "programme", "entry_year"]].first()
                  .rename(columns={"student_email": "email"}))
   dim_student["entry_year"] = dim_student["entry_year"].astype("Int64")
   dim_student.insert(0, "student_key", range(1, len(dim_student) + 1))
   print(len(dim_student))
   ```
   *Expected:* `20`
   *If it fails:* `Columns not found` means a column name is mistyped. Print conf.columns and copy the names exactly.
3. **Reduce to the course dimension, taking the most common value per course, and build the four terms.**
   ```python
   COURSE_COLS = ["course_name", "department", "credits", "level"]
   dim_course = conf.groupby("course_id", as_index=False)[COURSE_COLS].agg(lambda s: s.mode()[0])
   dim_course.insert(0, "course_key", range(1, len(dim_course) + 1))
   dim_date = pd.DataFrame({
       "full_date": ["2023-09-01", "2024-02-01", "2024-09-01", "2025-02-01"],
       "semester": ["Semester 1", "Semester 2", "Semester 1", "Semester 2"],
       "academic_year": ["2023/2024", "2023/2024", "2024/2025", "2024/2025"],
       "month": [9, 2, 9, 2], "year": [2023, 2024, 2024, 2025], "quarter": [3, 1, 3, 1]})
   dim_date.insert(0, "date_key", range(1, 5))
   print(len(dim_course), len(dim_date))
   ```
   *Expected:* `7 4`
   *If it fails:* `10` instead of 7 means you kept every distinct combination of course columns. The 3 rows that disagree with their course each made a row; take the mode per course_id.
4. **Build the fact: look up the three surrogate keys for each conformed row.**
   ```python
   fact = (conf.merge(dim_student[["student_key", "student_id"]], on="student_id")
               .merge(dim_course[["course_key", "course_id"]], on="course_id")
               .merge(dim_date[["date_key", "semester", "academic_year"]], on=["semester", "academic_year"]))
   fact = fact.sort_values("enrollment_id")
   fact.insert(0, "enrollment_key", range(1, len(fact) + 1))
   fact_enrollment = fact[["enrollment_key", "student_key", "course_key", "date_key", "grade", "enrollment_count"]]
   print(len(fact_enrollment))
   ```
   *Expected:* `73`: the grain is kept.
   *If it fails:* `146` means the date lookup matched on semester alone, so every row matched two terms. Match on semester and academic_year together. `78` means your conformed file repeats 5 enrollments. Use the reference file, as step 1 says.
5. **Save the four files for psql, without the index.**
   ```python
   for name, table in [("dim_student", dim_student), ("dim_course", dim_course),
                       ("dim_date", dim_date), ("fact_enrollment", fact_enrollment)]:
       table.to_csv(f"{name}.csv", index=False)
   print(pd.read_csv("dim_student.csv").shape)
   ```
   *Expected:* `(20, 11)`
   *If it fails:* `(20, 12)` means a file was written with its index. Add index=False to to_csv and save again.

*Exercise 2: Load with psql*

These steps run in psql. Step 6 starts it; from step 7 on, type each command at the `thara=#` prompt and press Enter.

6. **Start psql. Double-click setup\open_psql.bat, then type the command in its window and press Enter.**
   `psql -d thara`
   *Expected:* The prompt changes to `thara=#`.
   *If it fails:* `Connection refused` means PostgreSQL is not running. Double-click setup\1_start_postgres.bat, then type the command again.
7. **Move psql into your Day 4 folder, where the notebook saved the four files.**
   `\cd day-4`
   *Expected:* psql prints nothing, and the prompt `thara=#` comes back.
   *If it fails:* `could not change directory to "day-4"` means psql did not start in the work folder. Type \q, open a new open_psql window, and go back to step 6.
8. **Point psql at the warehouse.**
   `SET search_path TO warehouse;`
   *Expected:* psql prints `SET`.
   *If it fails:* `syntax error at or near "warehouse"` means the word TO is missing. Type the line exactly.
9. **Add the registry's four columns to dim_student. date_of_birth and nationality are already there from Day 2.**
   ```sql
   ALTER TABLE dim_student
       ADD COLUMN gender VARCHAR(10),
       ADD COLUMN campus VARCHAR(20),
       ADD COLUMN programme VARCHAR(40),
       ADD COLUMN entry_year INTEGER;
   ```
   *Expected:* psql prints `ALTER TABLE`.
   *If it fails:* `column "gender" of relation "dim_student" already exists` means the load ran before. `relation "dim_student" does not exist` means the Day 2 tables are missing. For either, run the Day 2 rebuild, then go on from step 8.
10. **Clear the Day 2 seed and reset every SERIAL sequence to 1.**
    ```sql
    TRUNCATE fact_enrollment, dim_student, dim_course, dim_date RESTART IDENTITY;
    ```
    *Expected:* psql prints `TRUNCATE TABLE`.
    *If it fails:* `cannot truncate a table referenced in a foreign key constraint` means fact_enrollment is missing from the list. Truncate all four tables in one statement.
11. **Load the student dimension with backslash-copy, which reads the file from your computer.**
    ```sql
    \copy dim_student (student_key, student_id, first_name, last_name, email, date_of_birth, nationality, gender, campus, programme, entry_year) FROM 'dim_student.csv' WITH (FORMAT csv, HEADER true)
    ```
    *Expected:* psql prints `COPY 20`.
    *If it fails:* `No such file or directory` means psql is not in work\day-4. Run step 7, then this step again. `duplicate key value violates unique constraint "dim_student_pkey"` means the table still holds rows. Run the Day 2 rebuild, then go on from step 8.
12. **Load the course dimension.**
    ```sql
    \copy dim_course (course_key, course_id, course_name, department, credits, level) FROM 'dim_course.csv' WITH (FORMAT csv, HEADER true)
    ```
    *Expected:* psql prints `COPY 7`.
    *If it fails:* `duplicate key value violates unique constraint "dim_course_pkey"` means the file was loaded before. Run the Day 2 rebuild, then go on from step 8.
13. **Load the date dimension.**
    ```sql
    \copy dim_date (date_key, full_date, semester, academic_year, month, year, quarter) FROM 'dim_date.csv' WITH (FORMAT csv, HEADER true)
    ```
    *Expected:* psql prints `COPY 4`.
    *If it fails:* `invalid input syntax for type integer: "date_key"` means HEADER true is missing, so the header line was read as data. Copy the line exactly.
14. **Load the fact last: its foreign keys need the dimension rows to exist.**
    ```sql
    \copy fact_enrollment (enrollment_key, student_key, course_key, date_key, grade, enrollment_count) FROM 'fact_enrollment.csv' WITH (FORMAT csv, HEADER true)
    ```
    *Expected:* psql prints `COPY 73`.
    *If it fails:* `violates foreign key constraint` means a dimension is not loaded yet. A failed copy loads nothing, so run steps 11 to 13, then this step. `fact_enrollment_pkey` means the fact was loaded before: run the Day 2 rebuild, then go on from step 8. `fact_enrollment_one_per_grain` means your file repeats enrollments: see step 4.
15. **Move each sequence to its largest key, so the next INSERT gets a new key.**
    ```sql
    SELECT setval('dim_student_student_key_seq', (SELECT MAX(student_key) FROM dim_student)) AS students,
           setval('dim_course_course_key_seq', (SELECT MAX(course_key) FROM dim_course)) AS courses,
           setval('dim_date_date_key_seq', (SELECT MAX(date_key) FROM dim_date)) AS terms,
           setval('fact_enrollment_enrollment_key_seq', (SELECT MAX(enrollment_key) FROM fact_enrollment)) AS facts;
    ```
    *Expected:* One row: `20 | 7 | 4 | 73`.
    *If it fails:* `relation "dim_student_seq" does not exist` means a sequence name is wrong. A SERIAL sequence is named table_column_seq, for example dim_student_student_key_seq.
16. **Count the rows in each table of the loaded warehouse.**
    ```sql
    SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
    UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
    UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
    UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;
    ```
    *Expected:* `dim_student | 20`, `dim_course | 7`, `dim_date | 4` and `fact_enrollment | 73`.
    *If it fails:* `relation "dim_student" does not exist` means psql is not pointed at the warehouse. Run step 8 again.

*Exercise 3: Restore and recount*

Step 17 runs a launcher from the `setup` folder. Steps 18 and 19 run in psql again.

17. **Checkpoint: type \q to quit psql. Then double-click setup\restore_warehouse.bat, so every warehouse in the room is the same before OLAP.**
    *Expected:* The window shows some setval tables, then `Rows: dim_student, dim_course, dim_date, fact_enrollment = 20 7 4 73` and `PASS  The warehouse is restored: 20, 7, 4 and 73 rows.` Press any key to close it.
    *If it fails:* `FAIL  PostgreSQL is not running` means the server stopped. Double-click setup\1_start_postgres.bat, then restore again. If you typed psql -d thara -f dw_complete.sql at the `thara=#` prompt, psql shows `thara-#` and waits. Type \r and press Enter, then \q, and use the launcher.
18. **In the open_psql window, start psql again, as in step 6. Then point it at the warehouse.**
    `SET search_path TO warehouse;`
    *Expected:* psql prints `SET`.
    *If it fails:* `syntax error at or near "warehouse"` means the word TO is missing. Type the line exactly.
19. **Count Day 3's six checks again, in the loaded warehouse. These counts fill the third column of your quality table.**
    ```sql
    SELECT 'rows' AS check_name, COUNT(*) AS in_the_warehouse FROM fact_enrollment
    UNION ALL SELECT 'repeated enrollments', COUNT(*) - COUNT(DISTINCT (student_key, course_key, date_key))
    FROM fact_enrollment
    UNION ALL SELECT 'semester spellings', COUNT(DISTINCT semester) FROM dim_date
    UNION ALL SELECT 'blank grades, term still running', COUNT(*)
    FROM fact_enrollment fe JOIN dim_date dd ON fe.date_key = dd.date_key
    WHERE fe.grade IS NULL AND dd.semester = 'Semester 2' AND dd.academic_year = '2024/2025'
    UNION ALL SELECT 'blank grades, terms ended', COUNT(*)
    FROM fact_enrollment fe JOIN dim_date dd ON fe.date_key = dd.date_key
    WHERE fe.grade IS NULL AND NOT (dd.semester = 'Semester 2' AND dd.academic_year = '2024/2025')
    UNION ALL SELECT 'grades outside A to F', COUNT(*)
    FROM fact_enrollment WHERE grade IS NOT NULL AND grade NOT IN ('A', 'B', 'C', 'D', 'F')
    UNION ALL SELECT 'credits outside 15 or 20', COUNT(*) FROM dim_course WHERE credits NOT IN (15, 20);
    ```
    *Expected:* `rows | 73`, `repeated enrollments | 0`, `semester spellings | 2`, `blank grades, term still running | 14`, `blank grades, terms ended | 4`, `grades outside A to F | 1` and `credits outside 15 or 20 | 0`.
    *If it fails:* `relation "fact_enrollment" does not exist` means psql is not pointed at the warehouse. Run step 18 again.

*Part 2: OLAP concepts*

*Exercise 4: First roll-up query*

20. **Ask the first roll-up question: enrollments per term, each year's subtotal, and the total.**
    ```sql
    SELECT dd.academic_year, dd.semester, SUM(fe.enrollment_count) AS enrollments
    FROM fact_enrollment fe
    JOIN dim_date dd ON fe.date_key = dd.date_key
    GROUP BY ROLLUP (dd.academic_year, dd.semester)
    ORDER BY dd.academic_year, dd.semester;
    ```
    *Expected:* Seven rows, including `2023/2024 | | 21`, `2024/2025 | | 52` and the total `| | 73`.
    *If it fails:* `(4 rows)` means ROLLUP is missing, so you get the terms without subtotals. Write GROUP BY ROLLUP (dd.academic_year, dd.semester).

## Prove it

Run these three queries in psql after step 20. They check the warehouse against the day's load report. Copy their output into your evidence.

```sql
SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;

SELECT COUNT(*) AS facts_without_a_dimension_row
FROM fact_enrollment fe
LEFT JOIN dim_student ds ON ds.student_key = fe.student_key
LEFT JOIN dim_course dc ON dc.course_key = fe.course_key
LEFT JOIN dim_date dd ON dd.date_key = fe.date_key
WHERE ds.student_key IS NULL OR dc.course_key IS NULL OR dd.date_key IS NULL;

SELECT dd.academic_year, dd.semester, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY ROLLUP (dd.academic_year, dd.semester)
ORDER BY dd.academic_year, dd.semester;
```

*Expected:* `dim_student | 20`, `dim_course | 7`, `dim_date | 4` and `fact_enrollment | 73`; then `0`, because every fact row has its three dimension rows; then the total row `| | 73`.

## Break it

Load without moving the sequences, then insert a new course. The first line puts the course sequence back at the start, as backslash-copy leaves it.

```sql
SELECT setval('dim_course_course_key_seq', 1, false);
INSERT INTO dim_course (course_id, course_name, department, credits, level)
VALUES (2008, 'Data Mining', 'Computing', 15, 'Level 4');
```

You see `duplicate key value violates unique constraint "dim_course_pkey"` and `Key (course_key)=(1) already exists`. The error names the key the sequence offered: 1, which a copied row already holds.

The fix is step 15, as written: setval moves each sequence to its largest key. Run it again. The failed INSERT added nothing, so there is nothing else to undo.

## If your result is wrong

First, find where it went wrong. A wrong count in the notebook: run the reset, **Kernel**, then **Restart Kernel and Run All Cells**. A wrong count or an error in steps 9 to 16: run the Day 2 rebuild, then go on from step 8.

If a result is still wrong, the correct output of today is in `reference/`. [dw_complete.sql](reference/dw_complete.sql) is the loaded warehouse, and [d4_load_report.md](reference/d4_load_report.md) holds every count and result of the load. You may use them whenever you need to, and they cost you no marks. One bad result never blocks the rest of the module.

To use the warehouse, do step 17: `setup\restore_warehouse.bat` restores it from `days\day-4\reference\dw_complete.sql`. To use the notebook's answer, copy the [solution notebook](notebooks/d4_load_solution.ipynb) from `days\day-4\notebooks` into `work\day-4`, open it and run the reset. It writes the same four files, and every output in it shows what your notebook should print.

## Today's deliverable

The plan names it: populated warehouse, before and after quality table, first roll-up query.

That is three things, made by you alone. The populated warehouse is the one step 17 restores, with 20, 7, 4 and 73 rows, after your own load in steps 6 to 16. The quality table is Day 3's before-and-after counts with a third column, from step 19. The first roll-up query is step 20, with its seven rows.

## Evidence

Keep these in folder `day-4` of your evidence repository. [Getting started](../../getting-started.md#your-evidence-repository) shows how to make it.

- The psql output of steps 11 to 16, copied from the window into `day-4/load-output.txt`.
- Your quality table, saved as `day-4/quality-table.md`. Start from `day-3/before-after.md`, and add the third column from step 19, in a table like the first one below.
- The result of step 20, in `day-4/rollup.txt`.
- Your cube definition, saved as `day-4/cube-definition.md`, in a table like the second one below. It describes the cube your warehouse answers.
- The output of Prove it.

| Check | Before cleaning | After cleaning | In the warehouse |
|---|---|---|---|
| Rows | | | |
| Repeated enrollments | | | |
| Semester spellings | | | |
| Blank grades: allowed and missing | | | |
| Grades outside A to F | | | |
| Credits outside 15 or 20 | | | |

The first two columns are your Day 3 counts. The third column is step 19's output: blank grades are its two blank-grade rows, written as allowed and missing.

| Item | What to write | Where to find it |
|---|---|---|
| Grain | the grain sentence, word for word | Day 2, and the notes' Before You Start |
| Dimensions and levels | each dimension and its levels, from coarse to fine, such as year, then term | the notes, Idea 3 |
| Measure | the measure in every cell of the cube | the notes, Idea 3 |
| Additivity | whether the measure adds up over every dimension, and one measure that does not | step 20, and the notes, Idea 3 |
| Aggregation | how the cells are added up, and the query that gives every level at once | step 20 |

## Thara connection

The Dean asked for enrollments by term, by year and in total. Today one ROLLUP query answers all three from the warehouse you loaded. The Registrar will check your quality table. Credits outside 15 or 20 fall to 0, because each course keeps one value. The grade Z is still there, flagged, because Day 3 never guessed at it.
