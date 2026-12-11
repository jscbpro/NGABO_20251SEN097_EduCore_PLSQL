/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/dml/07_load_tables.sql
  Purpose:    Load cleaned staging rows into EduCore target tables (parents before children)
*/

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

-- 1. Parent table: LEARNERS
INSERT INTO learners (
    external_user_code,
    birth_year,
    gender,
    country_name,
    education_level
)
SELECT DISTINCT
    s.external_user_code,
    s.birth_year,
    s.gender,
    s.country_name,
    s.education_level
FROM stg_educore_clean s
WHERE NOT EXISTS (
    SELECT 1
    FROM learners l
    WHERE l.external_user_code = s.external_user_code
);

-- 2. Parent table: COURSES
INSERT INTO courses (
    course_code,
    institution_code,
    term_label,
    seat_limit
)
SELECT DISTINCT
    s.course_code,
    s.institution_code,
    s.term_label,
    500
FROM stg_educore_clean s
WHERE NOT EXISTS (
    SELECT 1
    FROM courses c
    WHERE c.course_code = s.course_code
);

-- 3. Child table: ENROLLMENTS (depends on LEARNERS and COURSES)
INSERT INTO enrollments (
    learner_id,
    course_id,
    enrollment_status,
    numeric_grade,
    certified_flag,
    last_activity_date
)
SELECT
    l.learner_id,
    c.course_id,
    s.enrollment_status,
    s.numeric_grade,
    s.certified_flag,
    s.last_activity_date
FROM stg_educore_clean s
JOIN learners l
    ON l.external_user_code = s.external_user_code
JOIN courses c
    ON c.course_code = s.course_code
WHERE NOT EXISTS (
    SELECT 1
    FROM enrollments e
    WHERE e.learner_id = l.learner_id
      AND e.course_id = c.course_id
);

-- 4. Child table: ENGAGEMENT_METRICS (depends on ENROLLMENTS)
INSERT INTO engagement_metrics (
    enrollment_id,
    viewed_flag,
    explored_flag,
    total_events,
    active_days,
    video_plays,
    chapters_viewed,
    forum_posts
)
SELECT
    e.enrollment_id,
    s.viewed_flag,
    s.explored_flag,
    s.total_events,
    s.active_days,
    s.video_plays,
    s.chapters_viewed,
    s.forum_posts
FROM stg_educore_clean s
JOIN learners l
    ON l.external_user_code = s.external_user_code
JOIN courses c
    ON c.course_code = s.course_code
JOIN enrollments e
    ON e.learner_id = l.learner_id
   AND e.course_id = c.course_id
WHERE NOT EXISTS (
    SELECT 1
    FROM engagement_metrics em
    WHERE em.enrollment_id = e.enrollment_id
);

-- 5. Child table: CERTIFICATES (depends on ENROLLMENTS; only for certified rows with a code)
INSERT INTO certificates (
    enrollment_id,
    certificate_code,
    issued_date,
    issued_by
)
SELECT
    e.enrollment_id,
    s.certificate_code,
    NVL(s.issued_date, TRUNC(SYSDATE)),
    s.issued_by
FROM stg_educore_clean s
JOIN learners l
    ON l.external_user_code = s.external_user_code
JOIN courses c
    ON c.course_code = s.course_code
JOIN enrollments e
    ON e.learner_id = l.learner_id
   AND e.course_id = c.course_id
WHERE s.certified_flag = 'Y'
  AND s.certificate_code IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM certificates cert
      WHERE cert.enrollment_id = e.enrollment_id
         OR cert.certificate_code = s.certificate_code
  );

COMMIT;

-- Summary comparison: raw staging vs cleaned staging vs loaded target tables
SELECT 'STG_EDUCORE_RAW' AS source_or_table, COUNT(*) AS total_rows FROM stg_educore_raw
UNION ALL
SELECT 'STG_EDUCORE_CLEAN', COUNT(*) FROM stg_educore_clean
UNION ALL
SELECT 'LEARNERS', COUNT(*) FROM learners
UNION ALL
SELECT 'COURSES', COUNT(*) FROM courses
UNION ALL
SELECT 'ENROLLMENTS', COUNT(*) FROM enrollments
UNION ALL
SELECT 'ENGAGEMENT_METRICS', COUNT(*) FROM engagement_metrics
UNION ALL
SELECT 'CERTIFICATES', COUNT(*) FROM certificates;