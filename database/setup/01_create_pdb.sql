-- Name: Ngabo
-- Student ID: 20251SEN097
-- Group: C
-- Project Name: EduCore
-- Purpose: Create/open PDB c_20251sen097_ngabo_educore_db and save its state

WHENEVER SQLERROR EXIT FAILURE

-- 1. Create the PDB
CREATE PLUGGABLE DATABASE c_20251sen097_ngabo_educore_db ADMIN USER ngabo_admin IDENTIFIED BY ngabo
FILE_NAME_CONVERT = ('/opt/oracle/oradata/XE/pdbseed/', '/opt/oracle/oradata/XE/c_20251sen097_ngabo_educore_db/');

-- 2. Open the PDB
ALTER PLUGGABLE DATABASE c_20251sen097_ngabo_educore_db OPEN;

-- 3. Save the open state so it persists after CDB restart
ALTER PLUGGABLE DATABASE c_20251sen097_ngabo_educore_db SAVE STATE;

COLUMN pdb_name FORMAT A30
SELECT pdb_name, status FROM cdb_pdbs WHERE pdb_name = UPPER('c_20251sen097_ngabo_educore_db');