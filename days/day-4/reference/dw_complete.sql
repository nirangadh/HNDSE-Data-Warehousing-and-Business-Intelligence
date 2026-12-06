--
-- PostgreSQL database dump
--

\restrict tharadwbi

-- Dumped from database version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.15 (Ubuntu 16.15-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: warehouse; Type: SCHEMA; Schema: -; Owner: -
--

-- Remove schema warehouse and everything in it, so the restore always starts clean.
DROP SCHEMA IF EXISTS warehouse CASCADE;
CREATE SCHEMA warehouse;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dim_course; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_course (
    course_key integer NOT NULL,
    course_id integer NOT NULL,
    course_name character varying(120),
    department character varying(80),
    credits integer,
    level character varying(20)
);


--
-- Name: dim_course_course_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_course_course_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_course_course_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_course_course_key_seq OWNED BY warehouse.dim_course.course_key;


--
-- Name: dim_date; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_date (
    date_key integer NOT NULL,
    full_date date NOT NULL,
    semester character varying(20),
    academic_year character varying(9),
    month integer,
    year integer,
    quarter integer
);


--
-- Name: dim_date_date_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_date_date_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_date_date_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_date_date_key_seq OWNED BY warehouse.dim_date.date_key;


--
-- Name: dim_student; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.dim_student (
    student_key integer NOT NULL,
    student_id integer NOT NULL,
    first_name character varying(50),
    last_name character varying(50),
    email character varying(120),
    date_of_birth date,
    nationality character varying(50),
    gender character varying(10),
    campus character varying(20),
    programme character varying(40),
    entry_year integer
);


--
-- Name: dim_student_student_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.dim_student_student_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_student_student_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.dim_student_student_key_seq OWNED BY warehouse.dim_student.student_key;


--
-- Name: fact_enrollment; Type: TABLE; Schema: warehouse; Owner: -
--

CREATE TABLE warehouse.fact_enrollment (
    enrollment_key integer NOT NULL,
    student_key integer NOT NULL,
    course_key integer NOT NULL,
    date_key integer NOT NULL,
    grade character varying(2),
    enrollment_count integer DEFAULT 1 NOT NULL
);


--
-- Name: fact_enrollment_enrollment_key_seq; Type: SEQUENCE; Schema: warehouse; Owner: -
--

CREATE SEQUENCE warehouse.fact_enrollment_enrollment_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fact_enrollment_enrollment_key_seq; Type: SEQUENCE OWNED BY; Schema: warehouse; Owner: -
--

ALTER SEQUENCE warehouse.fact_enrollment_enrollment_key_seq OWNED BY warehouse.fact_enrollment.enrollment_key;


--
-- Name: dim_course course_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_course ALTER COLUMN course_key SET DEFAULT nextval('warehouse.dim_course_course_key_seq'::regclass);


--
-- Name: dim_date date_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_date ALTER COLUMN date_key SET DEFAULT nextval('warehouse.dim_date_date_key_seq'::regclass);


--
-- Name: dim_student student_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_student ALTER COLUMN student_key SET DEFAULT nextval('warehouse.dim_student_student_key_seq'::regclass);


--
-- Name: fact_enrollment enrollment_key; Type: DEFAULT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment ALTER COLUMN enrollment_key SET DEFAULT nextval('warehouse.fact_enrollment_enrollment_key_seq'::regclass);


--
-- Data for Name: dim_course; Type: TABLE DATA; Schema: warehouse; Owner: -
--

COPY warehouse.dim_course (course_key, course_id, course_name, department, credits, level) FROM stdin;
1	2001	Database Systems	Computing	15	Level 4
2	2002	Web Development	Computing	15	Level 4
3	2003	Object Oriented Programming	Computing	20	Level 4
4	2004	Data Warehousing and Business Intelligence	Computing	15	Level 4
5	2005	Financial Accounting	Business	15	Level 4
6	2006	Marketing Principles	Business	15	Level 4
7	2007	Networking Fundamentals	Computing	20	Level 4
\.


--
-- Data for Name: dim_date; Type: TABLE DATA; Schema: warehouse; Owner: -
--

COPY warehouse.dim_date (date_key, full_date, semester, academic_year, month, year, quarter) FROM stdin;
1	2023-09-01	Semester 1	2023/2024	9	2023	3
2	2024-02-01	Semester 2	2023/2024	2	2024	1
3	2024-09-01	Semester 1	2024/2025	9	2024	3
4	2025-02-01	Semester 2	2024/2025	2	2025	1
\.


--
-- Data for Name: dim_student; Type: TABLE DATA; Schema: warehouse; Owner: -
--

COPY warehouse.dim_student (student_key, student_id, first_name, last_name, email, date_of_birth, nationality, gender, campus, programme, entry_year) FROM stdin;
1	3001	Amara	Perera	amara.p@thara.example	1999-01-24	Sri Lankan	M	Colombo	BSc (Hons) Computing	2022
2	3002	Nimal	Silva	nimal.silva@thara.example	1999-11-24	Sri Lankan	M	Kandy	BSc (Hons) Computing	2024
3	3003	Kavya	Fernando	kavya.f@thara.example	1998-02-07	Sri Lankan	F	Colombo	BSc (Hons) Computing	2024
4	3004	Ruwan	Jayasuriya	ruwan.j@thara.example	2001-12-21	Sri Lankan	F	Colombo	HND Software Engineering	2022
5	3005	Dilani	Wickramasinghe	dilani.w@thara.example	1998-03-23	Sri Lankan	F	Online	BSc (Hons) Computing	2023
6	3006	Chamara	Bandara	chamara.b@thara.example	2001-06-04	Sri Lankan	M	Colombo	HND Software Engineering	2023
7	3007	Ishara	Gunawardena	ishara.g@thara.example	2003-10-09	Sri Lankan	F	Kandy	BSc (Hons) Computing	2024
8	3008	Tharindu	Rathnayake	tharindu.r@thara.example	2004-02-18	Sri Lankan	Unknown	Online	HND Software Engineering	2024
9	3009	Sanduni	Mendis	sanduni.m@thara.example	2001-12-03	Sri Lankan	Unknown	Colombo	HND Software Engineering	2024
10	3010	Lahiru	Peiris	lahiru.p@thara.example	\N	Sri Lankan	M	Kandy	HND Software Engineering	2023
11	3011	Achini	Rajapaksa	achini.r@thara.example	2003-03-12	Sri Lankan	M	Online	HND Software Engineering	\N
12	3012	Kasun	Dissanayake	kasun.d@thara.example	1999-10-21	Sri Lankan	F	Online	BSc (Hons) Computing	2024
13	3013	Nadeesha	Ekanayake	nadeesha.e@thara.example	2000-08-13	Sri Lankan	M	Online	BSc (Hons) Computing	2024
14	3014	Buddhika	Karunaratne	buddhika.k@thara.example	2003-01-08	Sri Lankan	M	Kandy	HND Software Engineering	2023
15	3015	Hansi	Weerasinghe	hansi.w@thara.example	1999-04-19	Sri Lankan	M	Online	HND Software Engineering	2022
16	3016	Priya	Kumar	priya.kumar@thara.example	2004-11-15	Indian	F	Colombo	BSc (Hons) Computing	2023
17	3017	Ahmed	Rizwan	ahmed.r@thara.example	2002-12-19	Maldivian	F	Kandy	HND Software Engineering	2024
18	3018	Mohamed	Faisal	mohamed.f@thara.example	\N	Maldivian	Unknown	Unknown	Unknown	\N
19	3019	Zhang	Wei	zhang.wei@thara.example	\N	Chinese	Unknown	Unknown	Unknown	\N
20	3020	Ayesha	Khan	ayesha.khan@thara.example	\N	Pakistani	Unknown	Unknown	Unknown	\N
\.


--
-- Data for Name: fact_enrollment; Type: TABLE DATA; Schema: warehouse; Owner: -
--

COPY warehouse.fact_enrollment (enrollment_key, student_key, course_key, date_key, grade, enrollment_count) FROM stdin;
1	1	1	3	\N	1
2	1	2	3	\N	1
3	1	3	4	\N	1
4	1	4	4	\N	1
5	2	1	3	\N	1
6	2	3	3	\N	1
7	2	5	2	A	1
8	3	2	3	A	1
9	3	4	4	\N	1
10	4	1	1	F	1
11	4	6	3	F	1
12	4	7	4	\N	1
13	5	3	3	B	1
14	5	4	4	\N	1
15	6	1	3	A	1
16	6	5	3	D	1
17	6	6	4	\N	1
18	7	2	3	B	1
19	7	7	4	\N	1
20	8	4	3	A	1
21	8	1	2	D	1
22	9	3	3	C	1
23	9	6	4	\N	1
24	10	1	3	A	1
25	10	2	4	\N	1
26	11	4	3	D	1
27	11	5	3	F	1
28	11	7	4	\N	1
29	12	1	3	F	1
30	12	3	4	\N	1
31	13	2	3	A	1
32	13	4	4	\N	1
33	14	1	1	A	1
34	14	6	3	A	1
35	15	3	3	C	1
36	15	7	4	\N	1
37	16	4	3	B	1
38	16	1	4	\N	1
39	17	2	3	B	1
40	17	5	4	C	1
41	18	1	3	F	1
42	18	3	3	F	1
43	18	4	4	F	1
44	18	6	4	F	1
45	19	1	3	D	1
46	19	2	3	F	1
47	19	7	4	D	1
48	19	5	4	B	1
49	20	4	3	B	1
50	20	3	4	F	1
51	20	1	4	B	1
52	2	2	2	C	1
53	3	6	1	D	1
54	4	2	1	B	1
55	5	6	2	F	1
56	6	6	2	D	1
57	7	3	3	Z	1
58	8	1	3	B	1
59	9	6	3	D	1
60	10	4	1	F	1
61	11	5	2	F	1
62	12	1	2	A	1
63	13	7	2	C	1
64	14	3	1	B	1
65	15	1	2	C	1
66	16	5	3	C	1
67	17	2	1	B	1
68	2	5	1	D	1
69	3	1	1	C	1
70	4	1	3	F	1
71	5	1	2	D	1
72	6	7	2	B	1
73	7	6	1	F	1
\.


--
-- Name: dim_course_course_key_seq; Type: SEQUENCE SET; Schema: warehouse; Owner: -
--

SELECT pg_catalog.setval('warehouse.dim_course_course_key_seq', 7, true);


--
-- Name: dim_date_date_key_seq; Type: SEQUENCE SET; Schema: warehouse; Owner: -
--

SELECT pg_catalog.setval('warehouse.dim_date_date_key_seq', 4, true);


--
-- Name: dim_student_student_key_seq; Type: SEQUENCE SET; Schema: warehouse; Owner: -
--

SELECT pg_catalog.setval('warehouse.dim_student_student_key_seq', 20, true);


--
-- Name: fact_enrollment_enrollment_key_seq; Type: SEQUENCE SET; Schema: warehouse; Owner: -
--

SELECT pg_catalog.setval('warehouse.fact_enrollment_enrollment_key_seq', 73, true);


--
-- Name: dim_course dim_course_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_course
    ADD CONSTRAINT dim_course_pkey PRIMARY KEY (course_key);


--
-- Name: dim_date dim_date_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_date
    ADD CONSTRAINT dim_date_pkey PRIMARY KEY (date_key);


--
-- Name: dim_student dim_student_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.dim_student
    ADD CONSTRAINT dim_student_pkey PRIMARY KEY (student_key);


--
-- Name: fact_enrollment fact_enrollment_one_per_grain; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment
    ADD CONSTRAINT fact_enrollment_one_per_grain UNIQUE (student_key, course_key, date_key);


--
-- Name: fact_enrollment fact_enrollment_pkey; Type: CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment
    ADD CONSTRAINT fact_enrollment_pkey PRIMARY KEY (enrollment_key);


--
-- Name: fact_enrollment fact_enrollment_course_key_fkey; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment
    ADD CONSTRAINT fact_enrollment_course_key_fkey FOREIGN KEY (course_key) REFERENCES warehouse.dim_course(course_key);


--
-- Name: fact_enrollment fact_enrollment_date_key_fkey; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment
    ADD CONSTRAINT fact_enrollment_date_key_fkey FOREIGN KEY (date_key) REFERENCES warehouse.dim_date(date_key);


--
-- Name: fact_enrollment fact_enrollment_student_key_fkey; Type: FK CONSTRAINT; Schema: warehouse; Owner: -
--

ALTER TABLE ONLY warehouse.fact_enrollment
    ADD CONSTRAINT fact_enrollment_student_key_fkey FOREIGN KEY (student_key) REFERENCES warehouse.dim_student(student_key);


--
-- PostgreSQL database dump complete
--

\unrestrict tharadwbi

