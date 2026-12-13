-- ============================================================
-- File    : 02_fn_price_category.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Function (CALCULATE)
-- Purpose : Returns the price category of a price:
--             below gc_cheap_limit      -> Cheap
--             below gc_expensive_limit  -> Medium
--             otherwise                 -> Expensive
--           The category is not stored in CAR (it would break 3NF),
--           so this function calculates it.
-- Called  : from queries, from pkg_car_sales.category_of and
--           from the reports.
-- Errors  : -20003 when the price is empty or not above zero.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_price_category (
  p_price  IN car.price%TYPE
) RETURN VARCHAR2
IS
BEGIN
  IF p_price IS NULL OR p_price <= 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'The price must be above zero.');
  END IF;

  IF p_price < pkg_car_sales.gc_cheap_limit THEN
    RETURN pkg_car_sales.gc_category_cheap;
  ELSIF p_price < pkg_car_sales.gc_expensive_limit THEN
    RETURN pkg_car_sales.gc_category_medium;
  ELSE
    RETURN pkg_car_sales.gc_category_expensive;
  END IF;

EXCEPTION
  WHEN pkg_car_sales.e_invalid_price THEN
    RAISE;                                   -- keep the clear message
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099,
      'fn_price_category: unexpected error: ' || SQLERRM);
END fn_price_category;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'FN_PRICE_CATEGORY';
