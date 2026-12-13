-- ============================================================
-- File    : 06_security_and_sql_injection_demo.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Role/privilege access control setup, SQL injection vulnerability vs bind-variable prevention test
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

SET SERVEROUTPUT ON SIZE UNLIMITED

-- A. Least-privilege role & read-only/restricted user demonstration
-- Run privileged DDL/DCL statements as DBA/admin in PDB B_20252SEN344_KENNETH_CAR_DB
BEGIN
  EXECUTE IMMEDIATE 'CREATE ROLE rl_cartrack_readonly';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE <> -1921 THEN RAISE; END IF; -- role already exists
END;
/

GRANT SELECT ON car TO rl_cartrack_readonly;
GRANT SELECT ON sale TO rl_cartrack_readonly;
GRANT SELECT ON brand TO rl_cartrack_readonly;
GRANT SELECT ON model TO rl_cartrack_readonly;
GRANT SELECT ON audit_log TO rl_cartrack_readonly;

-- Example restricted user (uncomment and set password if creating a dedicated test user)
-- CREATE USER cartrack_clerk IDENTIFIED BY "StrongPass#2026" QUOTA 10M ON USERS;
-- GRANT CREATE SESSION TO cartrack_clerk;
-- GRANT rl_cartrack_readonly TO cartrack_clerk;
-- -- Note: cartrack_clerk has NO INSERT/UPDATE/DELETE privileges on CAR or SALE -> blocked with ORA-01031

-- B. SQL Injection Demonstration: Vulnerable dynamic SQL vs Safe bind-variable query
DECLARE
  v_malicious_input  VARCHAR2(200) := ''' OR ''1''=''1';
  v_vuln_sql         VARCHAR2(1000);
  v_vuln_cnt         NUMBER;
  v_safe_cnt         NUMBER;
BEGIN
  DBMS_OUTPUT.PUT_LINE('=== SQL Injection Test ===');
  DBMS_OUTPUT.PUT_LINE('Malicious input: ' || v_malicious_input);

  -- 1. Vulnerable pattern (string concatenation - DO NOT USE)
  v_vuln_sql := 'SELECT COUNT(*) FROM brand WHERE brand_name = ''' || v_malicious_input || '''';
  DBMS_OUTPUT.PUT_LINE('Vulnerable SQL built: ' || v_vuln_sql);
  EXECUTE IMMEDIATE v_vuln_sql INTO v_vuln_cnt;
  DBMS_OUTPUT.PUT_LINE('Vulnerable query returned count: ' || v_vuln_cnt);

  -- 2. Safe pattern (bind variable :b_name - prevents injection)
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM brand WHERE brand_name = :b_name'
    INTO v_safe_cnt
    USING v_malicious_input;
  DBMS_OUTPUT.PUT_LINE('Safe bind-variable query returned count (Expected 0): ' || v_safe_cnt);

  -- 3. Package safe lookup function
  v_safe_cnt := pkg_audit_security.get_brand_car_count_safe(v_malicious_input);
  DBMS_OUTPUT.PUT_LINE('pkg_audit_security.get_brand_car_count_safe returned (Expected 0): ' || v_safe_cnt);
END;
/
