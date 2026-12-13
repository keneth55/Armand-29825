-- ============================================================
-- File    : 03_fn_is_car_available.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Function (VALIDATE)
-- Purpose : Returns 'Y' when the car exists and its status is
--           Available, and 'N' when it is already Sold.
--           It stops a double sale.
-- Called  : from proc_record_sale, before a sale is saved.
-- Errors  : -20001 when the car does not exist.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_is_car_available (
  p_car_id  IN car.car_id%TYPE
) RETURN VARCHAR2
IS
  v_status  car.status%TYPE;
BEGIN
  SELECT status
  INTO   v_status
  FROM   car
  WHERE  car_id = p_car_id;

  IF v_status = pkg_car_sales.gc_status_available THEN
    RETURN 'Y';
  ELSE
    RETURN 'N';
  END IF;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Car ' || p_car_id || ' does not exist.');
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099,
      'fn_is_car_available: unexpected error: ' || SQLERRM);
END fn_is_car_available;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'FN_IS_CAR_AVAILABLE';
