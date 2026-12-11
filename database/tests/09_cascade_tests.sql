/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/tests/09_cascade_tests.sql
  Purpose:    Demonstrate ON DELETE CASCADE and NO ACTION referential behaviors
*/

SET SERVEROUTPUT ON
SET ECHO ON
WHENEVER SQLERROR CONTINUE

-- 1. Seed test records for CASCADE and NO ACTION checks
INSERT INTO learners (external_user_code, birth_year, gender, country_name, education_level)
VALUES ('CAS_LRN_001', 2001, 'F', 'Rwanda', 'MSc');

INSERT INTO courses (course_code, institution_code, term_label, seat_limit)
VALUES ('CAS_CRS_PARENT', 'HarvardX', '2026_Term1', 150);

INSERT INTO courses (course_code, institution_code, term_label, seat_limit)
VALUES ('CAS_CRS_CHILD', 'MITx', '2026_Term1', 150);

INSERT INTO course_prerequisites (course_id, prerequisite_course_id, min_required_grade)
SELECT cp.course_id, pr.course_id, 65
FROM courses cp, courses pr
WHERE cp.course_code = 'CAS_CRS_CHILD' AND pr.course_code = 'CAS_CRS_PARENT';

INSERT INTO enrollments (learner_id, course_id, enrollment_status, numeric_grade, certified_flag)
SELECT l.learner_id, c.course_id, 'ENROLLED', NULL, 'N'
FROM learners l, courses c
WHERE l.external_user_code = 'CAS_LRN_001' AND c.course_code = 'CAS_CRS_CHILD';

INSERT INTO engagement_metrics (enrollment_id, viewed_flag, explored_flag, total_events, active_days)
SELECT e.enrollment_id, 'Y', 'N', 12, 3
FROM enrollments e
JOIN learners l ON l.learner_id = e.learner_id
WHERE l.external_user_code = 'CAS_LRN_001';

COMMIT;

-- 2. Test NO ACTION: deleting learner with active enrollment fails (expect ORA-02292)
DELETE FROM learners WHERE external_user_code = 'CAS_LRN_001';
ROLLBACK;

-- 3. Test ON DELETE CASCADE: deleting course with prerequisite rule removes prerequisite row
SELECT COUNT(*) AS prereq_before FROM course_prerequisites cp
JOIN courses c ON c.course_id = cp.course_id
WHERE c.course_code = 'CAS_CRS_CHILD';

DELETE FROM courses WHERE course_code = 'CAS_CRS_CHILD';

SELECT COUNT(*) AS prereq_after FROM course_prerequisites cp
JOIN courses c ON c.course_id = cp.course_id
WHERE c.course_code = 'CAS_CRS_CHILD';

ROLLBACK;

-- 4. Test ON DELETE CASCADE: deleting enrollment removes child engagement_metrics row
SELECT COUNT(*) AS eng_before
FROM engagement_metrics em
JOIN enrollments e ON e.enrollment_id = em.enrollment_id
JOIN learners l ON l.learner_id = e.learner_id
WHERE l.external_user_code = 'CAS_LRN_001';

DELETE FROM enrollments
WHERE enrollment_id IN (
    SELECT e.enrollment_id
    FROM enrollments e
    JOIN learners l ON l.learner_id = e.learner_id
    WHERE l.external_user_code = 'CAS_LRN_001'
);

SELECT COUNT(*) AS eng_after
FROM engagement_metrics em
JOIN enrollments e ON e.enrollment_id = em.enrollment_id
JOIN learners l ON l.learner_id = e.learner_id
WHERE l.external_user_code = 'CAS_LRN_001';

ROLLBACK;

-- Cleanup test rows
DELETE FROM enrollments
WHERE learner_id IN (SELECT learner_id FROM learners WHERE external_user_code = 'CAS_LRN_001');
DELETE FROM courses WHERE course_code IN ('CAS_CRS_PARENT', 'CAS_CRS_CHILD');
DELETE FROM learners WHERE external_user_code = 'CAS_LRN_001';
COMMIT;