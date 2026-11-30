-- Q: Are there days where activity looks wrong (tracking outage, bot spike)?
-- Flags days whose lesson completions sit > 3 standard deviations away from the
-- trailing 14-day average.
WITH d AS (
  SELECT
    activity_date,
    lessons_completed,
    AVG(lessons_completed) OVER w    AS trailing_avg,
    STDDEV(lessons_completed) OVER w AS trailing_sd
  FROM learnpath_marts.fct_daily_activity
  WHERE activity_date <= '2026-06-30'
  WINDOW w AS (ORDER BY activity_date ROWS BETWEEN 14 PRECEDING AND 1 PRECEDING)
)
SELECT
  activity_date,
  lessons_completed,
  ROUND(trailing_avg, 1)                                   AS trailing_14d_avg,
  ROUND((lessons_completed - trailing_avg) / trailing_sd, 2) AS z_score
FROM d
WHERE trailing_sd > 0
  AND ABS((lessons_completed - trailing_avg) / trailing_sd) > 3
ORDER BY activity_date;
