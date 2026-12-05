# Day 4 notes: ETL part 2: reduce and load, then OLAP

These notes explain how the conformed file becomes a loaded warehouse, and how one warehouse answers many shapes of question. Read them before the lab, and keep them open beside the slides.

## Before You Start

Bring the grain sentence from Day 2, word for word:

**One row in fact_enrollment represents one student enrolled in one course during one academic term.**

Today the warehouse keeps exactly that grain, and nothing coarser.

You also need two things you made earlier. The star from Day 2 is in schema `warehouse` of the database `thara`, with its seed rows. The conformed file from Day 3, `enrollments_conformed.csv`, has 73 rows and 24 columns.

If either one is missing or wrong, the lab tells you which reference file to use instead. Using it costs you nothing.

> **Note.** Every count on this page comes from the day's load report, which is in the `reference` folder. You can check each one in the lab.

## What You Will Be Able To Do

- Reduce a conformed file to a star without lowering its grain, and say what was left out and why (LO3).
- Give every dimension row a key that belongs to the warehouse, and load the star in the right order (LO3).
- Choose between overwriting a changed value and keeping its history (LO3).
- Name each OLAP operation, and write the GROUP BY it needs on the loaded star (LO4).

## Key Words for Today

- **[Data reduction](../../glossary.md#data-reduction)**: leaving out what the warehouse does not need, never the detail its grain promises.
- **[Attribute selection](../../glossary.md#attribute-selection)**: keeping only the columns the star has a place for, such as dropping `term_label`.
- **[Aggregate table](../../glossary.md#aggregate-table)**: a stored summary built on top of the fact, such as enrollments per department.
- **[Sequence](../../glossary.md#sequence)**: the counter behind a SERIAL column, which hands out the next key.
- **[Slowly changing dimension](../../glossary.md#slowly-changing-dimension)**: a dimension whose values change over time, such as a student's campus.
- **[OLAP cube](../../glossary.md#olap-cube)**: the set of query shapes a star can answer, with dimensions as edges and the measure in the cells.
- **[Slice](../../glossary.md#slice)**: fixing one value of one dimension, such as one term.
- **[Dice](../../glossary.md#dice)**: fixing values on several dimensions at once, such as one department in one year at two campuses.
- **[Drill down](../../glossary.md#drill-down)**: adding detail, such as splitting a year into its terms.
- **[Roll up](../../glossary.md#roll-up)**: removing detail, such as adding terms into years.
- **[Pivot](../../glossary.md#pivot)**: turning the values of one column into columns of their own, such as one column per year.
- **[Non-additive measure](../../glossary.md#non-additive-measure)**: a number you must count again at each level, such as distinct students.

## Theory Thread

Day 2 built the star, and Day 3 conformed the file. Today the file is reduced to the star and loaded with keys that belong to the warehouse.

This is the second half of ETL. Day 3 extracted and transformed. Today you load: you choose what the star keeps, give each row its key, and copy the rows in.

Three ideas build the day, in this order. First, reduce without losing the grain. Next, let the warehouse own its keys. Last, see the loaded star as a cube of query shapes.

*Part 1: Reduction and load*

## Idea 1 of 3 - Reduction never lowers the grain

`enrollments_conformed.csv` has 24 columns. The star has a place for all but five of them.

You could save space by storing one row per course per term, instead of one per enrollment. Then the Dean asks which students in Kandy took Database Systems. Where did that detail go?

> **Key idea.** Reduction removes what the warehouse does not need, never the detail its grain promises. A total can always be rebuilt from detail rows, but detail can never be rebuilt from a total. Aggregate the fact table itself, and every question below that level is lost for good.

Data reduction has two safe forms. The first is attribute selection: the star keeps only the columns it has a place for.

Five columns of the conformed file are not loaded. Each one is safe to leave out, because the star can rebuild it or does not need it.

| Not loaded | Why the star does not need it |
|---|---|
| `term_label` | it is `semester` and `academic_year` joined, and `dim_date` holds both |
| `age_at_enrollment` | it can be worked out from `date_of_birth` and the term |
| `is_graded` | it is true exactly when `grade` is not empty |
| `enrollment_id` | it is the source's number; the fact gets its own key |
| `enrollment_date` | the grain is the term, and `dim_date` holds the term |

Next, each dimension keeps one row per natural key. The 73 conformed rows name 20 students and 7 courses, so `dim_student` gets 20 rows and `dim_course` gets 7.

Rows of the same student can differ, because one row may have a blank. The student row takes the filled value. That fills 6 student attributes.

Rows of the same course can disagree too. The course row takes the value most of its rows carry. The 3 rows that disagree are listed in the load report, and never reach the dimension.

| enrollment_id | Course | In the row | In `dim_course` |
|---|---|---|---|
| 5059 | 2006 | credits 150 | credits 15 |
| 5060 | 2004 | credits -15 | credits 15 |
| 5062 | 2001 | named Web Development | named Database Systems |

The fact keeps all 73 rows, at the grain of Day 2. Nothing in the fact is added together.

The second safe form is a summary built on top of the fact. Enrollments per department and year is one: Business has 18, and Computing has 55. Stored as a table, a summary is an aggregate table, and it can always be rebuilt from the fact.

![What the star keeps. The conformed file has 24 columns and 73 rows. dim_student keeps 20 rows, dim_course 7, dim_date 4, and fact_enrollment all 73. Five columns are not loaded: term_label, age_at_enrollment, is_graded, enrollment_id and enrollment_date.](img/star-keeps.svg "Reduce the columns and the repeats, never the grain.")

> **Analogy.**
>
> **Familiar idea.** The executive summary at the front of a long report.
>
> **The mapping.** The summary is short, and most readers read only that. But the report behind it is kept, so any line of the summary can be checked or redone.
>
> **Where it breaks.** A summary is written once by a person. A warehouse summary is a query result, rebuilt in seconds whenever the detail changes.
>
> **Back to the warehouse.** `fact_enrollment` is the full report, one row per enrollment. Department totals are the summary, built on top and never instead.

The warehouse is smaller than the conformed file, and it still answers every question at the grain. That includes questions nobody has asked yet.

> **Thara.** The Head of Computing will ask about one lecturer's students next month. Only the grain can answer that.

> **Common mistake.** "Reduction means aggregating the fact table." It does not. Reduction leaves out what the star does not need. Totals are built on top of the fact, never instead of it.

> **Quick check.** `enrollment_date` is in the conformed file but not in the star. Which dimension already holds the term, and why does that make the date safe to leave out?
>
> - [ ] `dim_student`, because each student enrolls on one date
> - [x] `dim_date`, because the grain is the term, and each fact row points at its term
> - [ ] `dim_course`, because each course runs on fixed dates
>
> **Why:** The grain names one academic term, and `date_key` points each fact row at its term in `dim_date`. The exact day is finer than the grain needs, so no question at the grain depends on it.

## Idea 2 of 3 - The warehouse invents its own keys

Every student arrives with a `student_id` from the registration system, such as 3001.

The registration system may renumber students, and a second source may use the same numbers for other people. If the warehouse keys its rows by the source's id, what happens to history when the source changes?

> **Key idea.** A surrogate key belongs to the warehouse, not to any source system. A key the warehouse controls never changes when a source renumbers, merges or repeats its ids. Key facts by a source's id, and one change upstream breaks every fact that points at it.

The notebook numbers each dimension row 1, 2, 3 and on, in natural-key order. So student 3001 gets `student_key` 1, and course 2001 gets `course_key` 1.

The fact stores `student_key`, `course_key` and `date_key`, never the source's ids. To build it, the notebook looks up the three keys for each conformed row.

Load order follows the keys. A fact row points at three dimension rows, and a foreign key refuses a pointer to a row that is not there. So the dimensions load first, and the fact loads last.

The load uses backslash-copy, written `\copy`, a psql command that reads a file from your own computer. It writes the keys the notebook chose, so it never asks the SERIAL sequence for one.

A sequence is the counter behind a SERIAL column. After the copy it still stands at the start, so the next INSERT would be offered key 1 again. `setval` moves each sequence to its largest key: 20 for students and 7 for courses. The next new course then gets key 8.

Source values also change. The registry gave student 3001 two campuses, Colombo and Kandy, and Day 3 kept the first. A dimension whose values change like this is a slowly changing dimension.

Type 1 overwrites the old value, so history is lost. Type 2 adds a new row with a new surrogate key, so history is kept: old facts keep pointing at the old row.

Here is what Type 1 does to the campus report. Overwrite Colombo with Kandy, and Colombo's enrollments fall from 24 to 20, while Kandy's rise from 18 to 22. Last year's report changes, although nothing happened last year.

> **Analogy.**
>
> **Familiar idea.** A cloakroom ticket at a theatre.
>
> **The mapping.** The cloakroom gives you its own numbered ticket for your coat. It does not use your name, which can be spelled many ways and shared by strangers.
>
> **Where it breaks.** A cloakroom ticket is thrown away at the end of the night. A surrogate key lasts as long as the warehouse, and history depends on it.
>
> **Back to the warehouse.** `student_key` is the cloakroom ticket. The registration system may rename or renumber its students; the warehouse's ticket stays the same, and a new ticket marks a new version.

The warehouse survives changes in its sources. The Registrar can choose, column by column, whether history is overwritten or kept.

> **Thara.** The registry gave student 3001 two campuses. Whether last year's Colombo report changes depends on Type 1 or Type 2.

> **Common mistake.** "A surrogate key is a copy of the student id." It is not. It is the warehouse's own number, and `student_id` stays beside it as the natural key.

> **Quick check.** Student 3001 moves to Kandy, and the warehouse overwrites the campus. What happens to last year's enrollments per campus?
>
> - [x] They change: Colombo falls from 24 to 20, because every old fact now points at a Kandy row
> - [ ] Nothing changes, because the old facts were loaded before the move
> - [ ] The load fails, because the campus is part of the key
>
> **Why:** Type 1 keeps one row per student, so the old facts point at the changed row. Type 2 would add a new row for the move, and the old facts would keep pointing at Colombo.

*Part 2: OLAP concepts*

## Idea 3 of 3 - A cube is a set of query shapes

On Day 2 you counted enrollments per term with one GROUP BY.

Now the Dean wants the same count by term, by year, by department, by both, and in total. Is that five separate queries, five separate tables, or something else?

> **Key idea.** An OLAP cube is the set of query shapes a star can answer, not a separate product. Every slice, dice, drill-down, roll-up and pivot is a GROUP BY over the same fact and dimensions. Learn the shapes on the star, and any OLAP tool's menu becomes names for queries you can already write.

Picture the star as a cube. Its edges are the dimensions, such as term, course and campus. Each cell holds the measure, `enrollment_count`, added up for that term, course and campus.

The five operations each change the view, and each one is a GROUP BY. The numbers come from the loaded warehouse.

| Operation | What it does | In SQL | At the institute |
|---|---|---|---|
| Slice | fixes one value of one dimension | a WHERE on one dimension | Semester 1 of 2024/2025: Business 6, Computing 25 |
| Dice | fixes values on several dimensions | a WHERE on several dimensions | Computing, 2024/2025, Colombo and Kandy: 7, 5, 6 and 2 by campus and term |
| Drill down | adds detail | one more GROUP BY column | 2023/2024 splits into 10 and 11 |
| Roll up | removes detail | one less GROUP BY column, or ROLLUP | the terms add up to 21 and 52, and 73 in total |
| Pivot | turns rows into columns | SUM with FILTER (WHERE ...) | Database Systems: 7 in 2023/2024 and 11 in 2024/2025 |

PostgreSQL can return every level of a roll-up in one query. `GROUP BY ROLLUP` gives each term, each year's subtotal and the total together:

```sql
SELECT dd.academic_year, dd.semester, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY ROLLUP (dd.academic_year, dd.semester)
ORDER BY dd.academic_year, dd.semester;
```

The answer has seven rows: the four terms, 10, 11, 31 and 21, then the subtotals 21 and 52, then the total 73. An empty `semester` marks a subtotal row.

A pivot needs one column for each value. In PostgreSQL you write each column with SUM and a FILTER:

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

A roll-up adds numbers together, so it needs a measure that adds. `enrollment_count` is an additive measure: it adds up over every dimension, and 21 and 52 make 73.

Distinct students do not add. 2023/2024 had 7 students in Semester 1 and 8 in Semester 2, but 14 in the year. Some students enrolled in both terms, so adding the terms counts them twice. A non-additive measure is counted again at each level, never added.

A cube can also be stored in different ways. MOLAP stores the cube precomputed, which is fast to read but must be rebuilt when the data changes. ROLAP computes the cube from tables, as this module does with PostgreSQL. HOLAP mixes the two: summaries are stored, and detail comes from the tables.

![One cube, five views. The cube has terms, courses and campuses as edges and enrollments in its cells. Slice fixes one term. Dice fixes a department, a year and two campuses. Drill down splits 2023/2024 into 10 and 11. Roll up adds 21 and 52 into 73. Pivot turns years into columns.](img/one-cube.svg "Five operations, one star.")

> **Analogy.**
>
> **Familiar idea.** Zooming a map on a phone.
>
> **The mapping.** Zoom out, and streets merge into towns. Zoom in, and towns split back into streets. Slide the map, and you look at another place. The map is the same; only the view changes.
>
> **Where it breaks.** A map zooms smoothly through every level. A cube moves between the levels its dimensions define, such as year, term and course.
>
> **Back to the warehouse.** Roll-up is zooming out, drill-down is zooming in, and slice and dice choose the place. The star is the one map every view is drawn from.

To try each operation on the loaded warehouse, open the [OLAP cube explorer](artefacts/olap-cube.html). Choose an operation, and see the GROUP BY and the cells it returns.

Day 5 writes every operation as a query on this warehouse, and Day 6 draws the results.

> **Thara.** Each of the Dean's five shapes is a GROUP BY on the warehouse you loaded today. One ROLLUP gives three of them at once.

> **Common mistake.** "An OLAP cube is a stored object you must build first." In PostgreSQL it is a set of queries on the star. A MOLAP tool would store it; ROLAP computes it when you ask.

> **Quick check.** Distinct students per term are 7 and 8 in 2023/2024, yet 14 for the year. What does that tell you about adding them up in a roll-up?
>
> - [ ] The load lost a student, so the year should be 15
> - [x] Distinct students are not additive: some students enrolled in both terms, so count them again at the year level
> - [ ] ROLLUP is wrong for this data, and only GROUP BY can count students
>
> **Why:** A student who enrolled in both terms is one student in the year, but one in each term. Adding the terms counts that student twice. Count distinct students again at each level.

> **Quick check.** The Dean asks for Computing enrollments at the Colombo and Kandy campuses in 2024/2025. Which operation is that?
>
> - [ ] Slice, because it fixes one dimension
> - [x] Dice, because it fixes values on three dimensions: department, year and campus
> - [ ] Roll up, because it adds enrollments together
>
> **Why:** A slice fixes one value of one dimension. This question fixes the department, the year and two campuses, so it cuts a smaller cube from the whole: a dice.

## Theory Recap

1. Reduction never lowers the grain: the star leaves out five columns and the repeats, and keeps all 73 fact rows.
2. A surrogate key belongs to the warehouse: dimensions load first, and `setval` moves each sequence past the copied keys.
3. A cube is a set of query shapes: slice, dice, drill down, roll up and pivot are each a GROUP BY on the same star.

## Common Errors

- Thinking reduction means aggregating the fact table. It means leaving out what the star does not need.
- Thinking a surrogate key is a copy of the student id. It is the warehouse's own number.
- Thinking a cube must be a stored object. In PostgreSQL it is a set of queries.
- Running backslash-copy in DBeaver. It is a psql command, and DBeaver's SQL editor cannot run it.

## Self-Check

1. Why does the star leave out `term_label`, yet still answer every question about terms? *Answer:* `term_label` is the semester and the academic year joined, and `dim_date` holds both. Reduction left out a copy, not detail.
2. Why must `setval` run after backslash-copy? *Answer:* Backslash-copy writes the keys itself, so the sequence never moves. Without `setval`, the next INSERT is offered key 1, which a copied row already holds.
3. Which OLAP operation turns enrollments per term into enrollments per year, and why can distinct students not be treated the same way? *Answer:* Roll up. It adds the terms, which works for an additive measure. Distinct students must be counted again for the year, because a student can enroll in both terms.

## Words From Earlier Days

Today uses five words from Day 2: [grain](../../glossary.md#grain), [measure](../../glossary.md#measure), [additive measure](../../glossary.md#additive-measure), [surrogate key](../../glossary.md#surrogate-key) and [natural key](../../glossary.md#natural-key). It also uses [OLAP](../../glossary.md#olap) from Day 1 and [conformed dataset](../../glossary.md#conformed-dataset) from Day 3. Look up any word in the [glossary](../../glossary.md).

## What Is Next

Day 5 restores the warehouse you load today and writes each OLAP operation as a query, with `GROUPING SETS`, `CUBE` and `ROLLUP`.

For extra reading, see Han, Kamber and Pei, *Data Mining: Concepts and Techniques*, 3rd edition, Chapter 4. Read section 4.2.5 on the OLAP operations, and section 4.4.4 on ROLAP, MOLAP and HOLAP.

Your lecturer releases the coursework brief today. Read it before the next day.
