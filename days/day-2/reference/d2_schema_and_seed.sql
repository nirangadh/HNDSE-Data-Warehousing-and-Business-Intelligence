-- d2_schema_and_seed.sql: the Thara Institute of Computing's star schema, with its seed rows.
-- The Thara Institute of Computing is fictional. Run it in the database `thara`:
--   psql -d thara -f d2_schema_and_seed.sql
-- It replaces the four warehouse tables, so you can run it again after a mistake.

CREATE SCHEMA IF NOT EXISTS warehouse;
SET search_path TO warehouse;
DROP TABLE IF EXISTS fact_enrollment, dim_student, dim_course, dim_date;

CREATE TABLE dim_student (
    student_key    SERIAL PRIMARY KEY,   -- surrogate key
    student_id     INTEGER NOT NULL,     -- natural key from OLTP
    first_name     VARCHAR(50),
    last_name      VARCHAR(50),
    email          VARCHAR(120),
    date_of_birth  DATE,
    nationality    VARCHAR(50)
);

CREATE TABLE dim_course (
    course_key     SERIAL PRIMARY KEY,   -- surrogate key
    course_id      INTEGER NOT NULL,     -- natural key from OLTP
    course_name    VARCHAR(120),
    department     VARCHAR(80),          -- denormalised onto every row
    credits        INTEGER,
    level          VARCHAR(20)
);

CREATE TABLE dim_date (           -- one row per academic term
    date_key       SERIAL PRIMARY KEY,
    full_date      DATE NOT NULL,     -- the first day of the term
    semester       VARCHAR(20),
    academic_year  VARCHAR(9),        -- e.g. '2023/2024'
    month          INTEGER,           -- month of full_date
    year           INTEGER,           -- calendar year of full_date
    quarter        INTEGER            -- calendar quarter of full_date
);

CREATE TABLE fact_enrollment (
    enrollment_key    SERIAL PRIMARY KEY,
    student_key       INTEGER NOT NULL REFERENCES dim_student(student_key),
    course_key        INTEGER NOT NULL REFERENCES dim_course(course_key),
    date_key          INTEGER NOT NULL REFERENCES dim_date(date_key),
    grade             VARCHAR(2),          -- outcome: a letter, never added; empty until entered
    enrollment_count  INTEGER NOT NULL DEFAULT 1,  -- additive measure: 1 on every row
    CONSTRAINT fact_enrollment_one_per_grain
        UNIQUE (student_key, course_key, date_key) -- the grain: one row per student, course and term
);

-- Seed rows. SERIAL gives each dimension row its key in the order the rows are inserted:
-- student_key 1 is the first student below, course_key 1 the first course, date_key 1 the first term.

INSERT INTO dim_student (student_id, first_name, last_name, email, date_of_birth, nationality) VALUES
(3010, 'Lahiru', 'Peiris', 'lahiru.p@thara.example', NULL, 'Sri Lankan'),
(3011, 'Achini', 'Rajapaksa', 'achini.r@thara.example', '2003-03-12', 'Sri Lankan'),
(3012, 'Kasun', 'Dissanayake', 'kasun.d@thara.example', '1999-10-21', 'Sri Lankan'),
(3013, 'Nadeesha', 'Ekanayake', 'nadeesha.e@thara.example', '2000-08-13', 'Sri Lankan'),
(3014, 'Buddhika', 'Karunaratne', 'buddhika.k@thara.example', '2003-01-08', 'Sri Lankan'),
(3015, 'Hansi', 'Weerasinghe', 'hansi.w@thara.example', '1999-04-19', 'Sri Lankan');

INSERT INTO dim_course (course_id, course_name, department, credits, level) VALUES
(2001, 'Database Systems', 'Computing', 15, 'Level 4'),
(2002, 'Web Development', 'Computing', 15, 'Level 4'),
(2003, 'Object Oriented Programming', 'Computing', 20, 'Level 4'),
(2004, 'Data Warehousing and Business Intelligence', 'Computing', 15, 'Level 4'),
(2005, 'Financial Accounting', 'Business', 15, 'Level 4'),
(2006, 'Marketing Principles', 'Business', 15, 'Level 4'),
(2007, 'Networking Fundamentals', 'Computing', 20, 'Level 4');

INSERT INTO dim_date (full_date, semester, academic_year, month, year, quarter) VALUES
('2023-09-01', 'Semester 1', '2023/2024', 9, 2023, 3),
('2024-02-01', 'Semester 2', '2023/2024', 2, 2024, 1),
('2024-09-01', 'Semester 1', '2024/2025', 9, 2024, 3),
('2025-02-01', 'Semester 2', '2024/2025', 2, 2025, 1);

INSERT INTO fact_enrollment (student_key, course_key, date_key, grade, enrollment_count) VALUES
(1, 1, 3, 'A', 1),
(1, 2, 4, NULL, 1),
(2, 4, 3, 'D', 1),
(2, 5, 3, 'F', 1),
(2, 7, 4, NULL, 1),
(3, 1, 3, 'F', 1),
(3, 3, 4, NULL, 1),
(4, 2, 3, 'A', 1),
(4, 4, 4, NULL, 1),
(5, 1, 1, 'A', 1),
(5, 6, 3, 'A', 1),
(6, 3, 3, 'C', 1),
(6, 7, 4, NULL, 1),
(1, 4, 1, 'F', 1),
(2, 5, 2, 'F', 1),
(3, 1, 2, 'A', 1),
(4, 7, 2, 'C', 1),
(5, 3, 1, 'B', 1),
(6, 1, 2, 'C', 1);

RESET search_path;
