-- Staging: lesson events.
--   * de-duplicates events sent twice (same event_id)
--   * drops test-account traffic (inner join to clean users)
--   * drops events timestamped before the user signed up (client clock skew)
CREATE OR REPLACE VIEW learnpath_staging.stg_lesson_events AS
WITH dedup AS (
  SELECT *
  FROM learnpath_raw.lesson_events
  WHERE TRUE  -- BigQuery requires a WHERE/GROUP BY alongside QUALIFY
  QUALIFY ROW_NUMBER() OVER (PARTITION BY event_id ORDER BY event_ts) = 1
)
SELECT
  e.event_id,
  e.user_id,
  e.course_id,
  e.lesson_no,
  e.event_type,
  CAST(e.event_ts AS TIMESTAMP)       AS event_ts,
  DATE(CAST(e.event_ts AS TIMESTAMP)) AS event_date
FROM dedup e
JOIN learnpath_staging.stg_users u USING (user_id)
WHERE CAST(e.event_ts AS TIMESTAMP) >= u.signup_ts;
