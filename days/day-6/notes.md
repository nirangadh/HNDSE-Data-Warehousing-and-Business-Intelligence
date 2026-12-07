# Day 6 notes: Data visualisation

These notes explain how to draw a number so that its reader sees what the decision needs. Read them before the lab, and keep them open beside the slides.

## Before You Start

Bring the dashboard sketch you drew on Day 5. The lab builds it in Metabase, so the sketch is your plan for today.

You also need the restored warehouse: 20 students, 7 courses, 4 terms and 73 enrollments. The lab starts by restoring it, so every warehouse in the room is the same. Restoring costs you nothing.

From Day 5 you need two ideas. A KPI is a metric with a target and an owner. Self-service BI lets people ask their own questions of one warehouse.

> **Note.** Every count on this page comes from the restored warehouse. The lab checks each chart with a query, so you can check each count yourself.

## What You Will Be Able To Do

- Choose a chart from the question it must answer, and say why another chart hides the answer (LO5).
- Plan a dashboard for one role, with the few visuals that role acts on (LO5).
- Tell a metric card from a KPI card (LO5).
- Find what is misleading in a chart whose numbers are all correct (LO5).

## Key Words for Today

- **[Visual encoding](../../glossary.md#visual-encoding)**: how a number becomes something you see, such as the length of a bar.
- **[Line chart](../../glossary.md#line-chart)**: points joined in time order, such as enrollments per term.
- **[Bar chart](../../glossary.md#bar-chart)**: one bar for each category, such as enrollments per course.
- **[Pie chart](../../glossary.md#pie-chart)**: a circle cut into slices, one for each part of a whole.
- **[Query builder](../../glossary.md#query-builder)**: the part of Metabase where you choose a table, a measure and a grouping, and write no SQL.
- **[Dashboard](../../glossary.md#dashboard)**: one page of visuals, built for one role and its decisions.
- **[Dashboard filter](../../glossary.md#dashboard-filter)**: a choice at the top of a dashboard that narrows every card connected to it, such as one academic year.
- **[Metric card](../../glossary.md#metric-card)**: one number with no target, such as total enrollments.
- **[KPI card](../../glossary.md#kpi-card)**: one number shown with its target, such as missing grades, target 0.
- **[Misleading chart](../../glossary.md#misleading-chart)**: a chart that gives a wrong idea, even when every number in it is correct.
- **[Truncated axis](../../glossary.md#truncated-axis)**: an axis that does not start at zero, so differences look larger.
- **[Filter state](../../glossary.md#filter-state)**: which filters are on, and what each one is set to.

## Theory Thread

Day 5 gave each KPI its owner, and ended with your sketch of the Dean's dashboard. Today decides how each number is drawn, so that the Dean sees what the decision needs.

Three ideas build the day, in this order. First, the chart you choose decides what a reader can see. Next, a dashboard serves one role. Last, a chart can mislead even when every number in it is true.

To try the first idea before you read on, open the [Chart chooser](artefacts/chart-chooser.html). Pick a question about enrollments, and compare the chart that answers it with one that hides the answer.

## Idea 1 of 3 - A chart is an argument

Enrollments per course are 18, 10, 10, 10, 10, 8 and 7. Draw them once as a pie, and once as a bar chart.

In the pie, the 18 is plainly the largest slice. But is a slice of 10 larger than a slice of 8, and which slices are equal? The bar chart answers both at once. Why does the same data say different things?

> **Key idea.** The way a number is drawn decides what a reader can see in it. People judge position and length well, and judge angle, area and colour less well. Choose the chart from the question it must answer, not from the tool's menu.

Turning a number into something you see is called visual encoding. A bar chart turns each count into a length. A pie turns it into an angle and an area.

People read some encodings better than others. Position on a common scale comes first, then length, then angle and area, then colour. In a bar chart, every bar starts on the same line, so the reader compares the ends of the bars on one scale.

![The same seven numbers, as a pie and as a bar chart. Enrollments per course: Database Systems 18, four courses with 10 each, Financial Accounting 8 and Networking Fundamentals 7. In the pie, the slices of 10 and 8 look alike. In the bar chart, the four equal bars and the shorter ones are plain.](img/pie-and-bars.svg "The pie hides the tie. The bars show it.")

So start from the question. Each kind of question has a chart that answers it.

| The question | The chart | At the institute |
|---|---|---|
| How does a number change over time? | a line chart, with time in order on the horizontal axis | enrollments per term: 10, 11, 31 and 21 |
| How do categories compare? | a bar chart, sorted by value, with its axis starting at zero | enrollments per course |
| What is at the top of the list? | a short table | the top five courses |
| What is one number now? | a number card | 73 enrollments in total |

A bar chart can also follow its own order. The campus chart has only four bars, so alphabetical order is easy to read.

A number card shows one number on its own. It is a metric card, or a KPI card when the number has a target and an owner. Idea 2 shows one of each.

> **Analogy.**
>
> **Familiar idea.** A witness statement and a photograph of the same event.
>
> **The mapping.** The witness tells you what they noticed. The photograph shows positions you can measure. Both describe the event, but only one lets you check a distance.
>
> **Where it breaks.** A photograph can be framed to mislead too. A bar chart is more accurate than a pie, not automatically honest.
>
> **Back to the warehouse.** The bar chart is the photograph: the reader can measure that four courses tie at 10. The pie is a witness who says they looked about equal.

Each of the five visuals in the lab gets its chart type from its question. You build each one in Metabase's query builder, by choosing a table, a measure and a grouping.

That works because of the star you built on Day 2. Metabase reads the foreign keys of `fact_enrollment`, so it can join each dimension for you. You choose Course Name, and Metabase writes the join.

> **Thara.** The Head of Computing needs to see that four courses tie, because the timetable treats them alike.

> **Common mistake.** "Pick the chart that looks best in the menu." The menu does not know your question. The question decides the chart.

> **Quick check.** The Dean wants to see whether enrollments grow from term to term. Which chart, and what goes on the horizontal axis?
>
> - [ ] A pie chart, with one slice for each term
> - [x] A line chart, with the terms in time order on the horizontal axis
> - [ ] A bar chart, sorted so the largest term comes first
>
> **Why:** Growth is change over time, so time must run in order. Sorting by size puts 31 before 21, 11 and 10, and the order of the terms is lost. A pie has no order at all.

## Idea 2 of 3 - A dashboard answers one role's question

Imagine a dashboard with fourteen charts, built from every table in the warehouse.

Everyone opens it, and nobody acts on it. What is it for, and for whom?

> **Key idea.** A dashboard serves one role and the decisions that role makes. A role acts on a few numbers, and every extra chart competes with them for attention. Build for everyone and you build for no one.

So choose the role first. Then name its decisions, and then the visuals that support them.

The Dean decides where to open another intake, and which courses grow. The Dean's dashboard has five visuals, as in your sketch. They are a trend, a bar chart per course, a bar chart per campus, a top-five table and a pair of number cards. The pair makes six cards on the page.

The two number cards are not the same kind of card.

| Card | The number now | Target | Kind |
|---|---|---|---|
| Total enrollments | 73 | none | metric card |
| Missing grades for terms that have ended | 4 | 0 | KPI card |

Total enrollments has no target of its own, so it is a metric card. Missing grades has a target of 0, so it is a KPI card, and the card's title says the target. The [scenario page](../../scenario/organisation.md#9-key-performance-indicators) holds both of the institute's KPIs.

Why is the Registrar's KPI on the Dean's dashboard? The Dean set that target, so the Dean watches the count. The Registrar owns it, and works from a list of the enrollments. The count and the list belong on different dashboards.

A dashboard filter narrows the question, not the data. The Dean's dashboard has two: academic year and department. Nothing in the warehouse changes when you set one.

| Filter | Total enrollments | Missing grades |
|---|---|---|
| none | 73 | 4 |
| academic year 2023/2024 | 21 | 0 |
| academic year 2024/2025 | 52 | 4 |
| department Business | 18 | 0 |
| department Computing | 55 | 4 |

Each filter is connected to all six cards, and every card reads the same warehouse. So the cards always agree with each other.

The year filter also answers the Dean's own KPI, enrollments per academic year. Its target is no fewer than the year before. 52 is more than 21, so the target is met.

Look again at the missing-grades column. It shows 4 with no filter, and 4 again under 2024/2025 and under Computing. All four missing grades are in Computing courses, in 2024/2025. So a card that does not change may still be connected. Test it with a value that must change it, such as 2023/2024.

> **Analogy.**
>
> **Familiar idea.** A car's dashboard and the mechanic's diagnostic screen.
>
> **The mapping.** The driver sees speed, fuel and a few warning lights, the numbers a driver acts on. The mechanic's screen shows hundreds of readings, useful only in the workshop.
>
> **Where it breaks.** A car's dashboard is the same for every driver. A dashboard in BI is built for one role, and another role gets another one.
>
> **Back to the warehouse.** The Dean's dashboard is the driver's view: five visuals and two filters. The full warehouse is the mechanic's screen.

Fewer visuals, chosen for one role, lead to faster decisions.

> **Thara.** The Dean's dashboard says how many grades are missing. The Registrar's own dashboard would list which ones.

> **Common mistake.** "A filter changes the warehouse." It does not. It changes the question that every connected card asks.

> **Quick check.** The Registrar wants a table of every enrollment with a missing grade on the Dean's dashboard. Should it go there, or on the Registrar's own?
>
> - [ ] On the Dean's, because the Dean set the target
> - [x] On the Registrar's own, because the Registrar acts on each enrollment, and the Dean acts on the count
> - [ ] On both, because more charts make a better dashboard
>
> **Why:** The Dean needs one number against its target. The list is the Registrar's work, and on the Dean's page it would compete with the five visuals the Dean acts on.

## Idea 3 of 3 - A true number can still mislead

Every number on the dashboard came from the warehouse, and every query is correct.

Can a chart built only from correct numbers still give the reader a wrong idea?

> **Key idea.** A chart can mislead without a single false number. The axis, the order, the filter and what is left out all shape what the reader concludes. Check every chart for how it could mislead before a decision is made on it.

Start with the axis. A bar is read by its length, so its axis must start at zero. An axis that starts higher is a truncated axis.

Start the campus axis at 10, and Colombo's bar is 14 times as tall as Unknown's. From zero, the same bars are 24 and 11, so Colombo's is about twice as tall.

![The same four campus numbers on two axes. Colombo 24, Kandy 18, Online 20 and Unknown 11. With the axis starting at 10, Colombo's bar is 14 times as tall as Unknown's. With the axis starting at 0, it is about twice as tall.](img/two-axes.svg "The numbers are the same. The axis is not.")

Next, the order. Terms out of time order turn a trend into noise. Sorted by the name of the semester, the terms read 10, 31, 11, 21. In time order they are 10, 11, 31, 21.

Then, what is left out. Hide the Unknown campus, and the chart looks cleaner. But 11 enrollments leave the picture, so the campus bars add up to 62, not 73.

One more case looks like the same fault, and is not. With the filter on 2023/2024, the campus chart has only three bars. No student without a registry record was enrolled that year, so nobody is hidden.

Last, the filter. Leave the academic year on 2024/2025, and the card called Total enrollments shows 52. The number is true for that year. A reader who does not see the filter takes it for every year. So the filter state, which filters are on, must be easy to see.

A pie can mislead in its own way: many similar slices hide a tie that a bar chart shows.

Before you trust a chart, ask four questions.

1. Does the bar axis start at zero?
2. Is time in order?
3. What is left out?
4. Which filters are on?

> **Analogy.**
>
> **Familiar idea.** A photograph cropped to leave someone out.
>
> **The mapping.** Every part of the cropped photograph is real. Yet the picture now tells a different story about who was there.
>
> **Where it breaks.** A cropped photograph usually shows its edge. A dashboard rarely says what it filtered out, unless you design it to.
>
> **Back to the warehouse.** Show the Unknown campus, start bar axes at zero, keep time in order, and show which filters are on. The numbers stay true, and so does the picture.

The lab's dashboard shows its filters at the top, and keeps the Unknown campus visible.

> **Thara.** The Registrar refuses any campus chart that hides the 11 enrollments of students with no registry record.

> **Common mistake.** "The query is correct, so the chart is correct." A correct query can still feed a misleading chart. Check the axis, the order, the gaps and the filters.

> **Quick check.** A campus bar chart of all 73 enrollments shows only Colombo, Kandy and Online. What is missing, and how many enrollments does it hide?
>
> - [ ] Nothing, because the institute has only those three campuses
> - [x] The Unknown campus, which holds 11 enrollments
> - [ ] The 4 enrollments whose grades are missing
>
> **Why:** The three bars add up to 62. The other 11 enrollments belong to students with no registry record, so their campus is Unknown. They are real enrollments, and the chart must show them.

> **Quick check.** The Dean's printed dashboard says Total enrollments 52. The Registrar's copy, printed the same day, says 73. Both queries are correct. What happened?
>
> - [x] The Dean's copy was printed with the academic year filter on 2024/2025
> - [ ] The warehouse lost 21 enrollments between the two prints
> - [ ] One of the two copies uses a pie chart
>
> **Why:** 52 is the total for 2024/2025, and 73 is the total for both years. Only the filter state differs. Read the filters before you read the numbers.

## Theory Recap

1. A chart is an argument: the question decides the chart, because people read position and length better than angle and area.
2. A dashboard answers one role's question: the Dean's has five visuals and two filters, with a metric card and a KPI card.
3. A true number can still mislead: check the axis, the order, what is left out and which filters are on.

## Common Errors

- Choosing a chart from the menu, when the question should decide it.
- Adding charts to make a dashboard better. Every extra chart takes attention from the numbers the role acts on.
- Calling total enrollments a KPI. With no target of its own, it is a metric.
- Hiding the Unknown campus to make a chart look cleaner.
- Reading a number without looking at the filters.

## Self-Check

1. Why is a bar chart better than a pie for enrollments per course? *Answer:* The question is how the courses compare. The bars share one scale, so the reader sees the tie at 10. In the pie, slices of 10 and 8 look alike.
2. The Dean's dashboard shows total enrollments and missing grades. Which one is a KPI card, and why? *Answer:* Missing grades. It has a target, 0, and an owner, the Registrar. Total enrollments has no target, so it is a metric card.
3. Name two ways a chart of correct numbers can mislead. *Answer:* Any two of these. A bar axis does not start at zero, time is out of order, a category is left out, or a filter is left on.

## Words From Earlier Days

Today uses four words from Day 5: [metric](../../glossary.md#metric), [KPI](../../glossary.md#kpi), [target](../../glossary.md#target) and [self-service BI](../../glossary.md#self-service-bi). It also uses [measure](../../glossary.md#measure) and [dimension](../../glossary.md#dimension) from Day 2, and [unknown member](../../glossary.md#unknown-member) from Day 3. Look up any word in the [glossary](../../glossary.md).

## What Is Next

Day 7 leaves the institute. You run the whole method again on a new domain, an online shop, and build a second dashboard.

For extra reading, see the Metabase documentation on [questions](https://www.metabase.com/docs/v0.64/questions/introduction), [visualising results](https://www.metabase.com/docs/v0.64/questions/visualizations/visualizing-results) and [dashboard filters](https://www.metabase.com/docs/v0.64/dashboards/filters).
