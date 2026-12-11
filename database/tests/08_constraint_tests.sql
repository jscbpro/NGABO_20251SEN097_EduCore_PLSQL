/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/tests/08_constraint_tests.sql
  Purpose:    Prove NOT NULL, UNIQUE, CHECK, and FOREIGN KEY constraints reject invalid data
*/

SET SERVEROUTPUT ON
SET ECHO ON
WHENEVER SQLERROR CONTINUE

-- Setup temporary parent test records
INSERT INTO learners (external_user_code, birth_year, gender, country_name, education_level)
VALUES ('TST_LRN_001', 1998, 'M', 'Rwanda', 'BSc');

INSERT INTO courses (course_code, institution_code, term_label, seat_limit)
VALUES ('TST_CRS_001', 'HarvardX', '2026_Term1', 100);

INSERT INTO courses (course_code, institution_code, term_label, seat_limit)
VALUES ('TST_CRS_002', 'MITx', '2026_Term1', 100);

COMMIT;

-- 1. NOT NULL violation (expect ORA-01400)
INSERT INTO learners (external_user_code, birth_year, gender)
VALUES (NULL, 1999, 'F');
ROLLBACK;

-- 2. UNIQUE violation (expect ORA-00001)
INSERT INTO learners (external_user_code, birth_year, gender)
VALUES ('TST_LRN_001', 1999, 'F');
ROLLBACK;

-- 3. CHECK violation: invalid enrollment_status (expect ORA-02290)
INSERT INTO enrollments (learner_id, course_id, enrollment_status, numeric_grade, certified_flag)
SELECT l.learner_id, c.course_id, 'INVALID_STATUS', 75, 'N'
FROM learners l, courses c
WHERE l.external_user_code = 'TST_LRN_001' AND c.course_code = 'TST_CRS_001';
ROLLBACK;

-- 4. CHECK violation: numeric_grade out of range 0..100 (expect ORA-02290)
INSERT INTO enrollments (learner_id, course_id, enrollment_status, numeric_grade, certified_flag)
SELECT l.learner_id, c.course_id, 'COMPLETED', 150, 'Y'
FROM learners l, courses c
WHERE l.external_user_code = 'TST_LRN_001' AND c.course_code = 'TST_CRS_001';
ROLLBACK;

-- 5. CHECK violation: self-prerequisite course_id = prerequisite_course_id (expect ORA-02290)
INSERT INTO course_prerequisites (course_id, prerequisite_course_id, min_required_grade)
SELECT c.course_id, c.course_id, 70
FROM courses c
WHERE c.course_code = 'TST_CRS_001';
ROLLBACK;

-- 6. FOREIGN KEY violation: non-existent learner_id (expect ORA-02291)
INSERT INTO enrollments (learner_id, course_id, enrollment_status, numeric_grade, certified_flag)
SELECT 999999999, c.course_id, 'ENROLLED', NULL, 'N'
FROM courses c
WHERE c.course_code = 'TST_CRS_001';
ROLLBACK;

-- Cleanup temporary test records
DELETE FROM courses WHERE course_code IN ('TST_CRS_001', 'TST_CRS_002');
DELETE FROM learners WHERE external_user_code = 'TST_LRN_001';
COMMIT;