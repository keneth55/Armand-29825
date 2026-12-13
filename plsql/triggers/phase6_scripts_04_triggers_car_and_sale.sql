-- ============================================================
-- File    : 04_triggers_car_and_sale.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Simple triggers (CAR, SALE) and Compound trigger (SALE) enforcing weekday/holiday rules and auditing
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

-- Simple Trigger 1: Enforces restriction and logs ALLOWED/DENIED on CAR
CREATE OR REPLACE TRIGGER trg_car_weekday_holiday_audit
BEFORE INSERT OR UPDATE OR DELETE ON car
FOR EACH ROW
DECLARE
  v_op      VARCHAR2(15);
  v_day_txt VARCHAR2(40);
BEGIN
  IF INSERTING THEN
    v_op := 'INSERT';
  ELSIF UPDATING THEN
    v_op := 'UPDATE';
  ELSE
    v_op := 'DELETE';
  END IF;

  IF fn_is_restricted_day(SYSDATE) = 'Y' THEN
    v_day_txt := TO_CHAR(SYSDATE, 'Day DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN');
    pkg_audit_security.log_attempt(
      p_table_name    => 'CAR',
      p_operation     => v_op,
      p_result_status => 'DENIED',
      p_reason_msg    => 'Blocked ' || v_op || ' on CAR on restricted day (' || TRIM(v_day_txt) || ').'
    );
    RAISE_APPLICATION_ERROR(-20050,
      'Action DENIED: Employees cannot ' || v_op ||
      ' records on weekdays (Mon-Fri) or public holidays of the upcoming month.');
  ELSE
    pkg_audit_security.log_attempt(
      p_table_name    => 'CAR',
      p_operation     => v_op,
      p_result_status => 'ALLOWED',
      p_reason_msg    => 'Permitted ' || v_op || ' on CAR.'
    );
  END IF;
END;
/

SHOW ERRORS

-- Simple Trigger 2: Enforces restriction and logs ALLOWED/DENIED on SALE
CREATE OR REPLACE TRIGGER trg_sale_weekday_holiday_audit
BEFORE INSERT OR UPDATE OR DELETE ON sale
FOR EACH ROW
DECLARE
  v_op      VARCHAR2(15);
  v_day_txt VARCHAR2(40);
BEGIN
  IF INSERTING THEN
    v_op := 'INSERT';
  ELSIF UPDATING THEN
    v_op := 'UPDATE';
  ELSE
    v_op := 'DELETE';
  END IF;

  IF fn_is_restricted_day(SYSDATE) = 'Y' THEN
    v_day_txt := TO_CHAR(SYSDATE, 'Day DD-MON-YYYY', 'NLS_DATE_LANGUAGE=AMERICAN');
    pkg_audit_security.log_attempt(
      p_table_name    => 'SALE',
      p_operation     => v_op,
      p_result_status => 'DENIED',
      p_reason_msg    => 'Blocked ' || v_op || ' on SALE on restricted day (' || TRIM(v_day_txt) || ').'
    );
    RAISE_APPLICATION_ERROR(-20051,
      'Action DENIED: Employees cannot ' || v_op ||
      ' sales on weekdays (Mon-Fri) or public holidays of the upcoming month.');
  ELSE
    pkg_audit_security.log_attempt(
      p_table_name    => 'SALE',
      p_operation     => v_op,
      p_result_status => 'ALLOWED',
      p_reason_msg    => 'Permitted ' || v_op || ' on SALE.'
    );
  END IF;
END;
/

SHOW ERRORS

-- Compound Trigger on SALE: coordinates statement-level summary & row-level checks cleanly
-- without mutating-table issues or duplicate per-row noise
CREATE OR REPLACE TRIGGER trg_sale_compound_control
FOR INSERT OR UPDATE OR DELETE ON sale
COMPOUND TRIGGER

  g_op          VARCHAR2(15);
  g_row_count   PLS_INTEGER := 0;
  g_is_blocked  BOOLEAN := FALSE;

  BEFORE STATEMENT IS
  BEGIN
    g_row_count  := 0;
    g_is_blocked := (fn_is_restricted_day(SYSDATE) = 'Y');

    IF INSERTING THEN
      g_op := 'INSERT';
    ELSIF UPDATING THEN
      g_op := 'UPDATE';
    ELSE
      g_op := 'DELETE';
    END IF;
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    g_row_count := g_row_count + 1;

    IF g_is_blocked THEN
      pkg_audit_security.log_attempt(
        p_table_name    => 'SALE',
        p_operation     => g_op,
        p_result_status => 'DENIED',
        p_reason_msg    => 'Compound trigger blocked ' || g_op || ' on row #' || g_row_count || '.'
      );
      RAISE_APPLICATION_ERROR(-20052,
        'Action DENIED (Compound Control): ' || g_op ||
        ' on SALE is forbidden on weekdays or upcoming-month holidays.');
    END IF;

    IF INSERTING OR UPDATING THEN
      IF :NEW.sale_price IS NULL OR :NEW.sale_price <= 0 THEN
        pkg_audit_security.log_attempt(
          p_table_name    => 'SALE',
          p_operation     => g_op,
          p_result_status => 'DENIED',
          p_reason_msg    => 'Invalid sale_price <= 0 rejected by compound trigger.'
        );
        RAISE_APPLICATION_ERROR(-20053, 'Sale price must be greater than zero.');
      END IF;
    END IF;
  END BEFORE EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    IF NOT g_is_blocked AND g_row_count > 0 THEN
      pkg_audit_security.log_attempt(
        p_table_name    => 'SALE',
        p_operation     => g_op,
        p_result_status => 'ALLOWED',
        p_reason_msg    => 'Compound trigger completed ' || g_op || ' across ' || g_row_count || ' row(s).'
      );
    END IF;
  END AFTER STATEMENT;

END trg_sale_compound_control;
/

SHOW ERRORS
