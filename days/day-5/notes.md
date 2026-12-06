# Day 5 notes: OLAP in one pass, and the start of BI

These notes explain how one query returns every level of a total, how to read the empty cells it prints, and who uses the answers. Read them before the lab, and keep them open beside the slides.

## Before You Start

You need the warehouse you loaded on Day 4: 20 students, 7 courses, 4 terms and 73 enrollments, in schema `warehouse` of the database `thara`.

The lab starts by restoring it from Day 4's reference file, so every warehouse in the room is the same. Restoring costs you nothing, even if your own load was right.

You also need the five OLAP operations from Day 4: slice, dice, drill down, roll up and pivot. Today you write each one as a query.

> **Note.** Every count on this page comes from the restored warehouse. The Day 5 lab runs the same queries, so you can check each count yourself.

## What You Will Be Able To Do

- Write GROUPING SETS, ROLLUP and CUBE, and say which levels each one returns (LO4).
- Tell a subtotal row from a value nobody has entered, with GROUPING() (LO4).
- Say what turns a metric into a KPI, and name the owner of each of the institute's KPIs (LO5).
- Explain how self-service BI lets people ask their own questions of one governed warehouse (LO5).

## Key Words for Today

- **[GROUPING SETS](../../glossary.md#grouping-sets)**: a list of the levels you want in one query, such as department, campus and the total.
- **[ROLLUP](../../glossary.md#rollup)**: levels that remove one column at a time, from the finest to the total, such as term, year and all years.
- **[CUBE operator](../../glossary.md#cube-operator)**: every combination of the columns you name, with every subtotal.
- **[GROUPING function](../../glossary.md#grouping-function)**: returns 1 on a row where a column is totalled, and 0 where it is not.
- **[Subtotal](../../glossary.md#subtotal)**: a row that adds up a group of detail rows, such as all Business courses.
- **[Metric](../../glossary.md#metric)**: any number you can measure, such as enrollments per year.
- **[KPI](../../glossary.md#kpi)**: a metric with a target and an owner who acts on it.
- **[Target](../../glossary.md#target)**: the value a KPI should reach, which turns a number into good or bad news.
- **[Business intelligence](../../glossary.md#business-intelligence)**: the tools and steps that turn warehouse data into the numbers people decide with.
- **[BI architecture](../../glossary.md#bi-architecture)**: the chain from the sources, through ETL and the warehouse, to a BI tool and its dashboards.
- **[Self-service BI](../../glossary.md#self-service-bi)**: people asking their own questions of the warehouse, without waiting for someone to write SQL.
- **[Governance](../../glossary.md#governance)**: who owns the definitions, such as what one enrollment is, and who owns the questions.

## Theory Thread

Day 4 showed the cube as a set of query shapes, and wrote the first ROLLUP. Today asks for every level in one query.

Then the day turns to the people who read the answers. A number helps only when someone owns it and acts on it.

Three ideas build the day, in this order. First, one query gives every level, so the levels always agree. Next, a number becomes a KPI when it has a target and an owner. Last, self-service BI lets each person ask their own question of the same warehouse.

## Idea 1 of 3 - One pass, many levels

The Dean wants enrollments by department, by campus, and in total. You write three queries, with three GROUP BY clauses.

The three queries read the same 73 rows three times. If one of them filters differently, the totals no longer agree, and nobody notices. Can one query give every level, so the levels always agree?

> **Key idea.** GROUPING SETS, ROLLUP and CUBE return several levels of a total in one pass over the same rows. Every level is computed from the same rows in the same query, so subtotals and totals cannot drift apart. Write the levels as separate queries, and you must prove they agree, every time.

GROUPING SETS lists the levels you want. Each level is a list of columns in brackets, and `()` is the empty list: the grand total.

```sql
SELECT dc.department, ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
GROUP BY GROUPING SETS ((dc.department), (ds.campus), ())
ORDER BY dc.department, ds.campus;
```

```
 department | campus  | enrollments
------------+---------+-------------
 Business   |         |          18
 Computing  |         |          55
            | Colombo |          24
            | Kandy   |          18
            | Online  |          20
            | Unknown |          11
            |         |          73
(7 rows)
```

The two department totals add up to 73, and so do the four campus totals. They must, because every level comes from the same rows.

Why is this one pass? PostgreSQL reads the 73 fact rows once, and adds each row into every level's total at the same time. PostgreSQL can show how it runs a query, and for this one it shows a single read of the fact table: 73 rows.

Three queries would each read the rows again. Worse, each one is a separate question, so a different filter in one of them goes unnoticed.

ROLLUP gives the levels of a hierarchy, from the finest to the total. `ROLLUP (dc.department, dc.course_name)` gives each course, then each department, then the grand total. It suits columns where one level sits inside another, such as course inside department, or term inside year.

CUBE gives every combination. `CUBE (dc.department, ds.campus)` returns each department at each campus, each department over all campuses, each campus over all departments, and the total: 15 rows.

### Reading an empty cell

A subtotal row has no value in the column it adds up. In the result above, `Business | | 18` has no campus, because it adds up every campus.

A grade nobody has entered also has no value. So when you roll up grades, two different rows look the same:

```sql
SELECT fe.grade, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
GROUP BY ROLLUP (fe.grade)
ORDER BY fe.grade;
```

The last two rows both have an empty grade: one shows 18 and one shows 73. Which one is the total?

How the empty cell looks depends on the tool. psql prints nothing there, so the cell is blank. DBeaver writes `[NULL]` in the cell, so you can see that no value is there. Either way, a subtotal and a grade nobody entered look exactly alike.

| What the cell holds | psql prints | DBeaver shows | GROUPING() returns |
|---|---|---|---|
| a value, such as `A` | `A` | `A` | 0 |
| no value, because the row is a subtotal | an empty cell | `[NULL]` | 1 |
| no value, because nobody entered one | an empty cell | `[NULL]` | 0 |

GROUPING(column) tells them apart. It returns 1 on a row where that column is totalled, and 0 on a row of real data.

Add it to the query, and the 18 shows 0: those are 18 grades not entered yet. 14 of them are in the term still running, and 4 are in terms that have ended. The 73 shows 1: it is the total of every enrollment.

![Two empty cells. A roll-up of grades ends with two rows whose grade is empty: 18 and 73. psql shows both cells blank, and DBeaver marks both as NULL. GROUPING(fe.grade) is 0 on the 18, the grades not entered yet, and 1 on the 73, the total.](img/two-empty-cells.svg "The same empty cell, two meanings. GROUPING() says which.")

On Day 4, an empty `semester` marked a subtotal. That reading was safe, because every enrollment has a term. A grade can be empty for real, so add GROUPING() whenever a column can hold an empty value.

![One pass, many levels. Three separate queries read the 73 fact rows three times. One GROUPING SETS query reads them once and returns the department totals 18 and 55, the campus totals 24, 18, 20 and 11, and the total 73.](img/one-pass.svg "Three queries read the rows three times. One query reads them once.")

> **Analogy.**
>
> **Familiar idea.** One shopping trip with a list sorted by aisle.
>
> **The mapping.** You walk the shop once and fill the basket for three recipes. Each recipe's total comes from the same basket, so nothing is bought twice or forgotten.
>
> **Where it breaks.** A shopping list is made by a person and can still miss an item. GROUPING SETS lists the levels in the query, and the database computes every one.
>
> **Back to the warehouse.** The fact table is the shop, and the query walks it once. Department totals, campus totals and the grand total of 73 all come from the same basket.

The OLAP lab writes slice, dice, drill down, roll up and pivot this way. The dashboard on Day 6 then reads totals that always agree.

> **Thara.** The Dean's department and campus totals arrive in one result, and both add up to the same 73.

> **Common mistake.** "An empty cell in a roll-up is always a total." It is not. A grade nobody entered is empty too. Check with GROUPING().

> **Quick check.** A roll-up of grades shows two rows with an empty grade, 18 and 73. Which one is the total, and how would GROUPING() prove it?
>
> - [ ] The 18, because a subtotal is always smaller
> - [x] The 73, because GROUPING(fe.grade) returns 1 on it and 0 on the 18
> - [ ] Neither, because a total never has an empty cell
>
> **Why:** Both rows are empty in the grade column, in psql and in DBeaver alike. GROUPING() returns 1 only where the column is totalled. The 18 are grades not entered yet, so it returns 0 there.

> **Quick check.** The Dean wants totals by department, totals by campus, and the grand total, in one query. Which clause, and how many rows?
>
> - [x] GROUPING SETS ((dc.department), (ds.campus), ()), which returns 7 rows
> - [ ] ROLLUP (dc.department, ds.campus), which returns 11 rows
> - [ ] CUBE (dc.department, ds.campus), which returns 15 rows
>
> **Why:** GROUPING SETS returns only the levels you list: 2 departments, 4 campuses and the total. ROLLUP and CUBE also return each department at each campus, which the Dean did not ask for.

## Idea 2 of 3 - A KPI has a target and an owner

Someone at a meeting says that enrollments are up.

Up against what, and who must act on it? A number with no comparison and no owner changes nothing.

> **Key idea.** A metric becomes a key performance indicator only when it has a target and an owner who acts on it. A target turns a number into good or bad news, and an owner turns that news into a decision. A dashboard of metrics without targets and owners is decoration.

A metric is any measure. Enrollments per academic year is one: 21 in 2023/2024, then 52 in 2024/2025.

A KPI adds two things. The target says what the number should be. The owner is the role who acts when it is not.

The institute keeps its KPIs on the [scenario page](../../scenario/organisation.md#9-key-performance-indicators), each with its metric, target, owner and who set the target. There are two.

| KPI | The number now | Target | Owner |
|---|---|---|---|
| Grades missing for terms that have ended | 4 | 0 | Registrar |
| Enrollments per academic year | 21, then 52 | no fewer than the year before | Dean of Academic Affairs |

The Dean set both targets. The Registrar's KPI counts grades; it never adds or averages them, because a grade is a letter.

Grades not entered yet for the term running now are allowed, so the KPI leaves them out. That is why the number is 4, not 18.

The Head of Computing has no KPI yet. That role's dashboard shows metrics, such as enrollments by course and term.

Business intelligence is the architecture that turns warehouse data into these numbers, for the people who own them. Each role sees a different dashboard, drawn from the same warehouse.

> **Analogy.**
>
> **Familiar idea.** The speedometer and the fuel gauge of a car.
>
> **The mapping.** Both are numbers, but each has a limit and an owner. The speed limit gives the speedometer meaning, and the driver acts on it. The empty mark gives the fuel gauge meaning, and the driver stops for fuel.
>
> **Where it breaks.** A driver reads both gauges alone. In an institute, the Dean, the Registrar and the Head of Computing each own different indicators.
>
> **Back to the warehouse.** Missing grades is the Registrar's fuel gauge: the target is 0, and the Registrar acts when it is not.

So a dashboard is designed from the role and its decision, not from the tables that happen to exist.

> **Thara.** The Registrar's 4 missing grades in ended terms became a KPI when the Dean set a target of 0.

> **Common mistake.** "Any number on a dashboard is a KPI." It is not a KPI until it has a target and an owner.

> **Quick check.** Enrollments in 2024/2025 were 52. What must you add to make that a KPI?
>
> - [ ] A chart, so the number is easier to read
> - [ ] The same number for every campus
> - [x] A target, such as no fewer than the year before, and an owner who acts on it, the Dean
>
> **Why:** A chart only draws the number, and a split only adds detail. A target says whether 52 is good news, and an owner decides what to do about it.

## Idea 3 of 3 - Self-service BI moves the question

The Head of Computing asks for a new report again and again, and each time waits for someone to write the SQL.

Give everyone direct access to the data, and each person may count enrollments a different way. Keep the data locked, and every question waits in a queue. Is there a middle way?

> **Key idea.** Self-service BI lets people ask their own questions of one governed warehouse. The warehouse fixes the definitions once, so a question asked by anyone uses the same rows and rules. Self-service on raw source files brings back the three offices and their three totals.

BI architecture runs from the sources, through ETL, into the warehouse, then to a BI tool and its dashboards. You have built every link up to the warehouse.

The warehouse holds the agreed definitions. One fact row is one enrollment, and a grade is counted, never added.

A tool such as Metabase lets a user pick a table, a measure and a grouping without writing SQL. Behind each chart, the tool writes the query for them.

Governance splits the work. The warehouse team owns the definitions, and the users own their questions.

> **Analogy.**
>
> **Familiar idea.** A self-service fuel pump.
>
> **The mapping.** You serve yourself, when you want, without waiting for an attendant. The fuel comes from the station's own tank, which the station tests and measures.
>
> **Where it breaks.** Fuel is the same whoever pumps it. Questions differ: a user can still ask the wrong question of good data.
>
> **Back to the warehouse.** Metabase is the pump and the warehouse is the tank. The Head of Computing serves himself, and every answer comes from the same tested rows.

Day 6 connects Metabase to the warehouse, so each role can build its own view on the same definitions.

> **Thara.** The Head of Computing stops waiting for reports, and builds them on the warehouse the class loaded.

> **Common mistake.** "Self-service means everyone writes SQL on the source systems." It does not. People choose their questions in a BI tool, on the governed warehouse.

> **Quick check.** Two lecturers build their own enrollment charts in Metabase. Why do their totals agree, when the three offices' totals did not?
>
> - [ ] Metabase rounds every total the same way
> - [x] Both charts read the same warehouse, where one fact row is one enrollment
> - [ ] Each lecturer copies the data into their own file first
>
> **Why:** The offices each counted their own exports, with their own rules. The charts query one warehouse, whose definitions are fixed once.

## Theory Recap

1. One pass, many levels: GROUPING SETS, ROLLUP and CUBE give every level from the same rows, so the totals agree. GROUPING() tells a subtotal from a value nobody entered.
2. A KPI has a target and an owner: missing grades is the Registrar's, 4 now against a target of 0.
3. Self-service BI moves the question: people ask their own questions of one governed warehouse.

## Common Errors

- Reading every empty cell in a roll-up as a total. A grade nobody entered is empty too.
- Expecting DBeaver and psql to show an empty cell the same way. psql leaves it blank, and DBeaver shows `[NULL]`.
- Calling any number on a dashboard a KPI. It needs a target and an owner.
- Thinking self-service means everyone writes SQL on the source systems.

## Self-Check

1. Why do the department totals and the campus totals of one GROUPING SETS query always add up to the same 73? *Answer:* Every level comes from the same rows, read once, in the same query. No level can use a different filter from the others.
2. What does the Registrar's KPI need, besides the number 4? *Answer:* A target, 0, and an owner who acts on it, the Registrar. Without them, 4 is only a metric.
3. Why can self-service BI give everyone the same totals, when the three offices could not? *Answer:* Everyone asks their question of one warehouse, whose definitions are fixed once. The offices each counted their own files.

## Words From Earlier Days

Today uses five words from Day 4: [OLAP cube](../../glossary.md#olap-cube), [slice](../../glossary.md#slice), [dice](../../glossary.md#dice), [roll up](../../glossary.md#roll-up) and [drill down](../../glossary.md#drill-down). It also uses [measure](../../glossary.md#measure) and [additive measure](../../glossary.md#additive-measure) from Day 2. Look up any word in the [glossary](../../glossary.md).

## What Is Next

Day 6 builds the Dean's dashboard in Metabase, from the sketch you draw in today's lab.

For extra reading, see Han, Kamber and Pei, *Data Mining: Concepts and Techniques*, 3rd edition. Read Chapter 4, section 4.4.1, on computing the cube, and Chapter 5, section 5.1, on data cube computation.
