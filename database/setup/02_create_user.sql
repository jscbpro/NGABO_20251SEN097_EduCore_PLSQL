-- Name: Ngabo
-- Student ID: 20251SEN097
-- Group: C
-- Project Name: EduCore
-- Purpose: Ensure ngabo_admin exists inside c_20251sen097_ngabo_educore_db with DBA role

WHENEVER SQLERROR EXIT FAILURE

ALTER SESSION SET CONTAINER = c_20251sen097_ngabo_educore_db;

DECLARE
  v_cnt NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = 'NGABO_ADMIN';
  IF v_cnt = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER ngabo_admin IDENTIFIED BY ngabo';
  ELSE
    EXECUTE IMMEDIATE 'ALTER USER ngabo_admin IDENTIFIED BY ngabo ACCOUNT UNLOCK';
  END IF;
END;
/

GRANT DBA TO ngabo_admin;