/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/tests/10_validation.sql
  Purpose:    Validate constraints, orphan counts, row counts, views, and analytical queries
*/

SET LINESIZE 180
SET PAGESIZE 100
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

-- 1. Confirm PDB & current user context
SHOW CON_NAME
SHOW USER

-- 2. Confirm all named constraints are ENABLED and VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE constraint_name NOT LIKE 'SYS\_%' ESCAPE '\'
ORDER BY table_name, constraint_name;

-- 3. Row counts across core tables
SELECT 'LEARNERS' AS table_name, COUNT(*) AS row_count FROM learners
UNION ALL
SELECT 'COURSES', COUNT(*) FROM courses
UNION ALL
SELECT 'COURSE_PREREQUISITES', COUNT(*) FROM course_prerequisites
UNION ALL
SELECT 'ENROLLMENTS', COUNT(*) FROM enrollments
UNION ALL
SELECT 'ENGAGEMENT_METRICS', COUNT(*) FROM engagement_metrics
UNION ALL
SELECT 'CERTIFICATES', COUNT(*) FROM certificates
UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;

-- 4. Orphan checks (must all return 0)
SELECT COUNT(*) AS orphan_enrollments_learner
FROM enrollments e
WHERE NOT EXISTS (SELECT 1 FROM learners l WHERE l.learner_id = e.learner_id);

SELECT COUNT(*) AS orphan_enrollments_course
FROM enrollments e
WHERE NOT EXISTS (SELECT 1 FROM courses c WHERE c.course_id = e.course_id);

SELECT COUNT(*) AS orphan_engagement_enrollment
FROM engagement_metrics em
WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.enrollment_id = em.enrollment_id);

SELECT COUNT(*) AS orphan_certificates_enrollment
FROM certificates cert
WHERE NOT EXISTS (SELECT 1 FROM enrollments e WHERE e.enrollment_id = cert.enrollment_id);

-- 5. Analytical query: JOIN + GROUP BY + HAVING
SELECT
    c.course_code,
    e.enrollment_status,
    COUNT(*) AS enrollment_cnt,
    ROUND(AVG(e.numeric_grade), 2) AS avg_grade
FROM enrollments e
JOIN courses c ON c.course_id = e.course_id
GROUP BY c.course_code, e.enrollment_status
HAVING COUNT(*) >= 1
ORDER BY c.course_code, e.enrollment_status;

-- 6. Subquery: learners whose total_events exceeds overall average engagement events
SELECT
    l.external_user_code,
    em.total_events,
    em.active_days
FROM engagement_metrics em
JOIN enrollments e ON e.enrollment_id = em.enrollment_id
JOIN learners l ON l.learner_id = e.learner_id
WHERE em.total_events > (
    SELECT AVG(total_events) FROM engagement_metrics
)
ORDER BY em.total_events DESC
FETCH FIRST 10 ROWS ONLY;

-- 7. View checks
SELECT COUNT(*) AS progress_report_rows FROM vw_enrollment_progress_report;
SELECT * FROM vw_course_performance_summary ORDER BY course_code;
SELECT COUNT(*) AS verified_certs_ro_rows FROM vw_verified_certificates_ro;