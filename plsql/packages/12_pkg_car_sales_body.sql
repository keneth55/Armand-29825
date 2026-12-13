-- ============================================================
-- File    : 12_pkg_car_sales_body.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Package Body
-- Purpose : Implements pkg_car_sales public subprograms with
--           COMMIT / ROLLBACK control and a private helper.
-- Needs   : 01 through 11 compiled and VALID
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PACKAGE BODY pkg_car_sales
IS
  PROCEDURE priv_assert_positive (
    p_value  IN NUMBER,
    p_label  IN VARCHAR2
  )
  IS
  BEGIN
    IF p_value IS NULL OR p_value <= 0 THEN
      RAISE_APPLICATION_ERROR(-20003, p_label || ' must be above zero.');
    END IF;
  END priv_assert_positive;

  FUNCTION category_of (
    p_car_id  IN car.car_id%TYPE
  ) RETURN VARCHAR2
  IS
    v_price  car.price%TYPE;
  BEGIN
    SELECT price
    INTO   v_price
    FROM   car
    WHERE  car_id = p_car_id;

    RETURN fn_price_category(v_price);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20001, 'Car ' || p_car_id || ' does not exist.');
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        RAISE;
      END IF;
      RAISE_APPLICATION_ERROR(-20099,
        'pkg_car_sales.category_of: unexpected error: ' || SQLERRM);
  END category_of;

  PROCEDURE sell_car (
    p_car_id      IN  car.car_id%TYPE,
    p_buyer_id    IN  buyer.buyer_id%TYPE,
    p_sale_price  IN  sale.sale_price%TYPE,
    p_sale_id     OUT sale.sale_id%TYPE
  )
  IS
  BEGIN
    priv_assert_positive(p_sale_price, 'Sale price');

    proc_record_sale(
      p_car_id     => p_car_id,
      p_buyer_id   => p_buyer_id,
      p_sale_price => p_sale_price,
      p_sale_id    => p_sale_id
    );

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END sell_car;

  PROCEDURE discount_old (
    p_discount_pct  IN  NUMBER DEFAULT gc_old_car_discount_pct,
    p_cars_changed  OUT PLS_INTEGER
  )
  IS
  BEGIN
    proc_discount_old_cars(
      p_discount_pct  => p_discount_pct,
      p_updated_count => p_cars_changed
    );

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END discount_old;

END pkg_car_sales;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PKG_CAR_SALES';
