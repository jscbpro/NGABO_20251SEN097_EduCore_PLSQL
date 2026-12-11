-- Name: Ngabo
-- Student ID: 20251SEN097
-- Group: C
-- Project Name: EduCore
-- Purpose: Create educore_data, educore_idx, and educore_temp tablespaces and configure ngabo_admin

WHENEVER SQLERROR EXIT FAILURE

ALTER SESSION SET CONTAINER = c_20251sen097_ngabo_educore_db;

CREATE TABLESPACE educore_data
  DATAFILE '/opt/oracle/oradata/XE/c_20251sen097_ngabo_educore_db/educore_data01.dbf'
  SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE educore_idx
  DATAFILE '/opt/oracle/oradata/XE/c_20251sen097_ngabo_educore_db/educore_idx01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE educore_temp
  TEMPFILE '/opt/oracle/oradata/XE/c_20251sen097_ngabo_educore_db/educore_temp01.dbf'
  SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER ngabo_admin
  DEFAULT TABLESPACE educore_data
  TEMPORARY TABLESPACE educore_temp
  QUOTA UNLIMITED ON educore_data
  QUOTA UNLIMITED ON educore_idx;