# Day 6 reference: the questions of the Dean's dashboard

This page lists every choice you make in Metabase's query builder, for each question and for both filters. Compare it with your own screen, one line at a time.

The names are written as Metabase shows them. Fact Enrollment is the table `fact_enrollment`. A column of a dimension is under the key that leads to it, so Course Name is under Course Key.

Save every question to the dashboard called Dean's dashboard. The dashboard is in the collection Dean of Academic Affairs.

## Enrollments per term

How do enrollments change from term to term?

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Summarize | Sum of Enrollment Count |
| Group by | Date Key, then Full Date, by month |
| Chart | Line |
| With no filter it shows | Four points in time order: 10, 11, 31 and 21. |

## Enrollments per course

How many enrollments has each course?

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Summarize | Sum of Enrollment Count |
| Group by | Course Key, then Course Name |
| Sort | Sum of Enrollment Count, largest first, then Course Name |
| Chart | Row |
| With no filter it shows | Seven bars: Database Systems 18, Data Warehousing and Business Intelligence 10, Marketing Principles 10, Object Oriented Programming 10, Web Development 10, Financial Accounting 8, Networking Fundamentals 7. |

## Enrollments per campus

How many enrollments has each campus?

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Summarize | Sum of Enrollment Count |
| Group by | Student Key, then Campus |
| Chart | Bar |
| With no filter it shows | Four bars: Colombo 24, Kandy 18, Online 20, Unknown 11. |

## Top five courses

Which five courses have the most enrollments?

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Summarize | Sum of Enrollment Count |
| Group by | Course Key, then Course Name; and Course Key, then Department |
| Sort | Sum of Enrollment Count, largest first, then Course Name |
| Row limit | 5 |
| Chart | Table |
| With no filter it shows | Five rows, from Database Systems, 18, to Web Development, 10. |

## Total enrollments

What are the total enrollments? This is a metric card.

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Summarize | Sum of Enrollment Count |
| Group by | nothing |
| Chart | Number |
| With no filter it shows | One number, 73. |

## Missing grades for ended terms, target 0

How many grades are missing for terms that have ended? This is a KPI card.

| Choice | Value |
|---|---|
| Data | Thara warehouse, then Fact Enrollment |
| Filter | Grade is empty |
| Second filter | Date Key, then Full Date, before `2025-02-01` |
| Summarize | Count of rows |
| Group by | nothing |
| Chart | Number |
| With no filter it shows | One number, 4. The target is 0. |

## The two filters

Add both filters to the whole dashboard, not to one card.

| Filter | Type | Connect every card to |
|---|---|---|
| Academic year | Text or category, Is | Date Key, then Academic Year |
| Department | Text or category, Is | Course Key, then Department |

## The numbers under each filter

Set one filter at a time. The last row sets both.

| Filter | Total enrollments | Missing grades |
|---|---|---|
| none | 73 | 4 |
| academic year 2023/2024 | 21 | 0 |
| academic year 2024/2025 | 52 | 4 |
| department Business | 18 | 0 |
| department Computing | 55 | 4 |
| 2024/2025 and Computing | 41 | 4 |

Missing grades shows 4 in four of these rows, so a card that shows 4 may or may not be connected. Test it with 2023/2024 or Business, where it must show 0.

For the numbers of every other card under each filter, run [d6_dashboard_checks.sql](d6_dashboard_checks.sql) in psql. The lab sheet shows how.

To see the finished page, open [the drawing of the dashboard](d6_dashboard.svg). It is a drawing, not a screenshot.
