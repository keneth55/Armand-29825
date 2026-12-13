-- ============================================================
-- File    : 05_audit_queries.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Audit log queries for Phase VI deliverables (queries/)
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

-- 1. All audit entries ordered most recent first
SELECT audit_id,
       db_user,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS.FF3') AS event_time,
       table_name,
       operation,
       result_status,
       reason_msg
FROM   audit_log
ORDER  BY audit_id DESC;

-- 2. Summary of ALLOWED vs DENIED attempts by user, table, and operation
SELECT db_user,
       table_name,
       operation,
       result_status,
       COUNT(*) AS total_attempts
FROM   audit_log
GROUP  BY db_user, table_name, operation, result_status
ORDER  BY db_user, table_name, operation, result_status;

-- 3. Denied attempts only (for security & compliance review)
SELECT audit_id,
       db_user,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS') AS event_time,
       table_name,
       operation,
       reason_msg
FROM   audit_log
WHERE  result_status = 'DENIED'
ORDER  BY audit_id DESC;
