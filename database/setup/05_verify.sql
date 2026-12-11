-- Name: Ngabo
-- Student ID: 20251SEN097
-- Group: C
-- Project Name: EduCore
-- Purpose: Verify PDB status, ngabo_admin tablespaces, tablespace sizing/autoextend, and archive log mode

WHENEVER SQLERROR EXIT FAILURE

SET LINESIZE 140
SET PAGESIZE 100

ALTER SESSION SET CONTAINER = CDB$ROOT;
COLUMN pdb_name FORMAT A35
COLUMN status FORMAT A12
SELECT pdb_name, status
FROM cdb_pdbs
WHERE pdb_name = 'C_20251SEN097_NGABO_EDUCORE_DB';

SELECT log_mode FROM v$database;

ALTER SESSION SET CONTAINER = c_20251sen097_ngabo_educore_db;
COLUMN username FORMAT A20
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'NGABO_ADMIN';

COLUMN tablespace_name FORMAT A18
COLUMN autoextensible FORMAT A14
SELECT tablespace_name,
       ROUND(SUM(bytes) / 1024 / 1024, 2) AS size_mb,
       MAX(autoextensible) AS autoextensible,
       ROUND(MAX(maxbytes) / 1024 / 1024, 2) AS maxsize_mb
FROM (
  SELECT tablespace_name, bytes, autoextensible, maxbytes FROM dba_data_files
  UNION ALL
  SELECT tablespace_name, bytes, autoextensible, maxbytes FROM dba_temp_files
)
WHERE tablespace_name IN ('EDUCORE_DATA', 'EDUCORE_IDX', 'EDUCORE_TEMP')
GROUP BY tablespace_name
ORDER BY tablespace_name;