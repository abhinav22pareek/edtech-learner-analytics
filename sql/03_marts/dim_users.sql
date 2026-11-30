-- One row per learner with every lifecycle metric pre-computed,
-- so dashboards never have to re-derive "activated" or "paid" logic.
CREATE OR REPLACE TABLE learnpath_marts.dim_users AS
WITH lessons AS (
  SELECT
    user_id,
    MIN(IF(event_type = 'lesson_complete', event_ts, NULL)) AS first_lesson_completed_ts,
    COUNTIF(event_type = 'lesson_complete')                 AS lessons_completed,
    MAX(event_ts)                                           AS last_active_ts
  FROM learnpath_staging.stg_lesson_events
  GROUP BY user_id
),
enr AS (
  SELECT
    user_id,
    COUNT(*)                     AS courses_enrolled,
    LOGICAL_OR(plan = 'paid')    AS is_paid,
    SUM(amount_paid_inr)         AS revenue_inr
  FROM learnpath_staging.stg_enrollments
  GROUP BY user_id
),
scores AS (
  SELECT user_id, AVG(score) AS avg_score
  FROM learnpath_staging.stg_assessments
  GROUP BY user_id
)
SELECT
  u.*,
  DATE_TRUNC(u.signup_date, WEEK(MONDAY))                    AS signup_week,
  COALESCE(e.courses_enrolled, 0)                            AS courses_enrolled,
  e.user_id IS NOT NULL                                      AS is_enrolled,
  l.first_lesson_completed_ts,
  COALESCE(
    TIMESTAMP_DIFF(l.first_lesson_completed_ts, u.signup_ts, HOUR) <= 7 * 24,
    FALSE)                                                   AS activated_7d,
  COALESCE(l.lessons_completed, 0)                           AS lessons_completed,
  l.last_active_ts,
  COALESCE(e.is_paid, FALSE)                                 AS is_paid,
  COALESCE(e.revenue_inr, 0)                                 AS revenue_inr,
  s.avg_score,
  p.user_id IS NOT NULL                                      AS is_placed,
  p.ctc_lpa
FROM learnpath_staging.stg_users u
LEFT JOIN lessons l USING (user_id)
LEFT JOIN enr     e USING (user_id)
LEFT JOIN scores  s USING (user_id)
LEFT JOIN learnpath_staging.stg_placements p USING (user_id);
