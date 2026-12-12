-- ============================================================
-- File    : index_plan_comparison.sql  (folder: queries/)
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Show the execution plan of ONE query before and after
--           the composite index idx_car_status_price.
--           The index is made INVISIBLE to show the plan "before",
--           then VISIBLE again to show the plan "after". Nothing
--           is dropped and no data changes.
-- Query   : How many available cars cost between 100,000 and
--           150,000, and what is their average price?
-- Run     : Run Script. Read the plan in the result tabs.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- Statistics help the optimizer choose a good plan
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CAR', CASCADE => TRUE);
END;
/

-- ------------------------------------------------------------
-- BEFORE: the index is invisible, so Oracle cannot use it
-- ------------------------------------------------------------
PROMPT === BEFORE: index made invisible ===

ALTER INDEX idx_car_status_price INVISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'plan_before' FOR
SELECT COUNT(*) AS cars, ROUND(AVG(price), 2) AS avg_price
FROM   car
WHERE  status = 'Available'
  AND  price BETWEEN 100000 AND 150000;

PROMPT === PLAN BEFORE (expected: TABLE ACCESS FULL on CAR) ===

SELECT plan_table_output
FROM   TABLE(DBMS_XPLAN.DISPLAY(NULL, 'plan_before', 'TYPICAL'));

-- ------------------------------------------------------------
-- AFTER: the index is visible again, so Oracle can use it
-- ------------------------------------------------------------
PROMPT === AFTER: index made visible ===

ALTER INDEX idx_car_status_price VISIBLE;

EXPLAIN PLAN SET STATEMENT_ID = 'plan_after' FOR
SELECT COUNT(*) AS cars, ROUND(AVG(price), 2) AS avg_price
FROM   car
WHERE  status = 'Available'
  AND  price BETWEEN 100000 AND 150000;

PROMPT === PLAN AFTER (expected: INDEX RANGE SCAN on IDX_CAR_STATUS_PRICE) ===

SELECT plan_table_output
FROM   TABLE(DBMS_XPLAN.DISPLAY(NULL, 'plan_after', 'TYPICAL'));

-- ------------------------------------------------------------
-- The query result is the same in both cases
-- ------------------------------------------------------------
PROMPT === The query result ===

SELECT COUNT(*) AS cars, ROUND(AVG(price), 2) AS avg_price
FROM   car
WHERE  status = 'Available'
  AND  price BETWEEN 100000 AND 150000;

-- The index must be visible at the end
PROMPT === The index is VISIBLE again ===

SELECT index_name, visibility
FROM   user_indexes
WHERE  index_name = 'IDX_CAR_STATUS_PRICE';
