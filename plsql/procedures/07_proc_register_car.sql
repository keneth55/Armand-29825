-- ============================================================
-- File    : 07_proc_register_car.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Procedure (INSERT)
-- Purpose : Registers a new car with status Available and
--           returns the new car_id via an OUT parameter.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE proc_register_car (
  p_model_id            IN  car.model_id%TYPE,
  p_seller_id           IN  car.seller_id%TYPE,
  p_model_year          IN  car.model_year%TYPE,
  p_mileage             IN  car.mileage%TYPE,
  p_price               IN  car.price%TYPE,
  p_fuel_type_id        IN  car.fuel_type_id%TYPE        DEFAULT NULL,
  p_transmission_id     IN  car.transmission_id%TYPE     DEFAULT NULL,
  p_exterior_color_id   IN  car.exterior_color_id%TYPE   DEFAULT NULL,
  p_interior_color_id   IN  car.interior_color_id%TYPE   DEFAULT NULL,
  p_engine_description  IN  car.engine_description%TYPE  DEFAULT NULL,
  p_accident_history    IN  car.accident_history%TYPE    DEFAULT NULL,
  p_clean_title         IN  car.clean_title%TYPE         DEFAULT NULL,
  p_car_id              OUT car.car_id%TYPE
)
IS
  e_parent_not_found  EXCEPTION;
  e_check_violated    EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_not_found, -2291);
  PRAGMA EXCEPTION_INIT(e_check_violated,   -2290);
BEGIN
  SAVEPOINT sp_register_car;

  IF p_price IS NULL OR p_price <= 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'The price must be above zero.');
  END IF;

  INSERT INTO car (
    model_id,
    seller_id,
    fuel_type_id,
    transmission_id,
    exterior_color_id,
    interior_color_id,
    model_year,
    mileage,
    engine_description,
    accident_history,
    clean_title,
    price,
    status
  ) VALUES (
    p_model_id,
    p_seller_id,
    p_fuel_type_id,
    p_transmission_id,
    p_exterior_color_id,
    p_interior_color_id,
    p_model_year,
    p_mileage,
    p_engine_description,
    p_accident_history,
    p_clean_title,
    p_price,
    pkg_car_sales.gc_status_available
  )
  RETURNING car_id INTO p_car_id;

EXCEPTION
  WHEN e_parent_not_found THEN
    ROLLBACK TO sp_register_car;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_car: referenced model, seller, or lookup ID does not exist.');
  WHEN e_check_violated THEN
    ROLLBACK TO sp_register_car;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_car: a column check rule was broken.');
  WHEN VALUE_ERROR THEN
    ROLLBACK TO sp_register_car;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_car: a text or numeric value is out of range.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_register_car;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_car: unexpected error: ' || SQLERRM);
END proc_register_car;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PROC_REGISTER_CAR';
