-- ============================================================
-- File    : 06_fn_brand_revenue.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Function (LOOK UP / TOTAL)
-- Purpose : Returns the total of all sale prices of one brand.
--           The brand name is not case sensitive. A brand with no
--           sale returns 0.
-- Called  : from the manager's reports.
-- Errors  : -20006 when the brand does not exist.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_brand_revenue (
  p_brand_name  IN brand.brand_name%TYPE
) RETURN NUMBER
IS
  v_brand_id  brand.brand_id%TYPE;
  v_total     NUMBER;           -- a plain NUMBER: a total can be larger than one sale price
BEGIN
  -- The brand must exist
  SELECT brand_id
  INTO   v_brand_id
  FROM   brand
  WHERE  UPPER(brand_name) = UPPER(TRIM(p_brand_name));

  SELECT NVL(SUM(s.sale_price), 0)
  INTO   v_total
  FROM   sale  s
  JOIN   car   c ON c.car_id   = s.car_id
  JOIN   model m ON m.model_id = c.model_id
  WHERE  m.brand_id = v_brand_id;

  RETURN v_total;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20006,
      'Brand ' || p_brand_name || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099,
      'fn_brand_revenue: unexpected error: ' || SQLERRM);
END fn_brand_revenue;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'FN_BRAND_REVENUE';
