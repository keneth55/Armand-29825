-- ============================================================
-- File    : 04_fn_is_valid_phone.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Function (VALIDATE)
-- Purpose : Returns 'Y' when the phone has the valid format
--           (pkg_car_sales.gc_phone_pattern: 10 digits starting
--           with 07), and 'N' otherwise. An empty phone returns 'N'.
--           The calling procedure decides if an empty phone is allowed.
-- Called  : from proc_register_buyer.
-- Errors  : -20099 for an unexpected error only.
-- Needs   : 01_pkg_car_sales_spec.sql
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

CREATE OR REPLACE FUNCTION fn_is_valid_phone (
  p_phone  IN buyer.phone%TYPE
) RETURN VARCHAR2
IS
BEGIN
  IF p_phone IS NOT NULL
     AND REGEXP_LIKE(p_phone, pkg_car_sales.gc_phone_pattern) THEN
    RETURN 'Y';
  ELSE
    RETURN 'N';
  END IF;

EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099,
      'fn_is_valid_phone: unexpected error: ' || SQLERRM);
END fn_is_valid_phone;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'FN_IS_VALID_PHONE';
