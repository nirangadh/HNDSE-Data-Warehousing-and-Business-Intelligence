-- d5_olap_queries.sql: the correct output of the Day 5 lab, steps 3 to 13.
-- Run it in psql from your work folder:  \i ../days/day-5/reference/d5_olap_queries.sql
-- It only reads the warehouse. Each result appears under its step number.

SET search_path TO warehouse;

\echo Step 3: rows in each table
SELECT 'dim_student' AS table_name, COUNT(*) AS row_count FROM dim_student
UNION ALL SELECT 'dim_course', COUNT(*) FROM dim_course
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'fact_enrollment', COUNT(*) FROM fact_enrollment;

\echo Step 4: slice
SELECT dc.department, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dd.semester = 'Semester 1'
GROUP BY dc.department
ORDER BY dc.department;

\echo Step 5: dice
SELECT ds.campus, dd.semester, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dc.department = 'Computing'
  AND dd.academic_year = '2024/2025'
  AND ds.campus IN ('Colombo', 'Kandy')
GROUP BY ds.campus, dd.semester
ORDER BY ds.campus, dd.semester;

\echo Step 6: drill down, level 1
SELECT dd.academic_year, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dd.academic_year
ORDER BY dd.academic_year;

\echo Step 7: drill down, level 2
SELECT dd.academic_year, dd.semester, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dd.academic_year, dd.semester
ORDER BY dd.academic_year, dd.semester;

\echo Step 8: drill down, level 3
SELECT dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
WHERE dd.academic_year = '2024/2025' AND dd.semester = 'Semester 1'
GROUP BY dc.course_name
ORDER BY enrollments DESC, dc.course_name;

\echo Step 9: roll up
SELECT dc.department, dc.course_name, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_course dc ON fe.course_key = dc.course_key
GROUP BY ROLLUP (dc.department, dc.course_name)
ORDER BY dc.department, dc.course_name;

\echo Step 10: pivot
SELECT dc.course_name,
       SUM(fe.enrollment_count) FILTER (WHERE dd.academic_year = '2023/2024') AS "2023/2024",
       SUM(fe.enrollment_count) FILTER (WHERE dd.academic_year = '2024/2025') AS "2024/2025"
FROM fact_enrollment fe
JOIN dim_course dc ON fe.course_key = dc.course_key
JOIN dim_date dd ON fe.date_key = dd.date_key
GROUP BY dc.course_name
ORDER BY dc.course_name;

\echo Step 11: GROUPING SETS
SELECT dc.department, ds.campus, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
GROUP BY GROUPING SETS ((dc.department), (ds.campus), ())
ORDER BY dc.department, ds.campus;

\echo Step 12: CUBE with GROUPING()
SELECT dc.department, ds.campus,
       GROUPING(dc.department) AS all_departments,
       GROUPING(ds.campus) AS all_campuses,
       SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
JOIN dim_student ds ON fe.student_key = ds.student_key
JOIN dim_course dc ON fe.course_key = dc.course_key
GROUP BY CUBE (dc.department, ds.campus)
ORDER BY dc.department, ds.campus;

\echo Step 13: GROUPING() on grades
SELECT fe.grade, GROUPING(fe.grade) AS is_total, SUM(fe.enrollment_count) AS enrollments
FROM fact_enrollment fe
GROUP BY ROLLUP (fe.grade)
ORDER BY fe.grade;
