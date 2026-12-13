-- ============================================================
-- File    : 05_fn_car_description.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Function (LOOK UP)
-- Purpose : Returns one readable text for a car, for example
--           "Ford Mustang GT 2020". It joins CAR, MODEL and BRAND.
-- Called  : from reports and screens.
-- Errors  : -20001 when the car does not exist.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_car_description (
  p_car_id  IN car.car_id%TYPE
) RETURN VARCHAR2
IS
  v_brand_name  brand.brand_name%TYPE;
  v_model_name  model.model_name%TYPE;
  v_model_year  car.model_year%TYPE;
BEGIN
  SELECT b.brand_name, m.model_name, c.model_year
  INTO   v_brand_name, v_model_name, v_model_year
  FROM   car c
  JOIN   model m ON m.model_id = c.model_id
  JOIN   brand b ON b.brand_id = m.brand_id
  WHERE  c.car_id = p_car_id;

  RETURN v_brand_name || ' ' || v_model_name || ' ' || v_model_year;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Car ' || p_car_id || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099,
      'fn_car_description: unexpected error: ' || SQLERRM);
END fn_car_description;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'FN_CAR_DESCRIPTION';
