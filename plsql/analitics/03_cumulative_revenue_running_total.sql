-- ============================================================
-- File    : 03_cumulative_revenue_running_total.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Window Function Query 3 (SUM() OVER running total)
-- Business Question:
--   How much cumulative revenue has the dealership earned over
--   time as each individual sale closes?
-- Business Decision:
--   Enables leadership to track real-time progress toward
--   quarterly and annual sales targets.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT s.sale_id,
       s.sale_date,
       fn_car_description(s.car_id)                 AS car_description,
       s.sale_price,
       SUM(s.sale_price) OVER (
         ORDER BY s.sale_date, s.sale_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       )                                            AS running_total_revenue
FROM   sale s
ORDER BY s.sale_date, s.sale_id;
