-- ============================================================
-- File    : 07_sql_trace_and_tkprof_guide.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Two distinct transactions for SQL Trace + TKPROF comparison (trace/)
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

-- ============================================================
-- How to capture and format both trace files with TKPROF:
-- 1. Enable SQL trace in your session, run Transaction 1, disable trace.
-- 2. Enable SQL trace in your session, run Transaction 2, disable trace.
-- 3. Locate the generated .trc files on the DB server (or via V$DIAG_INFO).
-- 4. Run TKPROF on each trace file:
--      tkprof <trace_file_1.trc> tx1_single_lookup_tkprof.txt sys=no sort=prsela,exeela,fchela
--      tkprof <trace_file_2.trc> tx2_joined_analytics_tkprof.txt sys=no sort=prsela,exeela,fchela
-- ============================================================

-- Check trace directory / active trace file path
SELECT value AS user_dump_or_diag_info
FROM   v$diag_info
WHERE  name IN ('Default Trace File', 'Diag Trace');

-- --- TRANSACTION 1: Point lookup by primary/indexed key (low logical reads, minimal joins) ---
ALTER SESSION SET sql_trace = TRUE;

DECLARE
  v_desc  VARCHAR2(4000);
  v_id    car.car_id%TYPE;
BEGIN
  SELECT MIN(car_id) INTO v_id FROM car;
  IF v_id IS NOT NULL THEN
    v_desc := fn_car_description(v_id);
  END IF;
END;
/

ALTER SESSION SET sql_trace = FALSE;

-- --- TRANSACTION 2: Multi-table join + aggregation + window ranking (higher work/rows) ---
ALTER SESSION SET sql_trace = TRUE;

SELECT b.brand_name,
       COUNT(s.sale_id)          AS cars_sold,
       NVL(SUM(s.sale_price), 0) AS total_rev,
       RANK() OVER (ORDER BY NVL(SUM(s.sale_price), 0) DESC) AS rnk
FROM   brand b
LEFT JOIN model m ON m.brand_id = b.brand_id
LEFT JOIN car   c ON c.model_id = m.model_id
LEFT JOIN sale  s ON s.car_id   = c.car_id
GROUP  BY b.brand_name
ORDER  BY rnk, b.brand_name;

ALTER SESSION SET sql_trace = FALSE;
