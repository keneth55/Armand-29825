-- ============================================================
-- File    : 01_pkg_car_sales_spec.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Package specification pkg_car_sales.
--           It holds, in ONE place:
--             - the constants (limits, statuses, phone format),
--             - the named exceptions (linked to error numbers),
--             - the public subprograms (implemented in the body,
--               script 12_pkg_car_sales_body.sql).
--           Run this script FIRST. The functions and procedures
--           use its constants and exceptions.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

CREATE OR REPLACE PACKAGE pkg_car_sales
AS
  ----------------------------------------------------------
  -- Constants: values that may change are written only here
  ----------------------------------------------------------
  gc_cheap_limit           CONSTANT NUMBER       := 20000;  -- below this price: Cheap
  gc_expensive_limit       CONSTANT NUMBER       := 50000;  -- from this price up: Expensive
  gc_max_price_change_pct  CONSTANT NUMBER       := 50;     -- largest price change, in percent
  gc_old_car_years         CONSTANT PLS_INTEGER  := 10;     -- a car this old (or older) is "old"
  gc_old_car_discount_pct  CONSTANT NUMBER       := 10;     -- default discount for old cars
  gc_bulk_limit            CONSTANT PLS_INTEGER  := 500;    -- rows for each bulk batch

  gc_status_available      CONSTANT car.status%TYPE := 'Available';
  gc_status_sold           CONSTANT car.status%TYPE := 'Sold';

  gc_category_cheap        CONSTANT VARCHAR2(10) := 'Cheap';
  gc_category_medium       CONSTANT VARCHAR2(10) := 'Medium';
  gc_category_expensive    CONSTANT VARCHAR2(10) := 'Expensive';

  -- Valid phone: 10 digits, starting with 07
  gc_phone_pattern         CONSTANT VARCHAR2(30) := '^07[0-9]{8}$';

  ----------------------------------------------------------
  -- Named exceptions, linked to error numbers
  ----------------------------------------------------------
  e_car_not_found       EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_car_not_found,      -20001);
  e_car_not_available   EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_car_not_available,  -20002);
  e_invalid_price       EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_invalid_price,      -20003);
  e_invalid_phone       EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_invalid_phone,      -20004);
  e_buyer_not_found     EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_buyer_not_found,    -20005);
  e_brand_not_found     EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_brand_not_found,    -20006);
  e_unexpected_error    EXCEPTION;
  PRAGMA EXCEPTION_INIT (e_unexpected_error,   -20099);

  ----------------------------------------------------------
  -- Public subprograms (implemented in the package body)
  ----------------------------------------------------------

  -- Price category (Cheap, Medium or Expensive) of a car
  FUNCTION category_of (
    p_car_id  IN car.car_id%TYPE
  ) RETURN VARCHAR2;

  -- Sells a car. This is the entry point for the application:
  -- it COMMITs when all is well and ROLLBACKs on an error.
  PROCEDURE sell_car (
    p_car_id      IN  car.car_id%TYPE,
    p_buyer_id    IN  buyer.buyer_id%TYPE,
    p_sale_price  IN  sale.sale_price%TYPE,
    p_sale_id     OUT sale.sale_id%TYPE
  );

  -- Gives a discount to the old available cars, then COMMITs
  PROCEDURE discount_old (
    p_discount_pct  IN  NUMBER DEFAULT gc_old_car_discount_pct,
    p_cars_changed  OUT PLS_INTEGER
  );
END pkg_car_sales;
/

SHOW ERRORS

SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name = 'PKG_CAR_SALES';
