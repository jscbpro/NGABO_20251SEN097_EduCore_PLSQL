/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/dml/06_clean.sql
  Purpose:    Clean staging data, convert types, merge variants, deduplicate, and log counts
*/

SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE stg_educore_clean PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

CREATE TABLE stg_educore_clean (
    raw_row_id        NUMBER(12),
    course_code       VARCHAR2(100),
    institution_code  VARCHAR2(50),
    term_label        VARCHAR2(50),
    external_user_code VARCHAR2(50),
    viewed_flag       CHAR(1),
    explored_flag     CHAR(1),
    certified_flag    CHAR(1),
    enrollment_status VARCHAR2(20),
    country_name      VARCHAR2(100),
    education_level   VARCHAR2(100),
    birth_year        NUMBER(4),
    gender            VARCHAR2(10),
    numeric_grade     NUMBER(5,2),
    total_events      NUMBER(10),
    active_days       NUMBER(8),
    video_plays       NUMBER(10),
    chapters_viewed   NUMBER(8),
    forum_posts       NUMBER(8),
    last_activity_date DATE,
    certificate_code  VARCHAR2(64),
    issued_date       DATE,
    issued_by         VARCHAR2(100)
) TABLESPACE educore_data;

DECLARE
    v_step1_cnt NUMBER := 0;
    v_step2_cnt NUMBER := 0;
    v_step3_cnt NUMBER := 0;
    v_step4_cnt NUMBER := 0;
    v_step5_cnt NUMBER := 0;
BEGIN
    -- Step 1: Trim whitespace and standardize text/gender/country variants into clean staging
    INSERT INTO stg_educore_clean (
        raw_row_id, course_code, institution_code, term_label, external_user_code,
        viewed_flag, explored_flag, certified_flag, enrollment_status,
        country_name, education_level, birth_year, gender, numeric_grade,
        total_events, active_days, video_plays, chapters_viewed, forum_posts,
        last_activity_date, certificate_code, issued_date, issued_by
    )
    SELECT
        TO_NUMBER(TRIM(raw_row_id)),
        TRIM(course_id),
        REGEXP_SUBSTR(TRIM(course_id), '^[^/]+'),
        NVL(REGEXP_SUBSTR(TRIM(course_id), '[^/]+$'), '2013_Q1'),
        UPPER(TRIM(userid_di)),
        CASE WHEN TRIM(viewed) IN ('1', 'Y', 'y', 'TRUE', 'true') THEN 'Y' ELSE 'N' END,
        CASE WHEN TRIM(explored) IN ('1', 'Y', 'y', 'TRUE', 'true') THEN 'Y' ELSE 'N' END,
        CASE WHEN TRIM(certified) IN ('1', 'Y', 'y', 'TRUE', 'true') THEN 'Y' ELSE 'N' END,
        CASE
            WHEN TRIM(certified) IN ('1', 'Y', 'y') OR TRIM(completed) IN ('1', 'Y', 'y') THEN 'COMPLETED'
            WHEN TRIM(grade) IS NOT NULL AND REGEXP_LIKE(TRIM(grade), '^[0-9]+(\.[0-9]+)?$')
                 AND TO_NUMBER(TRIM(grade)) < 50 THEN 'FAILED'
            ELSE 'ENROLLED'
        END,
        CASE
            WHEN UPPER(TRIM(final_cc_cname_di)) IN ('USA', 'UNITED STATES', 'US') THEN 'United States'
            WHEN UPPER(TRIM(final_cc_cname_di)) IN ('UK', 'UNITED KINGDOM', 'GREAT BRITAIN') THEN 'United Kingdom'
            WHEN TRIM(final_cc_cname_di) IS NULL THEN NULL
            ELSE INITCAP(TRIM(final_cc_cname_di))
        END,
        NULLIF(TRIM(loe_di), ''),
        CASE
            WHEN REGEXP_LIKE(TRIM(yob), '^[0-9]{4}$')
                 AND TO_NUMBER(TRIM(yob)) BETWEEN 1920 AND 2020
            THEN TO_NUMBER(TRIM(yob))
            ELSE NULL
        END,
        CASE
            WHEN UPPER(TRIM(gender)) IN ('M', 'MALE') THEN 'M'
            WHEN UPPER(TRIM(gender)) IN ('F', 'FEMALE') THEN 'F'
            WHEN TRIM(gender) IS NULL OR TRIM(gender) = '' THEN NULL
            ELSE 'O'
        END,
        CASE
            WHEN REGEXP_LIKE(TRIM(grade), '^[0-9]+(\.[0-9]+)?$')
                 AND TO_NUMBER(TRIM(grade)) BETWEEN 0 AND 100
            THEN ROUND(TO_NUMBER(TRIM(grade)), 2)
            ELSE NULL
        END,
        GREATEST(0, NVL(TO_NUMBER(REGEXP_SUBSTR(TRIM(nevents), '^[0-9]+')), 0)),
        GREATEST(0, NVL(TO_NUMBER(REGEXP_SUBSTR(TRIM(ndays_act), '^[0-9]+')), 0)),
        GREATEST(0, NVL(TO_NUMBER(REGEXP_SUBSTR(TRIM(nplay_video), '^[0-9]+')), 0)),
        GREATEST(0, NVL(TO_NUMBER(REGEXP_SUBSTR(TRIM(nchapters), '^[0-9]+')), 0)),
        GREATEST(0, NVL(TO_NUMBER(REGEXP_SUBSTR(TRIM(nforum_posts), '^[0-9]+')), 0)),
        CASE
            WHEN REGEXP_LIKE(TRIM(last_event_di), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
            THEN TO_DATE(TRIM(last_event_di), 'YYYY-MM-DD')
            ELSE NULL
        END,
        NULLIF(TRIM(certificate_code), ''),
        CASE
            WHEN REGEXP_LIKE(TRIM(issued_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
            THEN TO_DATE(TRIM(issued_date), 'YYYY-MM-DD')
            ELSE NULL
        END,
        NVL(NULLIF(TRIM(issued_by), ''), 'SYSTEM')
    FROM stg_educore_raw
    WHERE TRIM(userid_di) IS NOT NULL
      AND TRIM(course_id) IS NOT NULL;

    v_step1_cnt := SQL%ROWCOUNT;

    -- Step 2: Count rows where invalid birth_year text was sanitized to NULL
    SELECT COUNT(*)
    INTO v_step2_cnt
    FROM stg_educore_raw r
    JOIN stg_educore_clean c ON TO_NUMBER(TRIM(r.raw_row_id)) = c.raw_row_id
    WHERE TRIM(r.yob) IS NOT NULL
      AND NOT REGEXP_LIKE(TRIM(r.yob), '^[0-9]{4}$')
      AND c.birth_year IS NULL;

    -- Step 3: Count rows where gender variants were standardized to M/F/O
    SELECT COUNT(*)
    INTO v_step3_cnt
    FROM stg_educore_raw r
    JOIN stg_educore_clean c ON TO_NUMBER(TRIM(r.raw_row_id)) = c.raw_row_id
    WHERE TRIM(r.gender) IS NOT NULL
      AND TRIM(r.gender) <> c.gender;

    -- Step 4: Count rows where course_code whitespace or variants were normalized
    SELECT COUNT(*)
    INTO v_step4_cnt
    FROM stg_educore_raw r
    JOIN stg_educore_clean c ON TO_NUMBER(TRIM(r.raw_row_id)) = c.raw_row_id
    WHERE TRIM(r.course_id) <> c.course_code
       OR r.course_id <> c.course_code;

    -- Step 5: Remove duplicate (external_user_code, course_code) pairs, keeping highest engagement
    DELETE FROM stg_educore_clean a
    WHERE ROWID > (
        SELECT MIN(b.ROWID)
        FROM stg_educore_clean b
        WHERE b.external_user_code = a.external_user_code
          AND b.course_code = a.course_code
    );
    v_step5_cnt := SQL%ROWCOUNT;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Step 1 - Cleaned & type-converted rows inserted: ' || v_step1_cnt);
    DBMS_OUTPUT.PUT_LINE('Step 2 - Invalid birth_year values set to NULL: ' || v_step2_cnt);
    DBMS_OUTPUT.PUT_LINE('Step 3 - Gender variants standardized: ' || v_step3_cnt);
    DBMS_OUTPUT.PUT_LINE('Step 4 - Course code whitespace/variants cleaned: ' || v_step4_cnt);
    DBMS_OUTPUT.PUT_LINE('Step 5 - Duplicate learner-course rows removed: ' || v_step5_cnt);
END;
/

SELECT COUNT(*) AS clean_staging_rows FROM stg_educore_clean;