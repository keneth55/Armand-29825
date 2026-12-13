-- ============================================================
-- File    : 04_top3_expensive_per_brand.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Window Function Query 4 (ROW_NUMBER + PARTITION BY)
-- Business Question:
--   Which are the top 3 most expensive Available cars within
--   each brand?
-- Business Decision:
--   Identifies flagship vehicles to feature on the dealership
--   homepage and lets managers audit high-ticket asking prices.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

WITH ranked_inventory AS (
  SELECT b.brand_name,
         c.car_id,
         fn_car_description(c.car_id) AS car_description,
         c.mileage,
         c.price,
         ROW_NUMBER() OVER (
           PARTITION BY b.brand_id
           ORDER BY c.price DESC, c.car_id ASC
         )                            AS brand_price_rank
  FROM   car   c
  JOIN   model m ON m.model_id = c.model_id
  JOIN   brand b ON b.brand_id = m.brand_id
  WHERE  c.status = 'Available'
)
SELECT brand_name,
       brand_price_rank,
       car_id,
       car_description,
       mileage,
       price
FROM   ranked_inventory
WHERE  brand_price_rank <= 3
ORDER BY brand_name, brand_price_rank;
