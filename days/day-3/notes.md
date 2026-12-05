# Day 3 notes: ETL part 1: cleanse, integrate, transform

These notes explain how to turn two messy files into one file the warehouse can trust. Read them before the lab, and keep them open beside the slides.

## Before You Start

Bring the grain sentence from Day 2, word for word:

**One row in fact_enrollment represents one student enrolled in one course during one academic term.**

Today that sentence becomes code, which decides which rows count as the same enrollment.

You also need the star you built on Day 2, although today does not change it. Day 3 prepares a file, and Day 4 loads it into the star.

Today uses two files from the institute: the registration system's extract, `enrollments_raw.csv`, and the admissions office's list of students, `student_registry.csv`.

> **Note.** Every count on this page comes from the day's data manifest, and you can check each one in the lab. If your count differs, check the file before you check your code.

## What You Will Be Able To Do

- Profile a raw file and count what is wrong with it, before you change anything (LO2).
- Turn the grain sentence into a business key, and remove repeated enrollments with it (LO2, LO3).
- Join a second source without inventing or losing rows, and prove it with counts (LO3).
- Clear fake values, fill gaps with Unknown and derive new columns, keeping one row per enrollment (LO3).

## Key Words for Today

- **[Data profiling](../../glossary.md#data-profiling)**: counting what a file holds before you change it, such as 6 blank emails.
- **[Data quality dimension](../../glossary.md#data-quality-dimension)**: a named kind of wrongness that you can count, such as completeness.
- **[Business key](../../glossary.md#business-key)**: the columns that name one real event, such as student, course and term.
- **[Deduplication](../../glossary.md#deduplication)**: removing rows that repeat an event, such as 78 rows becoming 73.
- **[Exact copy](../../glossary.md#exact-copy)**: a row that matches another in every column except its own id.
- **[Standardisation](../../glossary.md#standardisation)**: writing every value one agreed way, such as Sem 1 becoming Semester 1.
- **[Integration](../../glossary.md#integration)**: bringing two sources together on a shared key, such as `student_id`.
- **[Fan-out](../../glossary.md#fan-out)**: a join that copies rows because a key repeats, such as 73 becoming 77.
- **[Unknown member](../../glossary.md#unknown-member)**: the value Unknown, written where a source has no data, so the row stays visible.
- **[Sentinel value](../../glossary.md#sentinel-value)**: a fake value that means "not known", such as the date 1899-01-01.
- **[Derived field](../../glossary.md#derived-field)**: a new column computed from others, such as `term_label`.
- **[Conformed dataset](../../glossary.md#conformed-dataset)**: a dataset that follows one set of rules, ready to load, such as `enrollments_conformed.csv`.

## Theory Thread

Day 2 declared the grain of `fact_enrollment` in one sentence. Today that sentence becomes code: it decides which rows are duplicates.

This is the first half of ETL: extract, transform and load. You extract the two files, then you clean them, join them and add columns. Loading the result into the warehouse waits for Day 4.

Three ideas build it, in this order. First, measure what is wrong before you fix it. Next, use the grain sentence to find the rows that repeat an enrollment. Last, join the second file without changing the row count.

To see the whole route before you start, open the [ETL pipeline explorer](artefacts/etl-pipeline.html). It follows the 78 rows of the raw file, step by step, to the 73 rows of the finished file.

*Part 1: Cleanse*

## Idea 1 of 3 - Data quality is measured, not felt

You open `enrollments_raw.csv`, the extract of the registration system. It has 78 rows and 15 columns, and it looks fine.

Three people open the same file, and each one says something different. One says it has a few blanks, one says the dates look odd, and one says it is fine. Nobody has a number to back their view. How do you fix a file, or prove you fixed it, on an opinion?

> **Key idea.** Data quality has named dimensions, and each one can be counted. A dimension names a kind of wrongness, which turns an opinion into a number. Measure before you change anything, or you cannot prove the pipeline improved the file.

Counting what a file holds before you change it is called data profiling. Each count belongs to a data quality dimension, a named kind of wrongness. There are six, and each one asks one question.

| Dimension | In `enrollments_raw.csv` |
|---|---|
| Completeness | 6 blank emails, 4 blank nationalities, 3 blank lecturers, 18 blank grades |
| Uniqueness | 5 rows repeat an enrollment |
| Consistency | 8 spellings of the semester; dates in 3 forms |
| Timeliness | grades of the term still running may not be due yet |
| Validity | grade Z, credits 150 and -15, the date 2024-02-30 |
| Accuracy | course 2001 named Web Development in one row |

Completeness asks what is missing: the file has 6 blank emails, 4 blank nationalities, 3 blank lecturers and 18 blank grades.

Uniqueness asks what is recorded twice: 5 rows repeat an enrollment that another row already records.

Consistency asks whether one value is written one way. Semester has 8 spellings, such as Sem 1, S1 and 1, which must become 2.

The dates are inconsistent too: 61 are in ISO form, such as 2024-09-01, 11 are day-month-year, and 6 use a month name.

Timeliness asks whether a value has arrived when it is due. Semester 2 of 2024/2025 is still running, so a grade there may not be due yet.

That is why the 18 blank grades split into two groups. 14 belong to the term still running, so they are not late. 4 belong to terms that have ended, so they are missing.

Validity asks whether each value is allowed: one grade is Z, credits hold 150 and -15, and one date, 2024-02-30, does not exist.

Accuracy asks whether a value is right even when it looks fine. One row gives course 2001 the name Web Development. The name is spelt correctly, but it belongs to course 2002.

You profile with a few simple pandas calls, and none of them changes the file. `(raw == "").sum()` counts the blanks in every column of the file. `value_counts()` lists each spelling in a column, with how often it appears.

> **Analogy.**
>
> **Familiar idea.** A pilot's checklist before take-off.
>
> **The mapping.** The pilot does not glance at the plane and say it looks fine. Each item on the list is named, checked and ticked. The ticked list is the record that the plane was ready.
>
> **Where it breaks.** A checklist is written in advance for one aircraft type. Data goes wrong in ways nobody listed, so profiling also needs open looking, not only a list.
>
> **Back to the warehouse.** The six dimensions are the checklist for a file. Profile, clean, then profile again: the before-and-after table is the ticked list.

Every fix you make today has a number before and a number after. That table is your evidence to the Registrar, and part of the Day 4 deliverable.

> **Thara.** The Registrar wants every disagreement between the sources counted, not hidden.

> **Common mistake.** "A blank is always a defect." It is not. A grade can be blank because the term is still running, and that blank is on time.

> **Quick check.** 18 grades are blank, but 14 of them belong to the term still running. Which dimension is broken by the other 4, and why are the 14 not a defect?
>
> - [ ] Validity, because a blank is not one of the letters A to F
> - [x] Completeness, because those terms have ended and the grade should be there; the 14 are not due yet
> - [ ] Uniqueness, because the blank rows repeat other rows
>
> **Why:** A term that has ended should have its grades, so a blank there means something is missing. In the term still running, a grade may not be due, so timeliness says its blank is on time.

## Idea 2 of 3 - The grain statement is executable

Two rows of the file record the same student in the same course in the same term.

You run `df.duplicated()` on the raw file, and it returns 0. Yet 5 rows repeat an enrollment that another row already records. Why does the obvious check find nothing?

> **Key idea.** The grain sentence decides what counts as a duplicate. The columns the grain names are the business key, and two rows that share a business key record the same event. Deduplicate on any other set of columns and you keep rows that mean the same thing.

`df.duplicated()` with no columns named compares every column of every row. Every row of the extract carries its own `enrollment_id`, even a row that copies another. So no two rows match in every column, and the count is 0.

Leave that one column out, with `df.drop(columns="enrollment_id").duplicated()`, and the check finds 2 exact copies.

The other 3 repeats differ in more than the id. 2 name a different lecturer, and 1 writes the student's name and email in another case.

The grain names a student, a course and a term. That is four columns: `student_id`, `course_id`, `semester` and `academic_year`. Together they are the business key of an enrollment.

`df.duplicated(subset=GRAIN_COLS)` compares only those four columns, so it finds all 5 rows that repeat an enrollment, whatever their other columns say.

`drop_duplicates(subset=GRAIN_COLS, keep="first")` keeps the first row of each enrollment, so 78 rows become 73.

![Three checks on the same file. Every column: 0 repeats, because each row has its own enrollment_id. Every column except enrollment_id: 2 exact copies. The four grain columns: 5 repeated enrollments, so 78 rows become 73.](img/three-checks.svg "Three checks, three answers. The grain gives the right one.")

Standardise the grain columns before you deduplicate, so that a spelling never hides a copy. If one copy wrote Sem 1 and the other Semester 1, the subset check would miss it. In this file, no copy differs in a grain column, so the check finds 5 either way.

> **Analogy.**
>
> **Familiar idea.** Two booking emails for the same cinema seat.
>
> **The mapping.** Each email has its own booking reference, so compared line by line they differ. But the screen, the show and the seat are the same, and one person cannot sit twice in one seat. Screen, show and seat are the business key.
>
> **Where it breaks.** The cinema can telephone you and ask which booking to cancel. A pipeline runs with nobody watching, so the rule must be written before the data arrives.
>
> **Back to the warehouse.** `enrollment_id` is the booking reference. The grain columns are the screen, the show and the seat. The Day 2 sentence is the rule.

The sentence you wrote on Day 2 is the argument you pass to subset. Declare the grain, and you have already written the deduplication rule.

> **Thara.** The merge with the campus offices' copies gave 5 enrollments a second row. Each second row was numbered on from the system's last `enrollment_id`.

> **Common mistake.** "`df.duplicated()` finds every duplicate." It does not. With no subset it compares every column, `enrollment_id` included, so it misses copies that carry their own id.

> **Quick check.** A colleague deduplicates on `student_id` and `course_id` only. Which real enrollments disappear, and why does the grain forbid it?
>
> - [ ] None, because a student takes each course once
> - [x] A student's retake of a course in a later term, because the grain names the term too
> - [ ] The exact copies, because they share both columns
>
> **Why:** The grain names the term, so a retake in another term is a new enrollment. Without `semester` and `academic_year`, 73 real enrollments shrink to 65, and 8 retakes are lost.

*Part 2: Integrate and transform*

## Idea 3 of 3 - A lookup can multiply rows silently

You have 73 clean enrollments, and you want each student's campus and programme from `student_registry.csv`.

You join the registry and count the result, and it has 77 rows. No error and no warning appeared, so where did 4 enrollments come from?

> **Key idea.** A join that changes the row count is a fault until you can explain the change. A key that appears twice on the lookup side matches twice, so every row that matches it is copied. Count before and after every join, or invented rows travel into the warehouse unseen.

Bringing two sources together on a shared key is called integration. Here the shared key is `student_id`, which both files carry.

Student 3001 appears twice in the registry, once with campus Colombo and once with campus Kandy.

That student has 4 enrollments, and each one matches both registry rows, so 73 rows become 77. This is called a fan-out: a join that copies rows.

An inner join loses rows instead: 3 students have no registry row, so 11 enrollments vanish, and 73 rows become 62.

The correct join first deduplicates the registry on `student_id`, keeping the first row. Then a left join keeps every enrollment, and 73 rows stay 73.

![Three ways to join 73 enrollments to the registry. Registry not deduplicated, left join: student 3001 matches twice, so 73 rows become 77. Registry deduplicated, inner join: 3 students with no registry row lose 11 enrollments, so 73 become 62. Registry deduplicated, left join: 73 stay 73.](img/fan-out.svg "Count the rows before and after every join.")

Students with no registry row get the word Unknown for campus, programme and gender. A blank gender in the registry also becomes Unknown, so every enrollment stays visible in reports.

The registry also writes fake values for unknowns: student 3010's date of birth is 1899-01-01, and student 3011's entry year is 0.

These are sentinel values, fake values that mean "not known". No student here was born on 1899-01-01, and none entered in year 0. The pipeline clears both, so no report computes an age or a year from them.

This answers Day 2's question: in the Day 2 seed, student 3010's date of birth was empty. The registry's fake date was cleared, and nothing replaced it.

Last, the pipeline derives new columns from the ones it has. `first_name` and `last_name` come from the name, and `term_label` joins the semester and the year. `age_at_enrollment` and `enrollment_count` are derived too, which completes the 24 columns.

The pipeline aggregates nothing, so every enrollment stays one row, as the grain needs. Day 4 builds totals on top of the rows.

> **Analogy.**
>
> **Familiar idea.** A teacher calling the class register.
>
> **The mapping.** The office printed one student's name twice on the register. The teacher calls both lines, ticks both, and the class now has one more student present than is in the room.
>
> **Where it breaks.** A teacher looks up and sees one face. A join never looks up: it ticks both lines every time, at night, with nobody in the room.
>
> **Back to the warehouse.** The registry is the register, and student 3001 is the name printed twice. Deduplicate the register before you call it, and count the class before and after.

Every enrollment arrives once, with its campus, or with Unknown. The conformed file has 73 rows, the same number as before the join.

> **Thara.** The registry gave student 3001 two campuses, and the Registrar must decide which is right. The pipeline must not invent a row.

> **Common mistake.** "The join ran without an error, so it is correct." A join never reports copied or dropped rows. Only a count before and after shows them.

> **Quick check.** After a join you have 62 rows instead of 73. Which kind of join did you write, and which students are missing?
>
> - [ ] A left join, and the students with a blank email are missing
> - [x] An inner join, and the 3 students with no registry row are missing
> - [ ] A left join on the registry with its repeat, and student 3001 is missing
>
> **Why:** An inner join keeps only rows that match. The 11 enrollments of the 3 students with no registry row have nothing to match, so they vanish without a message.

> **Quick check.** In `enrollments_conformed.csv`, why does student 3010 have no date of birth?
>
> - [x] The registry held the sentinel 1899-01-01, and the pipeline cleared it
> - [ ] Student 3010 has no registry row, so the left join found nothing
> - [ ] The date was in day-month-year form, and pandas could not read it
>
> **Why:** Student 3010 is in the registry, so the join matched. The value it found was a fake date that means "not known". Clearing it keeps a false age out of every report.

## Theory Recap

1. Data quality has six named dimensions, and each one is a count you take before and after cleaning.
2. The grain names the business key: deduplicate on `student_id`, `course_id`, `semester` and `academic_year`, and 78 rows become 73.
3. Count the rows across every join: deduplicate the lookup side, then left join, and 73 rows stay 73.

## Common Errors

- Trusting `df.duplicated()` with no subset, which compares every column and so misses copies that carry their own id.
- Treating every blank as a defect, when a grade can be blank because the term is still running.
- Trusting a join because it ran without an error. A join that copies or drops rows says nothing: count the rows.

## Self-Check

1. Name the six quality dimensions, then say which one the grade Z breaks. *Answer:* Completeness, uniqueness, consistency, timeliness, validity and accuracy. Z breaks validity, because grades must be A to F.
2. Why does `df.duplicated(subset=GRAIN_COLS)` find 5 repeats when `df.duplicated()` finds 0? *Answer:* The grain columns are the business key. Every row has its own `enrollment_id`, so a check on every column finds no match.
3. A join turns 73 rows into 77: name the cause and the fix. *Answer:* A key repeats on the lookup side: student 3001 is in the registry twice. Deduplicate the registry on `student_id`, then left join.

## Words From Earlier Days

Today uses four words from Day 2: [grain](../../glossary.md#grain), [fact table](../../glossary.md#fact-table), [dimension](../../glossary.md#dimension) and [natural key](../../glossary.md#natural-key). It also uses joins, from your earlier database modules. A left join keeps every row on the left. An inner join keeps only the rows that match. Look up any word in the [glossary](../../glossary.md).

## What Is Next

Day 4 loads `enrollments_conformed.csv` into the star, after it checks that the file has 73 rows and 24 columns.

For extra reading, see Kimball and Caserta, *The Data Warehouse ETL Toolkit*, Chapter 4 (Cleaning and Conforming).

Keep your before-and-after counts, because Day 4 adds a column to them with what the loaded warehouse shows.
