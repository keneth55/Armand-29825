-- ============================================================
-- File    : 03_pkg_audit_security.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Autonomous audit logger and safe dynamic query helper (SQL injection defense)
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

CREATE OR REPLACE PACKAGE pkg_audit_security
IS
  PROCEDURE log_attempt (
    p_table_name     IN VARCHAR2,
    p_operation      IN VARCHAR2,
    p_result_status  IN VARCHAR2,
    p_reason_msg     IN VARCHAR2 DEFAULT NULL
  );

  -- Safe lookup by brand name using an explicit allow-list / bind variable (no raw string concatenation)
  FUNCTION get_brand_car_count_safe (
    p_brand_name  IN VARCHAR2
  ) RETURN NUMBER;
END pkg_audit_security;
/

CREATE OR REPLACE PACKAGE BODY pkg_audit_security
IS
  PROCEDURE log_attempt (
    p_table_name     IN VARCHAR2,
    p_operation      IN VARCHAR2,
    p_result_status  IN VARCHAR2,
    p_reason_msg     IN VARCHAR2 DEFAULT NULL
  )
  IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO audit_log (
      db_user,
      event_ts,
      table_name,
      operation,
      result_status,
      reason_msg
    ) VALUES (
      SYS_CONTEXT('USERENV', 'SESSION_USER'),
      SYSTIMESTAMP,
      UPPER(SUBSTR(p_table_name, 1, 128)),
      UPPER(SUBSTR(p_operation, 1, 15)),
      UPPER(SUBSTR(p_result_status, 1, 10)),
      SUBSTR(p_reason_msg, 1, 4000)
    );
    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      RAISE;
  END log_attempt;

  FUNCTION get_brand_car_count_safe (
    p_brand_name  IN VARCHAR2
  ) RETURN NUMBER
  IS
    v_cnt  NUMBER := 0;
  BEGIN
    SELECT COUNT(c.car_id)
    INTO   v_cnt
    FROM   car   c
    JOIN   model m ON m.model_id = c.model_id
    JOIN   brand b ON b.brand_id = m.brand_id
    WHERE  UPPER(b.brand_name) = UPPER(TRIM(p_brand_name));

    RETURN v_cnt;
  END get_brand_car_count_safe;

END pkg_audit_security;
/

SHOW ERRORS
