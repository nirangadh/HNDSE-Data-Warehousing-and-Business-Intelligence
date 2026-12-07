# Lab 6: Build the dashboard

You build the Dean's dashboard in Metabase, from the sketch you drew on Day 5. You make five visuals and two filters, and check each number with a query in psql.

| | |
|---|---|
| Learning outcomes | LO5 |
| You build | component 7, Dashboard |
| Input | your Day 5 sketch, and `dw_complete.sql`, restored from `days\day-4\reference` by the launcher |
| Today's deliverable | published interactive dashboard with five visuals and filters |

## Before you start

Do these in order. Metabase must find the restored warehouse when you connect it.

1. **Check your setup.** Double-click `setup\0_check_setup.bat`. *Expected:* every line says PASS, including Java, Metabase, `days\day-4\reference\dw_complete.sql` and `days\day-6\reference\d6_dashboard_checks.sql`. If a line says FAIL, do what it says, then run the check again.
2. **Start PostgreSQL.** Double-click `setup\1_start_postgres.bat`. *Expected:* a line that says `PASS  PostgreSQL is running`, or `PASS  PostgreSQL is already running`. Keep its window open.
3. **Restore the warehouse.** Double-click `setup\restore_warehouse.bat`. *Expected:* `PASS  The warehouse is restored: 20, 7, 4 and 73 rows.` If it says `FAIL  PostgreSQL is not running`, do item 2 again, then restore again.
4. **Start Metabase.** Double-click `setup\4_start_metabase.bat`, and keep its window open. The first start takes longer than the others. Wait until the window shows `Metabase Initialization COMPLETE`. Then open `http://localhost:3300` in your browser.

   *Expected:* Metabase's first page. If the page does not open, wait for the line in the window, then try again.
5. **Make your account, the first time only.** It stays on your computer.
   - Click **Let's get started**, and fill in the form. For the email, use your name at the institute, such as `you@thara.example`. Never use your own email address.
   - Choose a password of 15 characters or more, with at least one digit. Three or four words and a number are easy to remember. Keep it somewhere safe, because Day 7 uses it too.
   - If Metabase asks what you will use it for, choose **Self-service analytics for my own company**.
   - If it asks for your data now, choose to add it later. Step 1 does that.
   - If it asks to collect usage data, turn that off.
   - At the end, choose **Take me to Metabase**.

   *Expected:* Metabase's home page. If it refuses the password, choose a longer one. If you already have an account, sign in with it.
6. **Put your Day 5 sketch beside you.** It is your plan. *Expected:* one page with five visuals and two filters. If you have no sketch, draw it first, as [Day 5, Exercise 6](../day-5/lab.md#steps) shows.

Your sketch calls the fifth visual number cards, because it is two cards. Total enrollments has no target, so it is a metric card. Missing grades has the target 0, so it is a KPI card. That is why five visuals make six cards.

## Objective

At the end of this lab, the Dean's dashboard is published in Metabase. It has five visuals for one role, and two filters that change every card. You have proved each number with a query on the same warehouse.

> **Quick check.** You set the academic year filter to 2024/2025. The total card changes from 73 to 52, and the missing-grades card still shows 4. Is the missing-grades card connected to the filter?
>
> - [ ] No, because a connected card always changes
> - [x] You cannot tell yet: all four missing grades are in 2024/2025, so test it with 2023/2024, where it must show 0
> - [ ] Yes, because every card on a dashboard is connected by itself
>
> **Why:** A card that does not change may be connected, or not. Choose a value that must change it. Under 2023/2024 the count is 0, so a card that still shows 4 is not connected.

## Steps

Every step says what to do, what you should see, and what to do if you do not see it. If you do not see the expected result, stop and fix that step before you go on.

Today uses two tools. You build each visual in Metabase, in your browser. Then you check its numbers in psql, in the window that `setup\open_psql.bat` opens. To run a query of more than one line, copy it from this sheet and paste it at the `thara=#` prompt with Ctrl+V.

Four things about Metabase help you read the steps.

- **A question in Metabase is a saved query and its chart.** It is not the Dean's question, which is in your sketch. This sheet says "a new question" for Metabase's kind.
- **Metabase makes names easier to read.** `fact_enrollment` becomes Fact Enrollment, and `course_name` becomes Course Name.
- **Metabase joins for you.** It follows each key of the fact table to its dimension. So Full Date is under Date Key, Course Name is under Course Key, and Campus is under Student Key.
- **There are two kinds of filter.** A filter inside a question is part of that question, and it is always on. A dashboard filter is a choice at the top of the page, and you change it while you read.

*Exercise 1: Connect Metabase*

1. **Add the warehouse to Metabase.**
   - Click the **grid** icon at the top right. Choose **Admin**, then **Databases**, and then the button that adds a database.
   - Choose PostgreSQL, and fill in the form. **Display name** is Thara warehouse, and **Host** is localhost.
   - **Port** is `15432`, or the number you set. **Database name** is thara, and **Username** is postgres. Leave **Password** empty.
   - Under **Schemas**, choose **Only these...** and type warehouse. Then save, at the bottom of the form.
   - Open `http://localhost:3300` again, to leave the admin pages. Choose **+ New**, then **Question**, and open Thara warehouse.

   *Expected:* Four tables: Dim Course, Dim Date, Dim Student and Fact Enrollment. They are `dim_course`, `dim_date`, `dim_student` and `fact_enrollment`, with the names made easier to read.
   *If it fails:* If the connection is refused, the port is wrong, or PostgreSQL is not running. Start PostgreSQL, check the port, and save again. `Courses, Enrollments, Instructors, Students` means the schema is registration, the source system. Open the database in Admin again, and change the schema to warehouse. Tables such as Orders and Products belong to Metabase's own Sample Database. Open Thara warehouse instead.
2. **Open a psql window for the checks. Double-click setup\open_psql.bat, type psql -d thara and press Enter. Then point psql at the warehouse.**
   `SET search_path TO warehouse;`
   *Expected:* psql prints `SET`.
   *If it fails:* `Connection refused` means PostgreSQL is not running. Double-click setup\1_start_postgres.bat, then type psql -d thara again.
3. **Make the collection and the empty dashboard.**
   - In the left sidebar, click the **+** button at the top of **Collections**. Name the collection Dean of Academic Affairs, and create it.
   - Choose **+ New**, then **Dashboard**. Name it Dean's dashboard, and choose the collection Dean of Academic Affairs. Click **Create**.

   *Expected:* An empty dashboard called Dean's dashboard, in the collection Dean of Academic Affairs.
   *If it fails:* If the dashboard is in your personal collection, it is not published. Open that collection, click the three-dot menu (**...**) beside the dashboard, and choose **Move**. Then choose Dean of Academic Affairs.

*Exercise 2: First chart, the trend*

Enrollments per term is a change over time, so it is a line, with time in order.

4. **Build visual 1, the trend.**
   - Choose **+ New**, then **Question**. Pick Thara warehouse, then Fact Enrollment.
   - In **Summarize**, choose **Sum of ...**, then Enrollment Count.
   - To group it, open Date Key and choose Full Date. Check that it is grouped by month.
   - Click **Visualize**. If you do not see a line, click **Visualization** at the bottom left, and choose Line.
   - Click **Save**. Name it Enrollments per term, and save it to Dean's dashboard. Then save the dashboard.

   *Expected:* A line with four points, in time order: 10, 11, 31 and 21.
   *If it fails:* Three points, `10, 42, 21`, mean the line is grouped by year. That is the calendar year, not the academic year. Change the grouping to month.
5. **Check visual 1 with SQL. Run this in psql, and compare each row with a point on your line.**
   ```sql
   SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_date dd ON fe.date_key = dd.date_key
   GROUP BY dd.full_date, dd.semester, dd.academic_year
   ORDER BY dd.full_date;
   ```
   *Expected:* Four rows in time order, from `2023-09-01 | Semester 1 | 2023/2024 | 10` to `2025-02-01 | Semester 2 | 2024/2025 | 21`.
   *If it fails:* Counts in the order `10, 31, 11, 21` are sorted by semester, not by time. Write ORDER BY dd.full_date. A first row `2023-09-01 | Semester 1 | 2023/2024 | 3` means the warehouse still holds the Day 2 seed. Run the restore from Before you start. Then open the database in Admin and click **Sync database schema**.

*Exercise 3: Four more visuals*

Each visual is a new question on the same table, Fact Enrollment. Only the grouping and the chart change. If a word is not where a step says, [d6_question_recipes.md](reference/d6_question_recipes.md) lists every choice of every visual in one place.

6. **Build visual 2, enrollments per course.**
   - Start a new question on Fact Enrollment, and summarize by **Sum of ...** Enrollment Count, as in step 4.
   - To group it, open Course Key and choose Course Name.
   - Add a sort step. Sort by Sum of Enrollment Count, largest first, then by Course Name.
   - Click **Visualize**, and choose Row. It is a bar chart on its side, so the long course names fit.
   - Save it to Dean's dashboard as Enrollments per course.

   *Expected:* Seven bars, from Database Systems, 18, at the top, down to Networking Fundamentals, 7. Four courses tie at 10.
   *If it fails:* If the first bar is `Data Warehousing and Business Intelligence | 10`, the bars are in alphabetical order. Add the sort step, with the sum first.
7. **Check visual 2 with SQL, and compare each row with a bar.**
   ```sql
   SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_course dc ON fe.course_key = dc.course_key
   GROUP BY dc.course_name
   ORDER BY enrollments DESC, dc.course_name;
   ```
   *Expected:* Seven rows, from `Database Systems | 18` to `Networking Fundamentals | 7`.
   *If it fails:* `must appear in the GROUP BY clause` means you grouped by course_id but selected course_name. Group by the column you show.
8. **Build visual 3, enrollments per campus.**
   - Start a new question on Fact Enrollment, and summarize by **Sum of ...** Enrollment Count.
   - To group it, open Student Key and choose Campus.
   - Click **Visualize**, and choose Bar. Check that the axis of the bars starts at zero.
   - Save it to Dean's dashboard as Enrollments per campus.

   *Expected:* Four bars: Colombo 24, Kandy 18, Online 20 and Unknown 11. Unknown holds the enrollments of students with no registry record.
   *If it fails:* Three bars that add up to `62` mean the Unknown campus is filtered out. Remove that filter, and keep Unknown visible.
9. **Check visual 3 with SQL, and compare each row with a bar.**
   ```sql
   SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
   FROM fact_enrollment fe
   JOIN dim_student ds ON fe.student_key = ds.student_key
   GROUP BY ds.campus
   ORDER BY ds.campus;
   ```
   *Expected:* Four rows, from `Colombo | 24` to `Unknown | 11`.
   *If it fails:* `column ds.campus does not exist` means the warehouse still holds the Day 2 seed, which has no campus. Run the restore from Before you start. `(3 rows)` means a WHERE line removes the Unknown campus. Delete that line.
10. **Build visual 4, the top five courses.**
    - Start a new question on Fact Enrollment, and summarize by **Sum of ...** Enrollment Count.
    - Group by Course Name, and add a second grouping, Department. Both are under Course Key.
    - Sort by Sum of Enrollment Count, largest first, then by Course Name. Add a row limit of 5.
    - Click **Visualize**, and choose Table. Save it to Dean's dashboard as Top five courses.

    *Expected:* Five rows: Database Systems, 18, then the four courses that tie at 10, in alphabetical order.
    *If it fails:* If `Networking Fundamentals | Computing | 7` is at the top, the smallest comes first. Change the sort to largest first.
11. **Check visual 4 with SQL, and compare each row with your table.**
    ```sql
    SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
    FROM fact_enrollment fe
    JOIN dim_course dc ON fe.course_key = dc.course_key
    GROUP BY dc.course_name, dc.department
    ORDER BY enrollments DESC, dc.course_name
    LIMIT 5;
    ```
    *Expected:* `(5 rows)`, from `Database Systems | Computing | 18` to `Web Development | Computing | 10`.
    *If it fails:* `(7 rows)` means the LIMIT line is missing, so you see every course. Add LIMIT 5.
12. **Build visual 5, first card: total enrollments, a metric card.**
    - Start a new question on Fact Enrollment, and summarize by **Sum of ...** Enrollment Count. Add no grouping.
    - Click **Visualize**, and choose Number. Save it to Dean's dashboard as Total enrollments.

    *Expected:* One number, 73.
    *If it fails:* `20` means you counted the rows of Dim Student, which are students, not enrollments. Start from Fact Enrollment, and sum Enrollment Count.
13. **Build visual 5, second card: missing grades, a KPI card.**
    - Start a new question on Fact Enrollment. Add a filter on Grade, and choose **Is empty**.
    - Add a second filter. Open Date Key, choose Full Date, and keep the dates before `2025-02-01`.
    - Summarize by **Count of rows**. Add no grouping.
    - Click **Visualize**, and choose Number. Save it to Dean's dashboard as Missing grades for ended terms, target 0.

    *Expected:* One number, 4. The term still running starts on `2025-02-01`, so the second filter keeps only terms that have ended.
    *If it fails:* `18` means the second filter is missing, so the card also counts the 14 allowed blanks of the running term. Add the filter on Full Date.
14. **Check both number cards with one query.**
    ```sql
    SELECT SUM(fe.enrollment_count) AS total_enrollments,
           COUNT(*) FILTER (WHERE fe.grade IS NULL AND dd.full_date < '2025-02-01') AS missing_grades
    FROM fact_enrollment fe
    JOIN dim_date dd ON fe.date_key = dd.date_key;
    ```
    *Expected:* `73 | 4`: the metric card, then the KPI card.
    *If it fails:* `73 | 18` means the condition on dd.full_date is missing. Copy the whole second line.

Why does the total card sum, when the missing-grades card counts rows? Under 2023/2024 there are no missing grades. A count of no rows is 0. A sum of no rows is empty, so a sum would leave the card without its 0.

*Exercise 4: Filters and the dashboard*

A dashboard filter works only on the cards you connect it to. On each card, you say which column the filter narrows.

![How each filter reaches all six cards. The academic year filter is connected to Academic Year, under Date Key, on every card. The department filter is connected to Department, under Course Key, on every card. With 2023/2024 the total card shows 21 and the missing-grades card 0. With 2024/2025 they show 52 and 4. With Business they show 18 and 0. With Computing they show 55 and 4.](img/filters-reach.svg "One filter, one column, six cards.")

15. **Arrange the dashboard.**
    - Open Dean's dashboard, and click the **pencil** icon at the top right.
    - Drag the two number cards to the top. Put the line below them, then the two bar charts, then the table.
    - Drag the bottom right corner of a card to change its size. Make every course name readable.
    - Click **Save**.

    *Expected:* One dashboard with six cards: two number cards, a line, two bar charts and a table. Each title says what its card shows.
    *If it fails:* If a card is missing, its question was saved somewhere else. Open that question, click the three-dot menu (**...**) at the top right, and choose **Add to dashboard**.
16. **Add the academic year filter, and connect it to all six cards.**
    - Click the **pencil** icon, then the **filter** icon for the whole dashboard. Choose **Text or category**, with **Is**.
    - Change its **Label** to Academic year.
    - On each card, open the menu and choose Academic Year, under Date Key. Metabase may offer to connect the other cards for you. Check all six.
    - Click **Save**. Then set the filter to 2023/2024.

    *Expected:* The total card shows 21, and the missing-grades card shows 0. The line has two points, 10 and 11.
    *If it fails:* A card that still shows `73` or `4` under 2023/2024 is not connected. Edit the filter, and choose its column on that card. Test with 2023/2024, because under 2024/2025 the missing-grades card shows 4 even when it is connected.
17. **Add the department filter, and connect it to all six cards.**
    - Clear the academic year filter first. Then click the **pencil** icon, and add a second **Text or category** filter.
    - Change its **Label** to Department. On each card, choose Department, under Course Key.
    - Click **Save**. Then set the filter to Business.

    *Expected:* The total card shows 18, and the missing-grades card shows 0. The course chart has two bars, 10 and 8.
    *If it fails:* A total of `7` means both filters are on, Business and 2023/2024. Clear the academic year. A card that still shows `73` or `4` is not connected, so choose its column.
18. **Check the academic year filter with SQL. Clear the department filter, set each year in turn, and compare the two number cards.**
    ```sql
    SELECT dd.academic_year,
           SUM(fe.enrollment_count) AS total_enrollments,
           COUNT(*) FILTER (WHERE fe.grade IS NULL AND dd.full_date < '2025-02-01') AS missing_grades
    FROM fact_enrollment fe
    JOIN dim_date dd ON fe.date_key = dd.date_key
    GROUP BY dd.academic_year
    ORDER BY dd.academic_year;
    ```
    *Expected:* `2023/2024 | 21 | 0` and `2024/2025 | 52 | 4`. The Dean's KPI asks for no fewer enrollments than the year before. 52 is more than 21, so the target is met.
    *If it fails:* If you check one year with COUNT(*) and see `0 (1 row)`, the value matches no row. The academic year is written 2024/2025, with a slash. SUM prints an empty cell there, so check a card that sums with SUM.
19. **Check the department filter with SQL. Clear the academic year filter, set each department in turn, and compare.**
    ```sql
    SELECT dc.department,
           SUM(fe.enrollment_count) AS total_enrollments,
           COUNT(*) FILTER (WHERE fe.grade IS NULL AND dd.full_date < '2025-02-01') AS missing_grades
    FROM fact_enrollment fe
    JOIN dim_course dc ON fe.course_key = dc.course_key
    JOIN dim_date dd ON fe.date_key = dd.date_key
    GROUP BY dc.department
    ORDER BY dc.department;
    ```
    *Expected:* `Business | 18 | 0` and `Computing | 55 | 4`.
    *If it fails:* `missing FROM-clause entry for table "dd"` means the JOIN to dim_date is missing. Every alias you use must be joined.
20. **Publish the dashboard, and take five screenshots.**
    - Clear both filters. Open the collection Dean of Academic Affairs, and check that Dean's dashboard is in it.
    - Take one screenshot with no filter. Press Windows+Shift+S, then drag across the dashboard.
    - Take one with each academic year, and one with each department. Clear the first filter before you set the second.

    *Expected:* Five pictures. The total card shows 73, then 21 and 52, then 18 and 55, and each picture shows its filter.
    *If it fails:* If the picture with no filter shows `52`, the academic year filter is still on. Clear it, and take the picture again.

When you are done, walk your dashboard aloud, as if the Dean were listening. Say what each visual answers, and what each filter narrows. You are finished when you can name the role, its decision, and what every visual is for, without reading. If you are stuck, start from the Dean's question in your sketch, and point to the visual that answers it.

## Prove it

Run these two queries in psql after step 20. Clear both filters in Metabase first, and compare. Copy their output into your evidence.

```sql
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
GROUP BY ROLLUP (ds.campus)
ORDER BY ds.campus;

SELECT SUM(fe.enrollment_count) AS total_enrollments,
       COUNT(*) FILTER (WHERE fe.grade IS NULL AND dd.full_date < '2025-02-01') AS missing_grades
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key;
```

*Expected:* `Unknown | 11`, so the campus chart hides nobody. Then the total row: psql prints `| 73`, and DBeaver shows [NULL] in its first cell. Then `73 | 4`: the two number cards with no filter.

## Break it

First, build the missing-grades card without the filter on ended terms. This is the query it asks.

```sql
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
WHERE fe.grade IS NULL;
```

You see `18`: the card also counts the 14 allowed blanks of the term still running. Compare it with step 14, which returns 4. The fix: keep the filter on Full Date, before `2025-02-01`.

Second, leave the academic year filter on 2024/2025, and read the card called Total enrollments. This is the query it asks.

```sql
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025';
```

You see `52`: a true number for one year, under a title that a reader takes for all years. To check, look at the filters above the cards before you read any number. The fix: clear the filter, and the card shows 73 again.

## If your result is wrong

First, check the warehouse. If step 14 does not show `73 | 4`, restore the warehouse again, as in Before you start. Then do step 2 again, and open the dashboard again. Metabase asks the warehouse each time, so the cards change too.

If a card is still wrong, the correct output of today is in `reference/`.

- [d6_question_recipes.md](reference/d6_question_recipes.md) lists the choices for every question and both filters, so you can compare them with yours.
- [d6_dashboard.svg](reference/d6_dashboard.svg) is a drawing of the finished dashboard with no filter on. It is not a screenshot, so your screen looks different, but the numbers are the same.
- [d6_dashboard_checks.sql](reference/d6_dashboard_checks.sql) gives every card's numbers, under every filter value. To see them, type this at the `thara=#` prompt:

`\i ../days/day-6/reference/d6_dashboard_checks.sql`

psql prints each result under its filter and its card. The files are in `days\day-6\reference`. You may use them whenever you need to, and they cost you no marks. One bad result never blocks the rest of the module.

If you forget your Metabase password, close Metabase's window and delete the folder `data\metabase` in your kit folder. Then start Metabase again, and make a new account. This deletes your questions and dashboards in Metabase. It never touches the warehouse.

If Metabase does not start at all, do steps 2, 5, 7, 9, 11, 14, 18 and 19 in psql. Write each number beside its visual on your sketch. Then build the dashboard when Metabase runs, with the numbers already checked.

## Today's deliverable

The plan names it: published interactive dashboard with five visuals and filters.

That is one dashboard, made by you alone. Published means saved in the collection Dean of Academic Affairs, not in your personal collection. Anyone who signs in to your Metabase finds it there. Your Metabase runs on your own computer, so you show it to others with your screenshots. Interactive means that the two filters change every card.

## Evidence

Keep these in folder `day-6` of your evidence repository. [Getting started](../../getting-started.md#your-evidence-repository) shows how to make it.

- `no-filter.png`: the dashboard with no filter on.
- `year-2023-2024.png` and `year-2024-2025.png`: the dashboard with each academic year.
- `business.png` and `computing.png`: the dashboard with each department.
- `dashboard-checks.txt`: the output of steps 14, 18 and 19, then of Prove it. To copy from the psql window, drag across the text with the mouse, then press Enter. Paste into Notepad, and save the file in your `work` folder before you upload it.

To save a screenshot, click the small picture that Windows shows after you drag. Then press Ctrl+S, and save it in your `work` folder under its name.

## Thara connection

The Dean asked which courses grow, and where to open another intake. Your dashboard answers on one page: 52 enrollments after 21, and Database Systems at the top with 18. The Registrar will look at the campus chart first, to see that Unknown is still there. The Head of Computing will set the department filter, and ask for a dashboard of his own.
