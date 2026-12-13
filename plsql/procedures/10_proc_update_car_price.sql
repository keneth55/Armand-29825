-- ============================================================
-- File    : 10_proc_update_car_price.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Procedure (UPDATE with IN OUT parameter)
-- Purpose : Updates an available car's price while blocking
--           changes larger than gc_max_price_change_pct.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE proc_update_car_price (
  p_car_id  IN     car.car_id%TYPE,
  p_price   IN OUT car.price%TYPE
)
IS
  v_old_price   car.price%TYPE;
  v_status      car.status%TYPE;
  v_pct_change  NUMBER;
BEGIN
  SAVEPOINT sp_update_car_price;

  IF p_price IS NULL OR p_price <= 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'The price must be above zero.');
  END IF;

  SELECT price, status
  INTO   v_old_price, v_status
  FROM   car
  WHERE  car_id = p_car_id
  FOR UPDATE;

  IF v_status <> pkg_car_sales.gc_status_available THEN
    RAISE_APPLICATION_ERROR(-20002,
      'Car ' || p_car_id || ' is already sold and its price cannot change.');
  END IF;

  v_pct_change := ABS(p_price - v_old_price) / v_old_price * 100;

  IF v_pct_change > pkg_car_sales.gc_max_price_change_pct THEN
    RAISE_APPLICATION_ERROR(-20003,
      'Price change of ' || ROUND(v_pct_change, 1) ||
      '% exceeds the allowed limit of ' ||
      pkg_car_sales.gc_max_price_change_pct || '%.');
  END IF;

  UPDATE car
  SET    price = ROUND(p_price, 2)
  WHERE  car_id = p_car_id
  RETURNING price INTO p_price;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_update_car_price;
    RAISE_APPLICATION_ERROR(-20001,
      'Car ' || p_car_id || ' does not exist.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_update_car_price;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_update_car_price: unexpected error: ' || SQLERRM);
END proc_update_car_price;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PROC_UPDATE_CAR_PRICE';
