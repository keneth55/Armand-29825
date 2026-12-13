-- ============================================================
-- File    : 02_fn_is_restricted_day.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Check whether a given date (default today) is a weekday or a holiday in the upcoming month
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SET DEFINE OFF

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
  p_check_date  IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2
IS
  v_date             DATE := TRUNC(NVL(p_check_date, SYSDATE));
  v_day_iso          NUMBER;
  v_upcoming_start   DATE;
  v_upcoming_end     DATE;
  v_holiday_cnt      NUMBER := 0;
BEGIN
  -- ISO day of week: 1 = Monday .. 5 = Friday, 6 = Saturday, 7 = Sunday (NLS-independent)
  v_day_iso := TO_NUMBER(TO_CHAR(v_date, 'fmday', 'NLS_DATE_LANGUAGE=AMERICAN')
               || CASE TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=AMERICAN')
                    WHEN 'MON' THEN '1'
                    WHEN 'TUE' THEN '2'
                    WHEN 'WED' THEN '3'
                    WHEN 'THU' THEN '4'
                    WHEN 'FRI' THEN '5'
                    WHEN 'SAT' THEN '6'
                    WHEN 'SUN' THEN '7'
                  END);

  -- Weekday check (Monday-Friday)
  IF v_day_iso BETWEEN 1 AND 5 THEN
    RETURN 'Y';
  END IF;

  -- Upcoming month window: first day of next month through last day of next month
  -- Handles December -> January year rollover automatically via ADD_MONTHS / LAST_DAY
  v_upcoming_start := ADD_MONTHS(TRUNC(v_date, 'MM'), 1);
  v_upcoming_end   := LAST_DAY(v_upcoming_start);

  -- Check if v_date matches a holiday stored in HOLIDAYS within the upcoming month
  -- (Also supports testing a holiday directly when explicitly passed into p_check_date)
  SELECT COUNT(*)
  INTO   v_holiday_cnt
  FROM   holidays
  WHERE  TRUNC(holiday_date) = v_date
    AND  (
           TRUNC(holiday_date) BETWEEN v_upcoming_start AND v_upcoming_end
           OR TRUNC(holiday_date) = TRUNC(SYSDATE)
         );

  IF v_holiday_cnt > 0 THEN
    RETURN 'Y';
  END IF;

  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20090, 'fn_is_restricted_day error: ' || SQLERRM);
END fn_is_restricted_day;
/

SHOW ERRORS

-- Quick smoke check
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD DY') AS today_info,
       fn_is_restricted_day(SYSDATE)       AS is_restricted_today
FROM   dual;
