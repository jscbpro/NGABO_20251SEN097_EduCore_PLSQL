/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/ddl/02_constraints.sql
  Purpose:    Add and validate named FK, UNIQUE, and CHECK constraints for EduCore tables
*/

WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

-- ============================================================================
-- FOREIGN KEY CONSTRAINTS (fk_<child>_<parent>)
-- ============================================================================

ALTER TABLE course_prerequisites
    ADD CONSTRAINT fk_course_prereq_course
    FOREIGN KEY (course_id)
    REFERENCES courses (course_id)
    ON DELETE CASCADE
    ENABLE VALIDATE;

ALTER TABLE course_prerequisites
    ADD CONSTRAINT fk_course_prereq_prereq
    FOREIGN KEY (prerequisite_course_id)
    REFERENCES courses (course_id)
    ENABLE VALIDATE; -- NO ACTION (default in Oracle)

ALTER TABLE enrollments
    ADD CONSTRAINT fk_enrollments_learner
    FOREIGN KEY (learner_id)
    REFERENCES learners (learner_id)
    ENABLE VALIDATE; -- NO ACTION (default in Oracle)

ALTER TABLE enrollments
    ADD CONSTRAINT fk_enrollments_course
    FOREIGN KEY (course_id)
    REFERENCES courses (course_id)
    ENABLE VALIDATE; -- NO ACTION (default in Oracle)

ALTER TABLE engagement_metrics
    ADD CONSTRAINT fk_engagement_enrollment
    FOREIGN KEY (enrollment_id)
    REFERENCES enrollments (enrollment_id)
    ON DELETE CASCADE
    ENABLE VALIDATE;

ALTER TABLE certificates
    ADD CONSTRAINT fk_certificates_enrollment
    FOREIGN KEY (enrollment_id)
    REFERENCES enrollments (enrollment_id)
    ENABLE VALIDATE; -- NO ACTION (default in Oracle)

-- ============================================================================
-- UNIQUE CONSTRAINTS (uq_<table>_<column>)
-- ============================================================================

ALTER TABLE learners
    ADD CONSTRAINT uq_learners_external_user_code
    UNIQUE (external_user_code)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

ALTER TABLE courses
    ADD CONSTRAINT uq_courses_course_code
    UNIQUE (course_code)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

ALTER TABLE enrollments
    ADD CONSTRAINT uq_enrollments_learner_course
    UNIQUE (learner_id, course_id)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

ALTER TABLE engagement_metrics
    ADD CONSTRAINT uq_engagement_enrollment_id
    UNIQUE (enrollment_id)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

ALTER TABLE certificates
    ADD CONSTRAINT uq_certificates_enrollment_id
    UNIQUE (enrollment_id)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

ALTER TABLE certificates
    ADD CONSTRAINT uq_certificates_certificate_code
    UNIQUE (certificate_code)
    USING INDEX TABLESPACE educore_idx
    ENABLE VALIDATE;

-- ============================================================================
-- CHECK CONSTRAINTS (ck_<table>_<column>)
-- ============================================================================

ALTER TABLE learners
    ADD CONSTRAINT ck_learners_birth_year
    CHECK (birth_year IS NULL OR (birth_year BETWEEN 1920 AND 2020))
    ENABLE VALIDATE;

ALTER TABLE learners
    ADD CONSTRAINT ck_learners_gender
    CHECK (gender IS NULL OR gender IN ('M', 'F', 'O'))
    ENABLE VALIDATE;

ALTER TABLE courses
    ADD CONSTRAINT ck_courses_seat_limit
    CHECK (seat_limit > 0)
    ENABLE VALIDATE;

ALTER TABLE course_prerequisites
    ADD CONSTRAINT ck_course_prereq_grade
    CHECK (min_required_grade BETWEEN 0 AND 100)
    ENABLE VALIDATE;

ALTER TABLE course_prerequisites
    ADD CONSTRAINT ck_course_prereq_not_self
    CHECK (course_id <> prerequisite_course_id)
    ENABLE VALIDATE;

ALTER TABLE enrollments
    ADD CONSTRAINT ck_enrollments_status
    CHECK (enrollment_status IN ('ENROLLED', 'WITHDRAWN', 'COMPLETED', 'FAILED'))
    ENABLE VALIDATE;

ALTER TABLE enrollments
    ADD CONSTRAINT ck_enrollments_numeric_grade
    CHECK (numeric_grade IS NULL OR (numeric_grade BETWEEN 0 AND 100))
    ENABLE VALIDATE;

ALTER TABLE enrollments
    ADD CONSTRAINT ck_enrollments_certified_flag
    CHECK (certified_flag IN ('Y', 'N'))
    ENABLE VALIDATE;

ALTER TABLE engagement_metrics
    ADD CONSTRAINT ck_engagement_viewed_flag
    CHECK (viewed_flag IN ('Y', 'N'))
    ENABLE VALIDATE;

ALTER TABLE engagement_metrics
    ADD CONSTRAINT ck_engagement_explored_flag
    CHECK (explored_flag IN ('Y', 'N'))
    ENABLE VALIDATE;

ALTER TABLE engagement_metrics
    ADD CONSTRAINT ck_engagement_non_neg_counts
    CHECK (
        total_events >= 0
        AND active_days >= 0
        AND video_plays >= 0
        AND chapters_viewed >= 0
        AND forum_posts >= 0
    )
    ENABLE VALIDATE;

ALTER TABLE audit_log
    ADD CONSTRAINT ck_audit_log_operation_type
    CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'))
    ENABLE VALIDATE;