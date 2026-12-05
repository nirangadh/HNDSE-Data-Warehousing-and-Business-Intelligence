# Day 2 notes: Build the spine

These notes explain how to design the shape of the Thara Institute's warehouse, starting from what one row means. Read them before the lab, and keep them open beside the slides.

## Before You Start

Bring the three questions you wrote in Day 1's lab. Today's lab tests the star schema against them.

You need the database `thara` as Day 1 left it. The registration system is in schema `registration`, and schema `warehouse` is empty.

You also need what you already know about foreign keys and normalisation. Day 2 uses both, and then breaks one rule of normalisation on purpose.

> **Note.** Every count on this page comes from the day's data manifest, and you can check each one in the lab. If your count differs, check the data before you check your SQL.

## What You Will Be Able To Do

- Declare the grain of a fact table in one sentence, before you choose any column (LO2).
- Sort the words of a question into measures and context, and put each one in the fact or a dimension (LO2).
- Build a star schema in SQL: one fact table, three dimensions and the keys between them (LO2).
- Compare a star schema with a snowflake schema, and say what denormalisation trades (LO2).

## Key Words for Today

- **[Grain](../../glossary.md#grain)**: what one row of a fact table records, such as one student in one course in one term.
- **[Fact table](../../glossary.md#fact-table)**: the table at the centre, one row per business event, such as `fact_enrollment`.
- **[Business event](../../glossary.md#business-event)**: something that happens and is recorded once, such as one enrollment.
- **[Measure](../../glossary.md#measure)**: a number in the fact that you add up or count, such as `enrollment_count`.
- **[Dimension](../../glossary.md#dimension)**: a table of descriptions that you group or filter by, such as `dim_course`.
- **[Additive measure](../../glossary.md#additive-measure)**: a measure whose total is correct across any dimension, as `enrollment_count` is.
- **[Surrogate key](../../glossary.md#surrogate-key)**: a plain number the warehouse makes for each dimension row, such as `student_key`.
- **[Natural key](../../glossary.md#natural-key)**: the source system's own number, such as `student_id` 3010.
- **[Star schema](../../glossary.md#star-schema)**: one fact table with each dimension joined to it directly.
- **[ER diagram](../../glossary.md#er-diagram)**: a drawing of tables with a line for each foreign key, ERD for short.
- **[Denormalisation](../../glossary.md#denormalisation)**: storing a value on every row that needs it, such as `department` on every course row.
- **[Snowflake schema](../../glossary.md#snowflake-schema)**: a star whose dimensions are split into more tables.

## Theory Thread

Day 1 showed why the Dean needs a separate system for reading. Today you design its shape: the star schema.

Three ideas build it, in this order. First, decide what one row means. Next, decide where each column belongs. Last, decide how much to repeat.

## Idea 1 of 3 - Grain is declared before the columns

Look at one row of the registration system's `enrollments` table. It records one student in one course in one term.

Now suppose one table holds a row for each enrollment, and also a row with each course's total. Add up its counts, and every enrollment is counted twice. So what does one row of a table mean?

> **Key idea.** The grain of a fact table is decided before any column is chosen. Every column of a fact table only makes sense at one level of detail. Choose the columns first, and the table will hold rows that cannot be compared or added.

The grain is the business event that one row of the fact table records. At the institute, that event is an enrollment. Here is our grain, word for word:

**One row in fact_enrollment represents one student enrolled in one course during one academic term.**

The grain names three things: a student, a course and a term. Each one becomes a dimension that the fact points to.

The term dimension is `dim_date`, with one row per term. Its `full_date` is the first day of the term. Its `year` is that day's calendar year. So in the row for Semester 2 of 2023/2024, `year` holds the second of the two years.

The column test asks one question of every column: is it true of one student in one course in one term? A grade passes, because each enrollment has one grade. A course total fails, because it describes many enrollments at once.

A finer grain keeps detail that you can add up later. A coarser grain throws that detail away for good.

![One row of fact_enrollment. The row points to one student, one course and one term, and carries a grade and an enrollment_count of 1. A column with the course total is crossed out, because it describes many rows.](img/one-row.svg "One row, one enrollment.")

> **Analogy.**
>
> **Familiar idea.** A shop receipt.
>
> **The mapping.** Each line of a receipt is one item bought once, with its price. The total at the bottom is added from the lines. Nobody prints a line for the total and adds it in again.
>
> **Where it breaks.** A receipt is printed once, and nobody queries it. A fact table is queried every day, so a row at the wrong grain spoils thousands of answers, not one.
>
> **Back to the warehouse.** `fact_enrollment` holds receipt lines only: one enrollment per row. Queries add up the totals. The table never stores them.

The grain also decides what a count means. In the seed, Business has 2 enrollments that ended in a fail. Both belong to 1 student, who failed Financial Accounting twice. So "fails in Business" is 2 when you count enrollments, and 1 when you count students.

With the grain declared, every row of `fact_enrollment` can be counted and compared. Every total the Dean sees adds up from the same rows.

> **Thara.** The Dean's three offices disagreed partly because one office counted enrollments and another counted students.

> **Common mistake.** "The grain is a column, such as `enrollment_id`." It is not: the grain is the event that one row records.

> **Quick check.** A colleague wants to add the column `campus_total` to `fact_enrollment`. Does it pass the column test for our grain?
>
> - [ ] Yes, because every student studies at a campus
> - [x] No, because a campus total describes many enrollments, not one
> - [ ] Yes, because the Dean asks questions by campus
>
> **Why:** The test asks whether a value is true of one student in one course in one term. A campus total is true of many rows at once. A query adds it up, and the fact never stores it.

## Idea 2 of 3 - Facts measure, dimensions describe

The Head of Computing asks how many enrollments ended in a fail, grade F, in each department.

Which words in that question are things you count? Which are things you group or filter by? And where does each one belong?

> **Key idea.** A fact table holds measures, and dimension tables hold the context that describes them. Measures are added up across many rows, while context is used to group and filter those rows. A measure in a dimension can give wrong totals, and context in the fact turns one change into many.

A measure is a number you aggregate. `enrollment_count` is one, and it adds up correctly across any dimension.

The registration system has no measure column. The warehouse adds `enrollment_count`, 1 on every row, so every total is a sum.

`grade` is stored at the grain, one per enrollment. But a grade is a letter for a band of marks. You count it or filter by it. You never add it or average it.

A dimension holds descriptions, such as `course_name` and `department` in `dim_course`.

`fact_enrollment` holds the keys of `dim_student`, `dim_course` and `dim_date`, plus `grade` and `enrollment_count`.

Each dimension has a surrogate key, made by the warehouse, which the fact table references. The registration system's own number, such as `student_id` 3010, stays in the dimension as the natural key.

This shape is a star schema: the fact in the middle, and each dimension joined to it directly.

DBeaver draws the diagram from the foreign keys. It shows one line from the fact to each dimension, and none between dimensions. A drawing like this is an ER diagram.

So the Head of Computing's question needs one join, from `fact_enrollment` to `dim_course`. Keep the rows with grade F, then add up `enrollment_count` per department. Business has 2, and Computing has 2.

> **Analogy.**
>
> **Familiar idea.** A photograph in a newspaper, with its caption.
>
> **The mapping.** The photograph is the event itself. The caption says who, where and when. You find photographs by searching the captions, and the photograph does not repeat the caption.
>
> **Where it breaks.** A caption is written once, for one photograph. A dimension row describes many fact rows: one course row serves every enrollment in that course.
>
> **Back to the warehouse.** The fact row is the photograph of one enrollment. `dim_student`, `dim_course` and `dim_date` are its captions, reached through the keys.

Every question becomes a join from the fact to the dimensions it groups by, followed by a sum of the measure.

> **Thara.** The Head of Computing's failures by department are one join from `fact_enrollment` to `dim_course`, counting the rows with grade F.

> **Common mistake.** "The fact table holds the names." It does not: it holds keys and measures, and the names live in the dimensions.

> **Common mistake.** "A letter grade is a measure." It is not: count the rows with each grade, and never add or average the letters.

> **Quick check.** In the question "enrollments per course per term", which part is the measure, and which parts come from dimensions?
>
> - [x] The count of enrollments is the measure; course comes from `dim_course` and term from `dim_date`
> - [ ] The course is the measure, because each course is counted
> - [ ] The term is the measure, because it holds the numbers of the academic year
>
> **Why:** The measure is the number you add up: `enrollment_count`, one per enrollment. Course and term are context, so the query groups by them, through the keys to two dimensions.

> **Quick check.** The Head of Computing asks for the average grade in each department. What can the warehouse give?
>
> - [ ] The average of the letters, with AVG on `grade`
> - [x] A count of the enrollments with each grade, per department
> - [ ] Nothing, because `grade` is not stored in the fact
>
> **Why:** A grade is a letter for a band of marks. PostgreSQL refuses AVG on letters, and an average of bands has no meaning. Counting the rows with each grade gives a true answer.

## Idea 3 of 3 - Denormalisation is a deliberate choice

Day 1 showed the same enrollments in two designs. One is four tables joined by keys. The other is one flat table that repeats each student's and course's details on all 73 rows.

The four tables repeat nothing, but the Dean's questions need joins. The flat table needs no join, but it repeats everything. Is there a design between the two?

> **Key idea.** A warehouse repeats some values on purpose, to make its questions simpler. Data in a warehouse is loaded in batches and read many times, so repetition costs little, and joins cost every time. Split a dimension into more tables, as a snowflake does, and every question that uses it needs another join.

Denormalisation stores a value on every row that needs it. In the star, `department` sits on every row of `dim_course`.

The star sits between Day 1's two designs. Details repeat inside each dimension, never across the whole fact table.

A star schema joins each dimension directly to the fact, and never one dimension to another.

A snowflake schema splits a dimension. For example, `dim_course` keeps only a key for its department, and a separate table holds each department once.

Enrollments per department need 1 join in the star, and 2 joins in the snowflake. Both designs give the same answer: `Business | 3` and `Computing | 16`.

The trade is extra storage and harder updates, against fewer joins and a model a manager can read.

The registration system keeps `department` on each course row too. What it lacks is a fact table with one grain and a measure, built for reading.

![Two designs for the department question. In the star, fact_enrollment joins dim_course, which holds department: 1 join. In the snowflake, fact_enrollment joins dim_course, which joins a department table: 2 joins. Both give Business 3 and Computing 16.](img/star-snowflake.svg "Star and snowflake: 1 join against 2.")

To see both designs side by side, open the [Star schema explorer](artefacts/star-schema-explorer.html). Switch between the two designs, and watch the join count for the department question change.

> **Analogy.**
>
> **Familiar idea.** A recipe card, and an index of ingredients at the back of a cookbook.
>
> **The mapping.** A recipe card lists every ingredient on the card, even salt, which appears on almost every card. The index stores each ingredient once and points to pages, so you must look things up to cook.
>
> **Where it breaks.** If salt is renamed, the index changes in one place, but every card must be rewritten. Updates are where repetition costs, and a warehouse is updated rarely.
>
> **Back to the warehouse.** `dim_course` is the recipe card. `department` sits on every course row, so the Dean's question by department needs 1 join.

The star stays readable for a manager and quick to query. That is why every warehouse in this module is a star.

> **Thara.** The Dean reads the star diagram without help, which is the point of keeping it simple.

> **Common mistake.** "Denormalised means careless." It does not: in a warehouse, the repetition is chosen and controlled.

> **Quick check.** A colleague moves `department` into its own table. How many joins does the department question need now, and what did the change gain?
>
> - [ ] 1 join, and the query runs faster
> - [x] 2 joins, and each department name is stored once
> - [ ] 3 joins, and the fact table becomes smaller
>
> **Why:** The question now joins the fact to `dim_course`, then `dim_course` to the department table. The gain is that a renamed department changes in one place. A warehouse is rarely updated, so the star keeps the 1 join.

## Theory Recap

1. Grain first: one row of `fact_enrollment` is one student in one course in one term.
2. Measures live in the fact, and context lives in the dimensions, reached through surrogate keys.
3. A star repeats values inside each dimension on purpose, so a question by department needs 1 join, not 2.

## Common Errors

- Treating the grain as a column, when it is the event that one row records.
- Calling a denormalised design careless, when the repetition is chosen and controlled.
- Putting names in the fact table, when the fact holds keys and measures only.
- Adding up or averaging letter grades, when you can only count them or filter by them.

## Self-Check

1. Say the grain of `fact_enrollment` word for word. Why is it declared before any column? *Answer:* One row in fact_enrollment represents one student enrolled in one course during one academic term. Every column must be true at that level, or rows cannot be added or compared.
2. Is `grade` a measure? Where does `department` belong? *Answer:* No. A grade sits on the fact at the grain, but you count it or filter by it, never add it. `department` is context, so it belongs in `dim_course`.
3. How many joins does the department question need in a star, and in a snowflake? *Answer:* 1 in the star, because `department` sits on `dim_course`. 2 in the snowflake, because the department has its own table.

## Words From Earlier Days

Today uses five words from Day 1: [data warehouse](../../glossary.md#data-warehouse), [OLTP](../../glossary.md#oltp), [OLAP](../../glossary.md#olap), [integrated](../../glossary.md#integrated) and [time-variant](../../glossary.md#time-variant). It also uses foreign keys and normalisation, from your earlier database modules. Look up any word in the [glossary](../../glossary.md).

## What Is Next

Day 3 starts the process that fills the star: extract, cleanse, integrate and transform. You check real files against the grain sentence you learnt today.

For extra reading, see Kimball and Caserta, *The Data Warehouse ETL Toolkit*, Chapter 5 (Delivering Dimension Tables) and Chapter 6 (Delivering Fact Tables).

Before Day 3, learn the grain sentence word for word.
