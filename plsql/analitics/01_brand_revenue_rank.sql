-- ============================================================
-- File    : 01_brand_revenue_rank.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Window Function Query 1 (RANK)
-- Business Question:
--   Which car brands generate the highest total sales revenue,
--   and how do all brands rank against one another?
-- Business Decision:
--   Helps management prioritize inventory sourcing and marketing
--   budget toward top-performing brands while reviewing slow movers.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT b.brand_name,
       COUNT(s.sale_id)                          AS cars_sold,
       NVL(SUM(s.sale_price), 0)                 AS total_revenue,
       ROUND(NVL(AVG(s.sale_price), 0), 2)       AS avg_sale_price,
       RANK() OVER (
         ORDER BY NVL(SUM(s.sale_price), 0) DESC
       )                                         AS revenue_rank
FROM   brand b
LEFT JOIN model m ON m.brand_id = b.brand_id
LEFT JOIN car   c ON c.model_id = m.model_id
LEFT JOIN sale  s ON s.car_id   = c.car_id
GROUP BY b.brand_name
ORDER BY revenue_rank, b.brand_name;
