-- Name: Ngabo
-- Student ID: 20251SEN097
-- Group: C
-- Project Name: EduCore
-- Purpose: Display current CDB archive log mode and explain CDB vs. PDB scope

WHENEVER SQLERROR EXIT FAILURE

-- Archive logging protects the shared redo log stream and recovery across all
-- datafiles in the entire Container Database (CDB), not an individual PDB.
-- Because all PDBs share the CDB instance's redo logs and control file, enabling
-- ARCHIVELOG mode requires SYSDBA privileges and a full CDB shutdown/mount/open
-- cycle rather than altering a single PDB.

ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT log_mode FROM v$database;

-- Local installation only (do NOT run on shared lab server):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;