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

## Day 4

### data reduction
Making the warehouse smaller by leaving out what it does not need, while keeping every detail its grain promises.
*Thara example:* The star leaves out five columns of the conformed file, yet `fact_enrollment` keeps all 73 enrollments.

### attribute selection
The form of data reduction that keeps only the columns the star has a place for.
*Thara example:* `term_label` is not loaded, because `dim_date` already holds the semester and the academic year.

### aggregate table
A stored summary built on top of the fact table. It can always be rebuilt from the fact, and never replaces it.
*Thara example:* A table of enrollments per department and year would hold Business 18 and Computing 55.

### sequence
The counter behind a SERIAL column, which hands out the next key. Backslash-copy writes its own keys and never moves it.
*Thara example:* After the load, `setval` moves the course sequence to 7, so the next new course gets key 8.

### slowly changing dimension
A dimension whose values change over time. Type 1 overwrites the old value; Type 2 adds a new row with a new key, so history is kept.
*Thara example:* Overwrite student 3001's campus with Kandy, and Colombo's enrollments fall from 24 to 20.

### OLAP cube
The set of query shapes a star can answer, with the dimensions as edges and the measure in the cells. MOLAP stores it precomputed, ROLAP computes it from tables, and HOLAP mixes the two.
*Thara example:* Terms, courses and campuses are the edges, and enrollments fill the cells.

### slice
An OLAP operation that fixes one value of one dimension.
*Thara example:* Fix Semester 1 of 2024/2025, and the departments show Business 6 and Computing 25.

### dice
An OLAP operation that fixes values on several dimensions at once, cutting a smaller cube from the whole.
*Thara example:* Computing courses, 2024/2025, Colombo and Kandy only: 7, 5, 6 and 2 by campus and term.

### drill down
An OLAP operation that adds detail, by grouping on a finer level or one more dimension.
*Thara example:* 2023/2024 splits into its two terms, 10 and 11.

### roll up
An OLAP operation that removes detail, by grouping on a coarser level. It adds an additive measure together.
*Thara example:* The four terms add up to 21 and 52 by year, and 73 in total.

### pivot
An OLAP operation that turns the values of one column into columns of their own.
*Thara example:* One column per academic year shows Database Systems with 7 and 11.

### non-additive measure
A measure that cannot be added across a dimension, so it is counted again at each level.
*Thara example:* 2023/2024 had 7 students in Semester 1 and 8 in Semester 2, but 14 in the year.

## Day 5

### GROUPING SETS
A GROUP BY that lists the levels you want in one query. Each level is a list of columns in brackets, and the empty list () is the grand total.
*Thara example:* GROUPING SETS ((dc.department), (ds.campus), ()) returns Business 18, Computing 55, the four campuses and the total 73.

### ROLLUP
A GROUP BY that returns the levels of a hierarchy: every column you name, then one column fewer at a time, down to the grand total.
*Thara example:* ROLLUP (dc.department, dc.course_name) returns each course, then Business 18 and Computing 55, then 73.

### CUBE operator
A GROUP BY that returns every combination of the columns you name, with every subtotal.
*Thara example:* CUBE (dc.department, ds.campus) returns 15 rows, from Business at Colombo, 8, to the total, 73.

### GROUPING function
GROUPING(column) returns 1 on a row where that column is totalled, and 0 on a row of real data. It tells a subtotal from a value nobody entered.
*Thara example:* In a roll-up of grades, GROUPING is 1 on the total, 73, and 0 on the 18 grades not entered yet.

### subtotal
A row that adds up a group of detail rows. Its cell for the column it adds up is empty: blank in psql, and [NULL] in DBeaver.
*Thara example:* Business 18 is the subtotal of Financial Accounting, 8, and Marketing Principles, 10.

### metric
Any number you can measure from the warehouse. On its own it says nothing about whether the news is good or bad.
*Thara example:* Enrollments per academic year: 21, then 52.

### KPI
A key performance indicator: a metric with a target and an owner who acts on it.
*Thara example:* Grades missing for terms that have ended, 4 now, with a target of 0, owned by the Registrar.

### target
The value a KPI should reach. It turns a number into good or bad news, and it is set by someone in the institute.
*Thara example:* The Dean set the Registrar's target for missing grades at 0.

### business intelligence
The tools and steps that turn warehouse data into the numbers people decide with, each for the role that owns them.
*Thara example:* The Dean, the Registrar and the Head of Computing each get their own dashboard from one warehouse.

### BI architecture
The chain from the source systems, through ETL, into the warehouse, then to a BI tool and its dashboards.
*Thara example:* The registration system and the registry feed ETL, ETL loads the warehouse, and Metabase reads it on Day 6.

### self-service BI
People asking their own questions of one governed warehouse in a BI tool, without waiting for someone to write SQL.
*Thara example:* The Head of Computing builds his own enrollment chart in Metabase.

### governance
Who owns what in BI: the warehouse team owns the definitions, and the users own their questions.
*Thara example:* One fact row is one enrollment, whoever asks the question.

## Day 6

### visual encoding
The way a number becomes something you can see: a position, a length, an angle, an area or a colour.
*Thara example:* A bar chart turns the 18 enrollments of Database Systems into the length of a bar.

### line chart
Points joined by a line, with time in order on the horizontal axis. It shows how a number changes over time.
*Thara example:* Enrollments per term: 10, 11, 31 and 21, from left to right.

### bar chart
One bar for each category, all starting from zero, so the reader compares lengths. Its bars can stand up or lie on their side.
*Thara example:* Enrollments per campus: Colombo 24, Kandy 18, Online 20 and Unknown 11.

### pie chart
A circle cut into slices, one for each part of a whole. Slices of similar size are hard to compare.
*Thara example:* In a pie of enrollments per course, the slices of 10 and 8 look alike.

### query builder
The part of Metabase where you choose a table, a measure and a grouping, and Metabase writes the SQL.
*Thara example:* Choose Fact Enrollment, the sum of Enrollment Count, and Campus. Metabase draws four bars.

### dashboard
One page of visuals, built for one role and the decisions that role makes.
*Thara example:* The Dean's dashboard has five visuals and two filters.

### dashboard filter
A choice at the top of a dashboard. It narrows the question that every connected card asks, and it changes nothing in the warehouse.
*Thara example:* With the academic year filter on 2023/2024, the total changes from 73 to 21.

### metric card
One number on its own, with no target. It tells the reader how many, not whether that is good or bad.
*Thara example:* Total enrollments, 73.

### KPI card
One number shown with its target, so the reader sees at once whether to act.
*Thara example:* Missing grades for ended terms, 4, with the target 0 in the card's title.

### misleading chart
A chart that gives the reader a wrong idea, even when every number in it is correct.
*Thara example:* A campus chart without the Unknown campus adds up to 62 enrollments, not 73.

### truncated axis
An axis that does not start at zero. On a bar chart it makes differences look larger than they are.
*Thara example:* On an axis that starts at 10, Colombo's bar is 14 times as tall as Unknown's.

### filter state
Which filters are on, and what each one is set to. A reader needs it to understand any number on a dashboard.
*Thara example:* A total of 52 means 2024/2025 only, because the academic year filter is on.
