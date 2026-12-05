# Day 4

## Materials

- [Theory slides: ETL part 2: reduce and load, then OLAP](slides/day-4-theory.pdf) (PDF)
- [Lab slides: Load the warehouse](slides/day-4-lab.pdf) (PDF)
- [Notes](notes.md): read before the lab
- [Lab sheet](lab.md): steps, prove it, break it, and what to do if your result is wrong
- Notebooks: [d4_load_skeleton.ipynb](notebooks/d4_load_skeleton.ipynb), [d4_load_solution.ipynb](notebooks/d4_load_solution.ipynb)
- The correct output, in reference: [d4_load_report.html](reference/d4_load_report.html), [d4_load_report.md](reference/d4_load_report.md), [dw_complete.sql](reference/dw_complete.sql)
- Interactive visuals. They run in the browser: open them from the [course website](https://nirangadh.github.io/HNDSE-Data-Warehousing-and-Business-Intelligence/days/day-4/), because GitHub shows them as code.
  - [OLAP cube explorer](artefacts/olap-cube.html)

## Theory: ETL part 2: reduce and load, then OLAP

**Ideas covered:** Reduction never lowers the grain; The warehouse invents its own keys; A cube is a set of query shapes.

**Demonstration:** The load in psql.

**Activity:** Name the shape.

**Components introduced:** 5, Loaded warehouse; 6, OLAP query shapes.

## Lab: Load the warehouse

**Demonstration:** Read the COPY counts.

**Activity:** Before and after.

**You build:** component 5, Loaded warehouse; component 6, OLAP query shapes.

## After this day

**Read:**

- Han, Kamber and Pei, Data Mining: Concepts and Techniques, 3rd edition, Chapter 4, section 4.2.5 (OLAP operations) and section 4.4.4 (ROLAP, MOLAP and HOLAP).

**Self-check:** The notes' Self-Check asks one question per idea: reduction, surrogate keys, the cube. From the lab, explain why backslash-copy leaves a SERIAL sequence where it was.

**Tasks:**

- Your lecturer releases the coursework brief today. Read it before the next day.
- Start the coursework: declare the grain of the clinic warehouse.
