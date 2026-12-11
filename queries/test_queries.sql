/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       queries/test_queries.sql
  Purpose:    Analytical test queries (joins, GROUP BY, subqueries, and views)
*/

SET LINESIZE 180
SET PAGESIZE 100
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

SHOW CON_NAME
SHOW USER

-- 1. Multi-table JOIN: learner enrollments, courses, and engagement metrics
SELECT
    l.external_user_code,
    l.country_name,
    c.course_code,
    c.term_label,
    e.enrollment_status,
    e.numeric_grade,
    em.total_events,
    em.active_days
FROM enrollments e
JOIN learners l
    ON l.learner_id = e.learner_id
JOIN courses c
    ON c.course_id = e.course_id
LEFT JOIN engagement_metrics em
    ON em.enrollment_id = e.enrollment_id
ORDER BY l.external_user_code, c.course_code
FETCH FIRST 20 ROWS ONLY;

-- 2. GROUP BY & HAVING: enrollment counts and average grades by institution and status
SELECT
    c.institution_code,
    e.enrollment_status,
    COUNT(*) AS total_rows,
    COUNT(e.numeric_grade) AS graded_rows,
    ROUND(AVG(e.numeric_grade), 2) AS avg_grade,
    SUM(NVL(em.total_events, 0)) AS total_events
FROM enrollments e
JOIN courses c
    ON c.course_id = e.course_id
LEFT JOIN engagement_metrics em
    ON em.enrollment_id = e.enrollment_id
GROUP BY
    c.institution_code,
    e.enrollment_status
HAVING COUNT(*) >= 1
ORDER BY
    c.institution_code,
    e.enrollment_status;

-- 3. Scalar & IN subqueries: courses with above-average engagement and certified learners
SELECT
    c.course_code,
    c.institution_code,
    COUNT(e.enrollment_id) AS high_engagement_enrollments
FROM courses c
JOIN enrollments e
    ON e.course_id = c.course_id
JOIN engagement_metrics em
    ON em.enrollment_id = e.enrollment_id
WHERE em.total_events > (
    SELECT AVG(total_events)
    FROM engagement_metrics
)
  AND e.enrollment_id IN (
    SELECT enrollment_id
    FROM engagement_metrics
    WHERE viewed_flag = 'Y'
)
GROUP BY
    c.course_code,
    c.institution_code
ORDER BY
    high_engagement_enrollments DESC;

-- 4. Correlated subquery: learners whose grade is at or above their course average grade
SELECT
    l.external_user_code,
    c.course_code,
    e.numeric_grade
FROM enrollments e
JOIN learners l
    ON l.learner_id = e.learner_id
JOIN courses c
    ON c.course_id = e.course_id
WHERE e.numeric_grade IS NOT NULL
  AND e.numeric_grade >= (
    SELECT AVG(e2.numeric_grade)
    FROM enrollments e2
    WHERE e2.course_id = e.course_id
      AND e2.numeric_grade IS NOT NULL
)
ORDER BY c.course_code, e.numeric_grade DESC
FETCH FIRST 20 ROWS ONLY;

-- 5. Querying all three views
SELECT COUNT(*) AS vw_enrollment_progress_cnt
FROM vw_enrollment_progress_report;

SELECT *
FROM vw_course_performance_summary
ORDER BY course_code;

SELECT COUNT(*) AS vw_verified_certs_cnt
FROM vw_verified_certificates_ro;