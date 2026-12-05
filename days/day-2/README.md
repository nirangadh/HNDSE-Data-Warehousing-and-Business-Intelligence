# Day 2

## Materials

- [Theory slides: Build the spine](slides/day-2-theory.pdf) (PDF)
- [Lab slides: Build the star in SQL](slides/day-2-lab.pdf) (PDF)
- [Notes](notes.md): read before the lab
- [Lab sheet](lab.md): steps, prove it, break it, and what to do if your result is wrong
- The correct output, in reference: [d2_schema_and_seed.sql](reference/d2_schema_and_seed.sql)
- Interactive visuals. They run in the browser: open them from the [course website](https://nirangadh.github.io/HNDSE-Data-Warehousing-and-Business-Intelligence/days/day-2/), because GitHub shows them as code.
  - [Star schema explorer](artefacts/star-schema-explorer.html)

## Theory: Build the spine

**Ideas covered:** Grain is declared before the columns; Facts measure, dimensions describe; Denormalisation is a deliberate choice.

**Demonstration:** The star in DBeaver.

**Activity:** Fact or dimension?

**Components introduced:** 3, Star schema.

## Lab: Build the star in SQL

**Demonstration:** One table, live.

**Activity:** Test the star against your questions.

**You build:** component 3, Star schema.

## After this day

**Read:**

- Kimball and Caserta, The Data Warehouse ETL Toolkit, Chapter 5 (Delivering Dimension Tables) and Chapter 6 (Delivering Fact Tables).

**Self-check:** The notes' Self-Check asks one question per idea: the grain sentence, measures and context, star and snowflake. From the lab, explain why fact_enrollment is created after the three dimensions.

**Tasks:**

- Learn the grain sentence word for word.
- Optional extension: add dim_instructor and a key for it on the fact.
