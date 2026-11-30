-- Q: Of learners who signed up in a given week, what % are still learning N weeks later?
WITH activity AS (
  SELECT DISTINCT
    u.user_id,
    u.signup_week,
    DIV(DATE_DIFF(e.event_date, u.signup_date, DAY), 7) AS week_number
  FROM learnpath_marts.dim_users u
  JOIN learnpath_marts.fct_lesson_events e USING (user_id)
),
cohort_size AS (
  SELECT signup_week, COUNT(*) AS cohort_users
  FROM learnpath_marts.dim_users
  GROUP BY signup_week
)
SELECT
  a.signup_week,
  c.cohort_users,
  a.week_number,
  COUNT(DISTINCT a.user_id)                                   AS active_users,
  ROUND(100 * COUNT(DISTINCT a.user_id) / c.cohort_users, 1)  AS retention_pct
FROM activity a
JOIN cohort_size c USING (signup_week)
WHERE a.week_number BETWEEN 0 AND 8
GROUP BY a.signup_week, c.cohort_users, a.week_number
ORDER BY a.signup_week, a.week_number;
