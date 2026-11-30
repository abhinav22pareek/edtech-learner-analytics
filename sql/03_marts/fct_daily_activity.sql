-- Daily KPI table that feeds the Looker Studio trend charts.
CREATE OR REPLACE TABLE learnpath_marts.fct_daily_activity AS
WITH days AS (
  SELECT d AS activity_date
  FROM UNNEST(GENERATE_DATE_ARRAY('2026-01-05', '2026-07-31')) AS d
),
act AS (
  SELECT
    event_date                                 AS activity_date,
    COUNT(DISTINCT user_id)                    AS active_learners,
    COUNTIF(event_type = 'lesson_start')       AS lessons_started,
    COUNTIF(event_type = 'lesson_complete')    AS lessons_completed
  FROM learnpath_staging.stg_lesson_events
  GROUP BY event_date
),
sig AS (
  SELECT signup_date AS activity_date, COUNT(*) AS new_signups
  FROM learnpath_staging.stg_users
  GROUP BY signup_date
)
SELECT
  d.activity_date,
  COALESCE(s.new_signups, 0)       AS new_signups,
  COALESCE(a.active_learners, 0)   AS active_learners,
  COALESCE(a.lessons_started, 0)   AS lessons_started,
  COALESCE(a.lessons_completed, 0) AS lessons_completed
FROM days d
LEFT JOIN act a USING (activity_date)
LEFT JOIN sig s USING (activity_date);
