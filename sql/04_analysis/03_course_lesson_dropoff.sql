-- Q: At which lesson do learners abandon each course?
WITH per_lesson AS (
  SELECT
    course_id,
    lesson_no,
    COUNT(DISTINCT IF(event_type = 'lesson_start',    user_id, NULL)) AS started,
    COUNT(DISTINCT IF(event_type = 'lesson_complete', user_id, NULL)) AS completed
  FROM learnpath_marts.fct_lesson_events
  GROUP BY course_id, lesson_no
)
SELECT
  c.course_name,
  p.lesson_no,
  p.started,
  p.completed,
  ROUND(100 * p.completed / p.started, 1)                          AS completion_pct,
  ROUND(100 * (1 - p.completed / p.started), 1)                    AS dropoff_pct,
  RANK() OVER (PARTITION BY p.course_id
               ORDER BY 1 - p.completed / p.started DESC)          AS dropoff_rank
FROM per_lesson p
JOIN learnpath_marts.dim_courses c USING (course_id)
ORDER BY c.course_name, p.lesson_no;
