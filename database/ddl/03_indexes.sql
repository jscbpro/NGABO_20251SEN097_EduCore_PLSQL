/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/ddl/03_indexes.sql
  Purpose:    Create FK, filter/sort, composite, and function-based indexes in EDUCORE_IDX
*/

WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

-- Foreign key & lookup indexes (idx_<table>_<column>)
-- Justification: Speeds up joins and prevents full child-table scans/locks on parent deletes.
CREATE INDEX idx_course_prereq_prereq_id
    ON course_prerequisites (prerequisite_course_id)
    TABLESPACE educore_idx;

-- Justification: Speeds up enrollment lookups and protects parent learner deletes from full scans.
CREATE INDEX idx_enrollments_learner_id
    ON enrollments (learner_id)
    TABLESPACE educore_idx;

-- Justification: Speeds up course enrollment joins and protects parent course deletes from full scans.
CREATE INDEX idx_enrollments_course_id
    ON enrollments (course_id)
    TABLESPACE educore_idx;

-- Filter, sort, composite, and function-based indexes
-- Justification: Accelerates filtering and grouping of enrollments by academic status.
CREATE INDEX idx_enrollments_status
    ON enrollments (enrollment_status)
    TABLESPACE educore_idx;

-- Justification: Accelerates chronological queries and ordering by recent learner activity.
CREATE INDEX idx_enrollments_last_activity
    ON enrollments (last_activity_date)
    TABLESPACE educore_idx;

-- Justification: Composite index supporting course-level status filtering and grade sorting/reporting.
CREATE INDEX idx_enrollments_course_status_grade
    ON enrollments (course_id, enrollment_status, numeric_grade)
    TABLESPACE educore_idx;

-- Justification: Supports fast queries filtering learners by country and academic term/cohort reporting.
CREATE INDEX idx_learners_country_name
    ON learners (country_name)
    TABLESPACE educore_idx;

-- Justification: Function-based index enabling case-insensitive searches on course_code.
CREATE INDEX idx_courses_upper_course_code
    ON courses (UPPER(course_code))
    TABLESPACE educore_idx;

-- Justification: Accelerates chronological lookups of recent audit log entries.
CREATE INDEX idx_audit_log_changed_at
    ON audit_log (changed_at)
    TABLESPACE educore_idx;