-- ============================================================
-- File    : 08_phase6_verification_tests.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Automated verification of weekday/holiday logic, audit logging, and test scenarios
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
  v_res_weekday  VARCHAR2(1);
  v_res_weekend  VARCHAR2(1);
  v_res_holiday  VARCHAR2(1);
  v_audit_cnt    NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== Phase VI Rule & Logic Verification ===');
  DBMS_OUTPUT.PUT_LINE('PDB: ' || SYS_CONTEXT('USERENV', 'CON_NAME'));

  -- Test weekday detection (e.g., Monday 2026-12-14 -> 'Y')
  v_res_weekday := fn_is_restricted_day(DATE '2026-12-14');
  DBMS_OUTPUT.PUT_LINE('Monday 2026-12-14 restricted (Expected Y): ' || v_res_weekday);

  -- Test weekend detection on a non-holiday weekend (e.g., Saturday 2026-12-19 -> 'N')
  v_res_weekend := fn_is_restricted_day(DATE '2026-12-19');
  DBMS_OUTPUT.PUT_LINE('Saturday 2026-12-19 restricted (Expected N): ' || v_res_weekend);

  -- Test holiday detection on a weekend/holiday date inserted into HOLIDAYS
  MERGE INTO holidays h
  USING (SELECT DATE '2026-12-26' AS d, 'Boxing Day Holiday' AS n FROM dual) s
  ON (h.holiday_date = s.d)
  WHEN NOT MATCHED THEN
    INSERT (holiday_date, holiday_name) VALUES (s.d, s.n);
  COMMIT;

  v_res_holiday := fn_is_restricted_day(DATE '2026-12-26');
  DBMS_OUTPUT.PUT_LINE('Holiday 2026-12-26 restricted (Expected Y): ' || v_res_holiday);

  -- Log a test audit entry and verify persistence
  pkg_audit_security.log_attempt(
    p_table_name    => 'CAR',
    p_operation     => 'INSERT',
    p_result_status => 'DENIED',
    p_reason_msg    => 'Phase VI verification check'
  );

  SELECT COUNT(*) INTO v_audit_cnt FROM audit_log;
  DBMS_OUTPUT.PUT_LINE('Total rows in AUDIT_LOG: ' || v_audit_cnt);
END;
/
