/*
  Project:    EduCore
  Student:    Ngabo
  Student ID: 20251SEN097
  Group:      C
  File:       database/dml/05_staging_load.sql
  Purpose:    Create raw staging table (all VARCHAR2 columns) and load raw data
*/

WHENEVER SQLERROR EXIT FAILURE ROLLBACK;

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE stg_educore_raw PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

CREATE TABLE stg_educore_raw (
    raw_row_id        VARCHAR2(50),
    course_id         VARCHAR2(200),
    userid_di         VARCHAR2(200),
    viewed            VARCHAR2(50),
    explored          VARCHAR2(50),
    certified         VARCHAR2(50),
    completed         VARCHAR2(50),
    final_cc_cname_di VARCHAR2(200),
    loe_di            VARCHAR2(200),
    yob               VARCHAR2(50),
    gender            VARCHAR2(50),
    grade             VARCHAR2(50),
    nevents           VARCHAR2(50),
    ndays_act         VARCHAR2(50),
    nplay_video       VARCHAR2(50),
    nchapters         VARCHAR2(50),
    nforum_posts      VARCHAR2(50),
    last_event_di     VARCHAR2(100),
    certificate_code  VARCHAR2(200),
    issued_date       VARCHAR2(100),
    issued_by         VARCHAR2(200)
) TABLESPACE educore_data;

-- Option A: Load via SQL Developer Import Data wizard or SQL*Loader into STG_EDUCORE_RAW.
-- Option B: Sample bulk load (150 rows) so you can run/test the full pipeline immediately
-- if your CSV is being loaded separately or as a supplement.
INSERT INTO stg_educore_raw (
    raw_row_id, course_id, userid_di, viewed, explored, certified, completed,
    final_cc_cname_di, loe_di, yob, gender, grade, nevents, ndays_act,
    nplay_video, nchapters, nforum_posts, last_event_di, certificate_code,
    issued_date, issued_by
)
SELECT
    TO_CHAR(LEVEL) AS raw_row_id,
    CASE MOD(LEVEL, 5)
        WHEN 0 THEN '  HarvardX/CS50x/2012_Fall  '
        WHEN 1 THEN 'HarvardX/CS50x/2012_Fall'
        WHEN 2 THEN 'MITx/6.00x/2012_Fall'
        WHEN 3 THEN 'HarvardX/ER22x/2013_Spring'
        ELSE 'MITx/8.02x/2013_Spring'
    END AS course_id,
    'MH' || LPAD(TO_CHAR(MOD(LEVEL - 1, 75) + 1), 6, '0') AS userid_di,
    CASE WHEN MOD(LEVEL, 2) = 0 THEN '1' ELSE '0' END AS viewed,
    CASE WHEN MOD(LEVEL, 3) = 0 THEN '1' ELSE '0' END AS explored,
    CASE WHEN MOD(LEVEL, 5) = 0 THEN '1' ELSE '0' END AS certified,
    CASE WHEN MOD(LEVEL, 4) = 0 THEN '1' ELSE '0' END AS completed,
    CASE MOD(LEVEL, 6)
        WHEN 0 THEN '  Rwanda  '
        WHEN 1 THEN 'United States'
        WHEN 2 THEN 'United Kingdom'
        WHEN 3 THEN 'India'
        WHEN 4 THEN 'Kenya'
        ELSE 'Germany'
    END AS final_cc_cname_di,
    CASE MOD(LEVEL, 4)
        WHEN 0 THEN 'Bachelor''s'
        WHEN 1 THEN 'Master''s'
        WHEN 2 THEN 'Secondary'
        ELSE 'Doctorate'
    END AS loe_di,
    CASE
        WHEN MOD(LEVEL, 25) = 0 THEN 'INVALID_YEAR'
        ELSE TO_CHAR(1980 + MOD(LEVEL, 25))
    END AS yob,
    CASE MOD(LEVEL, 3)
        WHEN 0 THEN 'm'
        WHEN 1 THEN 'f'
        ELSE '  other  '
    END AS gender,
    CASE
        WHEN MOD(LEVEL, 5) = 0 THEN TO_CHAR(70 + MOD(LEVEL, 30))
        WHEN MOD(LEVEL, 4) = 0 THEN TO_CHAR(55 + MOD(LEVEL, 20))
        ELSE ''
    END AS grade,
    TO_CHAR(MOD(LEVEL * 17, 600)) AS nevents,
    TO_CHAR(MOD(LEVEL * 3, 45)) AS ndays_act,
    TO_CHAR(MOD(LEVEL * 7, 120)) AS nplay_video,
    TO_CHAR(MOD(LEVEL * 2, 20)) AS nchapters,
    TO_CHAR(MOD(LEVEL, 12)) AS nforum_posts,
    '2013-06-' || LPAD(TO_CHAR(MOD(LEVEL - 1, 28) + 1), 2, '0') AS last_event_di,
    CASE WHEN MOD(LEVEL, 5) = 0 THEN 'CERT-2013-' || LPAD(TO_CHAR(LEVEL), 5, '0') ELSE NULL END AS certificate_code,
    CASE WHEN MOD(LEVEL, 5) = 0 THEN '2013-07-01' ELSE NULL END AS issued_date,
    CASE WHEN MOD(LEVEL, 5) = 0 THEN 'Registrar_Auto' ELSE NULL END AS issued_by
FROM dual
CONNECT BY LEVEL <= 150;

COMMIT;

SELECT COUNT(*) AS raw_staging_rows FROM stg_educore_raw;