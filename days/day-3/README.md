# Day 3

## Materials

- [Theory slides: ETL part 1: cleanse, integrate, transform](slides/day-3-theory.pdf) (PDF)
- [Lab slides: Cleanse and integrate](slides/day-3-lab.pdf) (PDF)
- [Notes](notes.md): read before the lab
- [Lab sheet](lab.md): steps, prove it, break it, and what to do if your result is wrong
- Data files: [enrollments_raw.csv](data/enrollments_raw.csv), [student_registry.csv](data/student_registry.csv)
- Notebooks: [d3_etl_skeleton.ipynb](notebooks/d3_etl_skeleton.ipynb), [d3_etl_solution.ipynb](notebooks/d3_etl_solution.ipynb)
- The correct output, in reference: [enrollments_conformed.csv](reference/enrollments_conformed.csv)
- Interactive visuals. They run in the browser: open them from the [course website](https://nirangadh.github.io/HNDSE-Data-Warehousing-and-Business-Intelligence/days/day-3/), because GitHub shows them as code.
  - [ETL pipeline explorer](artefacts/etl-pipeline.html)

## Theory: ETL part 1: cleanse, integrate, transform

**Ideas covered:** Data quality is measured, not felt; The grain statement is executable; A lookup can multiply rows silently.

**Demonstration:** The two failures, live.

**Activity:** Count before you clean.

**Components introduced:** 4, Conformed enrollment file.

## Lab: Cleanse and integrate

**Demonstration:** Profile first.

**You build:** component 4, Conformed enrollment file.

## After this day

**Read:**

- Kimball and Caserta, The Data Warehouse ETL Toolkit, Chapter 4 (Cleaning and Conforming).

**Self-check:** The notes' Self-Check asks one question per idea: the quality dimensions, the grain as a business key, counting across a join. From the lab, explain why df.duplicated() with no subset returns 0 on this file.

**Tasks:**

- Keep your before-and-after counts; Day 4 adds the warehouse column to them.
- Check that your file has 73 rows before you leave.
