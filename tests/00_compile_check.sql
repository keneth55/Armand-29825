-- ============================================================
-- File    : 00_compile_check.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Verification Script (Compilation & PDB Check)
-- Purpose : Proves current PDB/user context, compiles invalid
--           objects if needed, verifies all PL/SQL objects
--           are VALID, and confirms USER_ERRORS has zero rows.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER AS current_user,
       SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS checked_at
FROM   dual;

SELECT object_name,
       object_type,
       status,
       last_ddl_time
FROM   user_objects
WHERE  object_type IN ('PACKAGE', 'PACKAGE BODY', 'FUNCTION', 'PROCEDURE')
ORDER  BY object_type, object_name;

SELECT name,
       type,
       line,
       position,
       attribute,
       message_number,
       text
FROM   user_errors
ORDER  BY name, type, sequence;
