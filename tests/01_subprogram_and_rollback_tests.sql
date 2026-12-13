SET DEFINE OFF
-- ============================================================
-- File    : 01_subprogram_and_rollback_tests.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Type    : Test Script (Normal, Edge, Invalid & Rollback Proof)
-- Purpose : Tests functions, procedures, and package entry points
--           across normal, boundary/edge, and invalid cases,
--           printing Expected vs Actual and PASS/FAIL, plus
--           proving failed multi-step transactions roll back
--           without leaving partial data changes.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  v_pass_cnt      PLS_INTEGER := 0;
  v_fail_cnt      PLS_INTEGER := 0;

  v_str_out       VARCHAR2(4000);
  v_num_out       NUMBER;
  v_car_id        car.car_id%TYPE;
  v_buyer_id      buyer.buyer_id%TYPE;
  v_sale_id       sale.sale_id%TYPE;
  v_price_inout   car.price%TYPE;
  v_cnt_out       PLS_INTEGER;

  v_seed_model_id   model.model_id%TYPE;
  v_seed_seller_id  seller.seller_id%TYPE;
  v_seed_brand_name brand.brand_name%TYPE;
  v_seed_car_id     car.car_id%TYPE;
  v_seed_buyer_id   buyer.buyer_id%TYPE;

  v_sales_before    NUMBER;
  v_sales_after     NUMBER;
  v_sold_before     NUMBER;
  v_sold_after      NUMBER;
  v_car_status      car.status%TYPE;

  PROCEDURE record_result (
    p_test_name  IN VARCHAR2,
    p_expected   IN VARCHAR2,
    p_actual     IN VARCHAR2,
    p_matched    IN BOOLEAN
  ) IS
  BEGIN
    IF p_matched THEN
      v_pass_cnt := v_pass_cnt + 1;
      DBMS_OUTPUT.PUT_LINE('[PASS] ' || p_test_name);
    ELSE
      v_fail_cnt := v_fail_cnt + 1;
      DBMS_OUTPUT.PUT_LINE('[FAIL] ' || p_test_name);
    END IF;
    DBMS_OUTPUT.PUT_LINE('       Expected: ' || p_expected);
    DBMS_OUTPUT.PUT_LINE('       Actual  : ' || p_actual);
  END record_result;

BEGIN
  DBMS_OUTPUT.PUT_LINE('=== CarTrack Phase V PL/SQL Test Suite ===');
  DBMS_OUTPUT.PUT_LINE('PDB: ' || SYS_CONTEXT('USERENV', 'CON_NAME'));

  -- Resolve existing reference data (or create minimal test fixtures if needed)
  BEGIN
    SELECT m.model_id, b.brand_name
    INTO   v_seed_model_id, v_seed_brand_name
    FROM   model m
    JOIN   brand b ON b.brand_id = m.brand_id
    WHERE  ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO brand (brand_name) VALUES ('Toyota')
      RETURNING brand_name INTO v_seed_brand_name;

      DECLARE
        v_brand_id  brand.brand_id%TYPE;
      BEGIN
        SELECT brand_id INTO v_brand_id FROM brand WHERE brand_name = v_seed_brand_name;
        INSERT INTO model (brand_id, model_name)
        VALUES (v_brand_id, 'Corolla')
        RETURNING model_id INTO v_seed_model_id;
      END;
  END;

  BEGIN
    SELECT seller_id
    INTO   v_seed_seller_id
    FROM   seller
    WHERE  ROWNUM = 1;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO seller (seller_name, phone, location)
      VALUES ('Kigali Auto Test', '0780000001', 'Kigali')
      RETURNING seller_id INTO v_seed_seller_id;
  END;

  -- ----------------------------------------------------------
  -- 1. fn_price_category: Normal, Edge, Invalid
  -- ----------------------------------------------------------
  v_str_out := fn_price_category(15000);
  record_result('fn_price_category - Normal (Cheap)', 'Cheap', v_str_out, v_str_out = 'Cheap');

  -- Boundary: exactly gc_cheap_limit (20000) is NOT < 20000, so Medium
  v_str_out := fn_price_category(pkg_car_sales.gc_cheap_limit);
  record_result('fn_price_category - Edge at 20000 boundary', 'Medium', v_str_out, v_str_out = 'Medium');

  -- Boundary: exactly gc_expensive_limit (50000) is Expensive
  v_str_out := fn_price_category(pkg_car_sales.gc_expensive_limit);
  record_result('fn_price_category - Edge at 50000 boundary', 'Expensive', v_str_out, v_str_out = 'Expensive');

  BEGIN
    v_str_out := fn_price_category(0);
    record_result('fn_price_category - Invalid price 0', 'ORA-20003', 'No error raised', FALSE);
  EXCEPTION
    WHEN OTHERS THEN
      record_result('fn_price_category - Invalid price 0', 'SQLCODE = -20003',
        'SQLCODE = ' || SQLCODE, SQLCODE = -20003);
  END;

  -- ----------------------------------------------------------
  -- 2. fn_is_valid_phone: Normal, Edge, Invalid
  -- ----------------------------------------------------------
  v_str_out := fn_is_valid_phone('0788123456');
  record_result('fn_is_valid_phone - Normal 07 number', 'Y', v_str_out, v_str_out = 'Y');

  v_str_out := fn_is_valid_phone(NULL);
  record_result('fn_is_valid_phone - Edge NULL phone', 'N', v_str_out, v_str_out = 'N');

  v_str_out := fn_is_valid_phone('12345');
  record_result('fn_is_valid_phone - Invalid format', 'N', v_str_out, v_str_out = 'N');

  -- ----------------------------------------------------------
  -- 3. proc_register_car & fn_is_car_available & fn_car_description
  -- ----------------------------------------------------------
  proc_register_car(
    p_model_id           => v_seed_model_id,
    p_seller_id          => v_seed_seller_id,
    p_model_year         => 2021,
    p_mileage            => 24000,
    p_price              => 25000,
    p_clean_title        => 'Yes',
    p_car_id             => v_seed_car_id
  );
  record_result('proc_register_car - Normal insert', 'Non-null car_id',
    NVL(TO_CHAR(v_seed_car_id), 'NULL'), v_seed_car_id IS NOT NULL);

  v_str_out := fn_is_car_available(v_seed_car_id);
  record_result('fn_is_car_available - Available car', 'Y', v_str_out, v_str_out = 'Y');

  v_str_out := fn_car_description(v_seed_car_id);
  record_result('fn_car_description - Existing car', 'Contains 2021',
    v_str_out, INSTR(v_str_out, '2021') > 0);

  BEGIN
    v_str_out := fn_car_description(-999999);
    record_result('fn_car_description - Missing car', 'SQLCODE = -20001', 'No error raised', FALSE);
  EXCEPTION
    WHEN OTHERS THEN
      record_result('fn_car_description - Missing car', 'SQLCODE = -20001',
        'SQLCODE = ' || SQLCODE, SQLCODE = -20001);
  END;

  -- ----------------------------------------------------------
  -- 4. fn_brand_revenue: Normal existing brand & Invalid brand
  -- ----------------------------------------------------------
  v_num_out := fn_brand_revenue(v_seed_brand_name);
  record_result('fn_brand_revenue - Existing brand (>= 0)', 'Number >= 0',
    TO_CHAR(v_num_out), v_num_out IS NOT NULL AND v_num_out >= 0);

  BEGIN
    v_num_out := fn_brand_revenue('NON_EXISTENT_BRAND_XYZ');
    record_result('fn_brand_revenue - Unknown brand', 'SQLCODE = -20006', 'No error raised', FALSE);
  EXCEPTION
    WHEN OTHERS THEN
      record_result('fn_brand_revenue - Unknown brand', 'SQLCODE = -20006',
        'SQLCODE = ' || SQLCODE, SQLCODE = -20006);
  END;

  -- ----------------------------------------------------------
  -- 5. proc_register_buyer: Normal & Invalid phone
  -- ----------------------------------------------------------
  proc_register_buyer(
    p_buyer_name => 'Test Buyer One',
    p_phone      => '0789998877',
    p_location   => 'Kigali',
    p_buyer_id   => v_seed_buyer_id
  );
  record_result('proc_register_buyer - Normal insert', 'Non-null buyer_id',
    NVL(TO_CHAR(v_seed_buyer_id), 'NULL'), v_seed_buyer_id IS NOT NULL);

  BEGIN
    proc_register_buyer(
      p_buyer_name => 'Bad Phone Buyer',
      p_phone      => '0911111111',
      p_location   => 'Kigali',
      p_buyer_id   => v_buyer_id
    );
    record_result('proc_register_buyer - Invalid phone', 'SQLCODE = -20004', 'No error raised', FALSE);
  EXCEPTION
    WHEN OTHERS THEN
      record_result('proc_register_buyer - Invalid phone', 'SQLCODE = -20004',
        'SQLCODE = ' || SQLCODE, SQLCODE = -20004);
  END;

  -- ----------------------------------------------------------
  -- 6. proc_update_car_price (IN OUT): Normal & >50% jump rejected
  -- ----------------------------------------------------------
  v_price_inout := 26000; -- +4% from 25000 (allowed)
  proc_update_car_price(p_car_id => v_seed_car_id, p_price => v_price_inout);
  record_result('proc_update_car_price - Normal IN OUT update', '26000',
    TO_CHAR(v_price_inout), v_price_inout = 26000);

  BEGIN
    v_price_inout := 90000; -- >50% jump (rejected)
    proc_update_car_price(p_car_id => v_seed_car_id, p_price => v_price_inout);
    record_result('proc_update_car_price - Excessive price jump', 'SQLCODE = -20003', 'No error raised', FALSE);
  EXCEPTION
    WHEN OTHERS THEN
      record_result('proc_update_car_price - Excessive price jump', 'SQLCODE = -20003',
        'SQLCODE = ' || SQLCODE, SQLCODE = -20003);
  END;

  -- ----------------------------------------------------------
  -- 7. proc_discount_old_cars & pkg_car_sales.category_of
  -- ----------------------------------------------------------
  proc_discount_old_cars(p_discount_pct => 10, p_updated_count => v_cnt_out);
  record_result('proc_discount_old_cars - Valid 10% discount', 'Count >= 0',
    TO_CHAR(v_cnt_out), v_cnt_out IS NOT NULL AND v_cnt_out >= 0);

  v_str_out := pkg_car_sales.category_of(v_seed_car_id);
  record_result('pkg_car_sales.category_of - Car category', 'Medium', v_str_out, v_str_out = 'Medium');

  -- ----------------------------------------------------------
  -- 8. Rollback Proof: Force failure mid-transaction on sale/update
  -- ----------------------------------------------------------
  COMMIT;

  SELECT COUNT(*) INTO v_sales_before FROM sale;
  SELECT COUNT(*) INTO v_sold_before  FROM car WHERE status = pkg_car_sales.gc_status_sold;

  BEGIN
    -- Step A: valid sale on v_seed_car_id
    proc_record_sale(
      p_car_id     => v_seed_car_id,
      p_buyer_id   => v_seed_buyer_id,
      p_sale_price => 26000,
      p_sale_id    => v_sale_id
    );

    -- Step B: force an error with a non-existent buyer (-20005)
    proc_record_sale(
      p_car_id     => v_seed_car_id,
      p_buyer_id   => -999999,
      p_sale_price => 26000,
      p_sale_id    => v_sale_id
    );
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
  END;

  SELECT COUNT(*) INTO v_sales_after FROM sale;
  SELECT COUNT(*) INTO v_sold_after  FROM car WHERE status = pkg_car_sales.gc_status_sold;
  SELECT status   INTO v_car_status  FROM car WHERE car_id = v_seed_car_id;

  record_result(
    'Rollback Proof - SALE & Sold car counts unchanged',
    'sales=' || v_sales_before || ', sold=' || v_sold_before || ', status=Available',
    'sales=' || v_sales_after  || ', sold=' || v_sold_after  || ', status=' || v_car_status,
    v_sales_after = v_sales_before AND v_sold_after = v_sold_before AND v_car_status = 'Available'
  );

  -- Clean up synthetic test records so the database stays tidy
  DELETE FROM sale  WHERE buyer_id = v_seed_buyer_id;
  DELETE FROM car   WHERE car_id   = v_seed_car_id;
  DELETE FROM buyer WHERE buyer_id = v_seed_buyer_id;
  COMMIT;

  DBMS_OUTPUT.PUT_LINE('=== Summary: ' || v_pass_cnt || ' PASSED, ' || v_fail_cnt || ' FAILED ===');
END;
/
