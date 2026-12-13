-- ============================================================
-- File    : 08_proc_register_buyer.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Procedure (INSERT)
-- Purpose : Validates phone format via fn_is_valid_phone, saves
--           a new buyer, and returns buyer_id via OUT parameter.
-- Needs   : 01_pkg_car_sales_spec.sql, 04_fn_is_valid_phone.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE PROCEDURE proc_register_buyer (
  p_buyer_name  IN  buyer.buyer_name%TYPE,
  p_phone       IN  buyer.phone%TYPE,
  p_location    IN  buyer.location%TYPE DEFAULT NULL,
  p_buyer_id    OUT buyer.buyer_id%TYPE
)
IS
BEGIN
  SAVEPOINT sp_register_buyer;

  IF TRIM(p_buyer_name) IS NULL THEN
    RAISE_APPLICATION_ERROR(-20099, 'proc_register_buyer: buyer name is required.');
  END IF;

  IF fn_is_valid_phone(p_phone) = 'N' THEN
    RAISE_APPLICATION_ERROR(-20004,
      'The phone number is not valid. Use 10 digits starting with 07.');
  END IF;

  INSERT INTO buyer (
    buyer_name,
    phone,
    location
  ) VALUES (
    TRIM(p_buyer_name),
    TRIM(p_phone),
    TRIM(p_location)
  )
  RETURNING buyer_id INTO p_buyer_id;

EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    ROLLBACK TO sp_register_buyer;
    RAISE_APPLICATION_ERROR(-20004,
      'A buyer with phone number ' || p_phone || ' already exists.');
  WHEN VALUE_ERROR THEN
    ROLLBACK TO sp_register_buyer;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_buyer: buyer name or location exceeds maximum length.');
  WHEN OTHERS THEN
    ROLLBACK TO sp_register_buyer;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN
      RAISE;
    END IF;
    RAISE_APPLICATION_ERROR(-20099,
      'proc_register_buyer: unexpected error: ' || SQLERRM);
END proc_register_buyer;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PROC_REGISTER_BUYER';
