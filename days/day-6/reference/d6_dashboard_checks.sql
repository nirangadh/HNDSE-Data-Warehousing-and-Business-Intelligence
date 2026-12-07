-- d6_dashboard_checks.sql: the numbers each card of the Dean's dashboard must show.
-- Run it in psql from your work folder:  \i ../days/day-6/reference/d6_dashboard_checks.sql
-- It only reads the warehouse. Each result appears under its filter and its card.

SET search_path TO warehouse;

\echo No filter. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo No filter. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo No filter. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY ds.campus
ORDER BY ds.campus;

\echo No filter. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo No filter. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key;

\echo No filter. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01';

\echo Filter: academic year 2023/2024. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2023/2024'
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo Filter: academic year 2023/2024. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2023/2024'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Filter: academic year 2023/2024. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2023/2024'
GROUP BY ds.campus
ORDER BY ds.campus;

\echo Filter: academic year 2023/2024. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2023/2024'
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo Filter: academic year 2023/2024. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2023/2024';

\echo Filter: academic year 2023/2024. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01'
  AND dd.academic_year = '2023/2024';

\echo Filter: academic year 2024/2025. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025'
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo Filter: academic year 2024/2025. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Filter: academic year 2024/2025. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025'
GROUP BY ds.campus
ORDER BY ds.campus;

\echo Filter: academic year 2024/2025. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025'
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo Filter: academic year 2024/2025. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025';

\echo Filter: academic year 2024/2025. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01'
  AND dd.academic_year = '2024/2025';

\echo Filter: department Business. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Business'
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo Filter: department Business. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Business'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Filter: department Business. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Business'
GROUP BY ds.campus
ORDER BY ds.campus;

\echo Filter: department Business. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Business'
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo Filter: department Business. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Business';

\echo Filter: department Business. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01'
  AND dc.department = 'Business';

\echo Filter: department Computing. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing'
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo Filter: department Computing. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Filter: department Computing. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing'
GROUP BY ds.campus
ORDER BY ds.campus;

\echo Filter: department Computing. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing'
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo Filter: department Computing. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing';

\echo Filter: department Computing. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01'
  AND dc.department = 'Computing';

\echo Both filters: academic year 2024/2025 and department Computing. Card: Enrollments per term
SELECT dd.full_date, dd.semester, dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dc.department = 'Computing'
GROUP BY dd.full_date, dd.semester, dd.academic_year
ORDER BY dd.full_date;

\echo Both filters: academic year 2024/2025 and department Computing. Card: Enrollments per course
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dc.department = 'Computing'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Both filters: academic year 2024/2025 and department Computing. Card: Enrollments per campus
SELECT ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dc.department = 'Computing'
GROUP BY ds.campus
ORDER BY ds.campus;

\echo Both filters: academic year 2024/2025 and department Computing. Card: Top five courses
SELECT dc.course_name, dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dc.department = 'Computing'
GROUP BY dc.course_name, dc.department
ORDER BY enrollments DESC, dc.course_name
LIMIT 5;

\echo Both filters: academic year 2024/2025 and department Computing. Card: Total enrollments
SELECT SUM(fe.enrollment_count) AS total_enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dc.department = 'Computing';

\echo Both filters: academic year 2024/2025 and department Computing. Card: Missing grades for ended terms, target 0
SELECT COUNT(*) AS missing_grades
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE fe.grade IS NULL
  AND dd.full_date < '2025-02-01'
  AND dd.academic_year = '2024/2025' AND dc.department = 'Computing';
