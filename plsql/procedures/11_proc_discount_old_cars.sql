-- ============================================================
-- File    : 11_proc_discount_old_cars.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Procedure (EXPLICIT CURSOR + BULK COLLECT + FORALL)
-- Purpose : Discounts old Available cars in batches of
--           gc_bulk_limit and returns how many were updated.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE proc_discount_old_cars (
  p_discount_pct   IN  NUMBER DEFAULT pkg_car_sales.gc_old_car_discount_pct,
  p_updated_count  OUT PLS_INTEGER
)
IS
  v_cutoff_year  car.model_year%TYPE :=
    EXTRACT(YEAR FROM SYSDATE) - pkg_car_sales.gc_old_car_years;

  CURSOR c_old_cars IS
    SELECT car_id, price
    FROM   car
    WHERE  status = pkg_car_sales.gc_status_available
      AND  model_year <= v_cutoff_year
    FOR UPDATE OF price;

  TYPE t_car_id_list IS TABLE OF car.car_id%TYPE;
  TYPE t_price_list  IS TABLE OF car.price%TYPE;

  v_car_ids  t_car_id_list;
  v_prices   t_price_list;
BEGIN
  SAVEPOINT sp_discount_old_cars;
  p_updated_count := 0;

  IF p_discount_pct IS NULL
     OR p_discount_pct <= 0
     OR p_discount_pct > pkg_car_sales.gc_max_price_change_pct THEN
    RAISE_APPLICATION_ERROR(-20003,
      'Discount percent must be between 1 and ' ||
      pkg_car_sales.gc_max_price_change_pct || '.');
  END IF;

  OPEN c_old_cars;
  LOOP
    FETCH c_old_cars
    BULK COLLECT INTO v_car_ids, v_prices
    LIMIT pkg_car_sales.gc_bulk_limit;

    EXIT WHEN v_car_ids.COUNT = 0;

    FOR i IN 1 .. v_car_ids.COUNT LOOP
      v_prices(i) := ROUND(v_prices(i) * (1 - p_discount_pct / 100), 2);
    END LOOP;

    FORALL i IN 1 .. v_car_ids.COUNT
      UPDATE car
      SET    price = v_prices(i)
      WHERE  car_id = v_car_ids(i);

    p_updated_count := p_updated_count + SQL%ROWCOUNT;
  END LOOP;
  CLOSE c_old_cars;

EXCEPTION
  WHEN OTHERS THEN
    IF c_old_cars%ISOPEN THEN
      CLOSE c_old_cars;
    END IF;
    ROLLBACK TO sp_discount_old_cars;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_discount_old_cars: unexpected error: ' || SQLERRM);
END proc_discount_old_cars;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PROC_DISCOUNT_OLD_CARS';
