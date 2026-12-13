-- ============================================================
-- File    : 09_proc_record_sale.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Procedure (TRANSACTIONAL INSERT + UPDATE)
-- Purpose : Records a sale in SALE and updates the car status
--           in CAR to Sold using a SAVEPOINT.
-- Needs   : 01_pkg_car_sales_spec.sql, 03_fn_is_car_available.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE proc_record_sale (
  p_car_id      IN  sale.car_id%TYPE,
  p_buyer_id    IN  sale.buyer_id%TYPE,
  p_sale_price  IN  sale.sale_price%TYPE,
  p_sale_date   IN  sale.sale_date%TYPE DEFAULT SYSDATE,
  p_sale_id     OUT sale.sale_id%TYPE
)
IS
  v_buyer_check       buyer.buyer_id%TYPE;
  e_parent_not_found  EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_not_found, -2291);
BEGIN
  SAVEPOINT sp_record_sale;

  IF p_sale_price IS NULL OR p_sale_price <= 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'The price must be above zero.');
  END IF;

  IF fn_is_car_available(p_car_id) = 'N' THEN
    RAISE_APPLICATION_ERROR(-20002,
      'Car ' || p_car_id || ' is already sold.');
  END IF;

  BEGIN
    SELECT buyer_id
    INTO   v_buyer_check
    FROM   buyer
    WHERE  buyer_id = p_buyer_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20005,
        'Buyer ' || p_buyer_id || ' does not exist.');
  END;

  INSERT INTO sale (
    car_id,
    buyer_id,
    sale_date,
    sale_price
  ) VALUES (
    p_car_id,
    p_buyer_id,
    NVL(p_sale_date, SYSDATE),
    p_sale_price
  )
  RETURNING sale_id INTO p_sale_id;

  UPDATE car
  SET    status = pkg_car_sales.gc_status_sold
  WHERE  car_id = p_car_id;

  IF SQL%ROWCOUNT = 0 THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Car ' || p_car_id || ' does not exist.');
  END IF;

EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_record_sale;
    RAISE_APPLICATION_ERROR(-20002,
      'Car ' || p_car_id || ' already has a recorded sale.');
  WHEN e_parent_not_found THEN
    ROLLBACK TO sp_record_sale;
    RAISE_APPLICATION_ERROR(-20005,
      'Buyer ' || p_buyer_id || ' or car ' || p_car_id || ' does not exist.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_record_sale;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_record_sale: unexpected error: ' || SQLERRM);
END proc_record_sale;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PROC_RECORD_SALE';
