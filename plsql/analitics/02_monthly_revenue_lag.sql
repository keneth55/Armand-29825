-- ============================================================
-- File    : 02_monthly_revenue_lag.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Window Function Query 2 (LAG)
-- Business Question:
--   Is monthly sales revenue rising or falling compared to the
--   previous month, and by what dollar amount and percentage?
-- Business Decision:
--   Allows the dealer to trigger promotional discounts or ad
--   campaigns immediately after a month-over-month revenue drop.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

WITH monthly_sales AS (
  SELECT TO_CHAR(TRUNC(sale_date, 'MM'), 'YYYY-MM') AS sale_month,
         COUNT(sale_id)                             AS units_sold,
         SUM(sale_price)                            AS monthly_revenue
  FROM   sale
  GROUP BY TRUNC(sale_date, 'MM')
)
SELECT sale_month,
       units_sold,
       monthly_revenue,
       LAG(monthly_revenue) OVER (
         ORDER BY sale_month
       )                                            AS prev_month_revenue,
       monthly_revenue - LAG(monthly_revenue) OVER (
         ORDER BY sale_month
       )                                            AS revenue_diff,
       ROUND(
         (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY sale_month))
         / NULLIF(LAG(monthly_revenue) OVER (ORDER BY sale_month), 0) * 100,
         2
       )                                            AS pct_change
FROM   monthly_sales
ORDER BY sale_month;
