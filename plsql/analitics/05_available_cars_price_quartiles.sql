-- ============================================================
-- File    : 05_available_cars_price_quartiles.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Window Function Query 5 (NTILE(4))
-- Business Question:
--   Which price quartile (1 = lowest 25% to 4 = highest 25%)
--   does each Available car fall into across current inventory?
-- Business Decision:
--   Guides tiered financing packages, trade-in offers, and
--   promotional bundles tailored to each price segment.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT c.car_id,
       fn_car_description(c.car_id)       AS car_description,
       c.price,
       fn_price_category(c.price)         AS business_category,
       NTILE(4) OVER (
         ORDER BY c.price ASC, c.car_id ASC
       )                                  AS price_quartile
FROM   car c
WHERE  c.status = 'Available'
ORDER BY price_quartile, c.price;
