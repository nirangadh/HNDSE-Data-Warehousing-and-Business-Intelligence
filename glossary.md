# Glossary

Every word the module teaches, filed under the day that first uses it.

## Day 1

### OLTP
Online transaction processing. A system that records events one row at a time, with insert, update, delete and look-up. Each event it records is called a transaction.
*Thara example:* The registration desk adds one enrollment for a student at the counter. That is OLTP work.

### OLAP
Online analytical processing. Work that reads many rows at once and groups them to count, sum and compare.
*Thara example:* Counting the enrollments in each course for one term is OLAP work.

### workload
The kind of work a database does most of the time: many small writes, or large reads over history.
*Thara example:* The registration system's workload is the desk's small writes, all day, during enrollment week.

### data warehouse
A separate system that holds history for analysis. It is subject-oriented, integrated, time-variant and non-volatile.
*Thara example:* The institute's warehouse will answer the Dean's questions without slowing the registration desk.

### subject-oriented
Organised around the subject people ask about, not around the screens of the system that records it.
*Thara example:* The warehouse is organised around enrollment, the subject the Dean asks about.

### integrated
Data from every source is stored with one spelling for each value and one key for each thing it describes.
*Thara example:* A student keeps one key in the warehouse, whether the row came from the registration system or the admissions registry.

### time-variant
Every row carries the time it belongs to, so one period can be compared with another.
*Thara example:* Each enrollment carries its semester and academic year, so Semester 1 of 2024/2025 can be compared with Semester 1 of 2023/2024.

### non-volatile
Rows are loaded and read, not edited, so a report gives the same answer next month.
*Thara example:* An enrollment loaded into the warehouse is never changed in place by the desk.

### data
A recorded fact about one event, with no context around it.
*Thara example:* Student 3003 enrolled in Web Development in Semester 1 of 2024/2025.

### information
Data with context, so it can be read and compared.
*Thara example:* Database Systems had 9 enrollments in Semester 1 of 2024/2025, more than any other course.

### knowledge
A pattern you can act on, found by reading information over time and in context.
*Thara example:* Database Systems grew from 3 enrollments in Semester 1 of 2023/2024 to 9 a year later, so demand is growing.

### decision support system
A system that helps people move from stored data to a decision, by asking their own questions of it.
*Thara example:* The warehouse and its dashboards help the Dean decide whether to open another intake.

## Day 2

### grain
What one row of a fact table records, said in one sentence before any column is chosen.
*Thara example:* One row in fact_enrollment represents one student enrolled in one course during one academic term.

### fact table
The table at the centre of a star schema. Each row records one business event, with keys to its dimensions and its measures.
*Thara example:* `fact_enrollment` holds 19 rows in the seed, one for each enrollment of 6 students.

### business event
Something that happens in the business and is recorded once, such as a sale or an enrollment.
*Thara example:* A student enrolling in a course for one term is the business event behind each row of `fact_enrollment`.

### measure
A number in the fact table that you add up, count or compare across many rows.
*Thara example:* `enrollment_count` is the measure of `fact_enrollment`. It is 1 on every row, so a sum counts enrollments.

### dimension
A table of descriptions that a question groups or filters by, such as who, what or when.
*Thara example:* `dim_course` describes each course with its name, department, credits and level.

### additive measure
A measure that gives a correct total when you add it up across any dimension.
*Thara example:* Adding `enrollment_count` per term gives 3, 4, 7 and 5, and the same rows add up to 19 in all.

### surrogate key
A key the warehouse makes for each dimension row, a plain number with no meaning in the business.
*Thara example:* `student_key` 1 is whichever student was loaded first. In the seed that is student 3010, Lahiru Peiris.

### natural key
The key the source system uses for a thing, kept in the dimension as an ordinary column.
*Thara example:* `student_id` 3010 is the registration system's number for Lahiru Peiris, kept in `dim_student`.

### star schema
A design with one fact table in the middle and each dimension joined to it directly, never to another dimension.
*Thara example:* `fact_enrollment` with `dim_student`, `dim_course` and `dim_date` around it is the institute's star.

### ER diagram
An entity relationship diagram, ERD for short: a drawing of tables, with a line for each foreign key.
*Thara example:* DBeaver's diagram of schema `warehouse` shows four tables and three lines, one from the fact to each dimension.

### denormalisation
Storing a value on every row that needs it, instead of once in a table of its own, to save joins.
*Thara example:* `department` sits on every row of `dim_course`, so a question by department needs 1 join.

### snowflake schema
A star whose dimensions are split into more tables, so some dimensions join to other dimensions.
*Thara example:* Move department into its own table, and the question by department needs 2 joins instead of 1.

## Day 3

### data profiling
Counting what a file holds before you change it: blanks, repeated rows, spellings and values outside the rules.
*Thara example:* Profiling `enrollments_raw.csv` finds 78 rows, 6 blank emails and 8 spellings of the semester.

### data quality dimension
A named kind of wrongness that can be counted. The six are completeness, uniqueness, consistency, timeliness, validity and accuracy.
*Thara example:* Consistency counts the semester's 8 spellings, and validity counts the one grade Z.

### business key
The columns that name one real event in the business. For an enrollment, they come from the grain.
*Thara example:* `student_id`, `course_id`, `semester` and `academic_year` together name one enrollment.

### deduplication
Removing every row that repeats an event another row already records, by comparing the business key.
*Thara example:* Deduplicating on the four grain columns turns 78 rows into 73.

### exact copy
A row that matches another row in every column except its own id.
*Thara example:* The raw file holds 2 exact copies. `df.duplicated()` with no subset finds 0, because each copy has its own `enrollment_id`.

### standardisation
Writing every value of a column one agreed way: one spelling, one case and one date form.
*Thara example:* Sem 1, S1 and 1 all become Semester 1, so the semester has 2 values instead of 8.

### integration
Bringing data from two or more sources together on a shared key, so each row carries what every source knows.
*Thara example:* Joining `student_registry.csv` on `student_id` adds campus and programme to each enrollment.

### fan-out
A join that copies rows, because a key appears more than once on the lookup side.
*Thara example:* Student 3001 is in the registry twice, so a join turns 73 enrollments into 77.

### unknown member
The value Unknown, written where a source has no data instead of leaving the cell empty, so the row stays in every report.
*Thara example:* 11 enrollments have no registry row, so their campus is written Unknown.

### sentinel value
A fake value that a system writes to mean "not known", such as a date nobody could have.
*Thara example:* The registry gives student 3010 the date of birth 1899-01-01. The pipeline clears it.

### derived field
A new column computed from columns the data already has.
*Thara example:* `term_label` joins the semester and the academic year, such as Semester 1 2024/2025.

### conformed dataset
A dataset that follows one set of rules for every value and key, ready to load into the warehouse.
*Thara example:* `enrollments_conformed.csv` has 73 rows and 24 columns, one row per enrollment.
