# Day 1

## Materials

- [Theory slides: Why a warehouse exists](slides/day-1-theory.pdf) (PDF)
- [Lab slides: Same question, two systems](slides/day-1-lab.pdf) (PDF)
- [Notes](notes.md): read before the lab
- [Lab sheet](lab.md): steps, prove it, break it, and what to do if your result is wrong
- SQL: [d1_registration.sql](sql/d1_registration.sql)
- The correct output, in reference: [d1_requirements_reference.html](reference/d1_requirements_reference.html), [d1_requirements_reference.md](reference/d1_requirements_reference.md)
- Interactive visuals. They run in the browser: open them from the [course website](https://nirangadh.github.io/HNDSE-Data-Warehousing-and-Business-Intelligence/days/day-1/), because GitHub shows them as code.
  - [Same question, two designs](artefacts/oltp-vs-warehouse.html)

## Theory: Why a warehouse exists

**Ideas covered:** One database cannot do both jobs; What makes a warehouse a warehouse; Decision support is a chain, not a report.

**Demonstration:** A walk through the registration system in DBeaver.

**Activity:** Three offices, three totals.

**Components introduced:** 1, Registration system.

## Lab: Same question, two systems

**Demonstration:** The Dean's question on the projector.

**Activity:** Turn the voices into requirements.

**Demonstrated:** component 1, Registration system.

**You build:** component 2, Requirements.

## After this day

**Read:**

- Han, Kamber and Pei, Data Mining: Concepts and Techniques, 3rd edition, Chapter 4, section 4.1: what a data warehouse is.

**Self-check:** The notes' Self-Check asks one question per idea: OLTP and OLAP, the four properties, the chain. From the lab, explain why the system refuses a duplicate but cannot give campus.

**Tasks:**

- Bring the three questions you write in the lab to Day 2.
- Put your page in folder day-1 of your evidence repository.
