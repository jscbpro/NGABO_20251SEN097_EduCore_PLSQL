/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/ddl/04_views.sql
  Purpose:    Create reporting, summary (GROUP BY), and read-only views for EduCore
*/

WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

-- 1. Reporting view (multi-table join): combines learner, course, enrollment, engagement, and certificate details
CREATE OR REPLACE VIEW vw_enrollment_progress_report AS
SELECT
    e.enrollment_id,
    l.learner_id,
    l.external_user_code,
    l.country_name,
    l.education_level,
    c.course_id,
    c.course_code,
    c.institution_code,
    c.term_label,
    e.enrollment_status,
    e.numeric_grade,
    e.certified_flag,
    e.last_activity_date,
    NVL(em.viewed_flag, 'N')    AS viewed_flag,
    NVL(em.explored_flag, 'N')  AS explored_flag,
    NVL(em.total_events, 0)     AS total_events,
    NVL(em.active_days, 0)      AS active_days,
    NVL(em.video_plays, 0)      AS video_plays,
    NVL(em.chapters_viewed, 0)  AS chapters_viewed,
    NVL(em.forum_posts, 0)      AS forum_posts,
    cert.certificate_code,
    cert.issued_date
FROM enrollments e
JOIN learners l
    ON l.learner_id = e.learner_id
JOIN courses c
    ON c.course_id = e.course_id
LEFT JOIN engagement_metrics em
    ON em.enrollment_id = e.enrollment_id
LEFT JOIN certificates cert
    ON cert.enrollment_id = e.enrollment_id;

-- 2. Summary view (GROUP BY): aggregates enrollment counts, grades, certifications, and engagement per course
CREATE OR REPLACE VIEW vw_course_performance_summary AS
SELECT
    c.course_id,
    c.course_code,
    c.institution_code,
    c.term_label,
    c.seat_limit,
    COUNT(e.enrollment_id)                                         AS total_enrollments,
    COUNT(CASE WHEN e.enrollment_status = 'COMPLETED' THEN 1 END)  AS completed_count,
    COUNT(CASE WHEN e.certified_flag = 'Y' THEN 1 END)             AS certified_count,
    ROUND(AVG(e.numeric_grade), 2)                                 AS avg_numeric_grade,
    ROUND(AVG(NVL(em.total_events, 0)), 2)                         AS avg_total_events,
    ROUND(AVG(NVL(em.active_days, 0)), 2)                          AS avg_active_days
FROM courses c
LEFT JOIN enrollments e
    ON e.course_id = c.course_id
LEFT JOIN engagement_metrics em
    ON em.enrollment_id = e.enrollment_id
GROUP BY
    c.course_id,
    c.course_code,
    c.institution_code,
    c.term_label,
    c.seat_limit;

-- 3. Protected view (WITH READ ONLY): exposes issued credentials safely without allowing direct DML mutations
CREATE OR REPLACE VIEW vw_verified_certificates_ro AS
SELECT
    cert.certificate_id,
    cert.certificate_code,
    cert.issued_date,
    cert.issued_by,
    l.external_user_code,
    c.course_code,
    c.institution_code,
    c.term_label,
    e.numeric_grade
FROM certificates cert
JOIN enrollments e
    ON e.enrollment_id = cert.enrollment_id
JOIN learners l
    ON l.learner_id = e.learner_id
JOIN courses c
    ON c.course_id = e.course_id
WITH READ ONLY;