-- Fact table of clean lesson events.
-- Partitioned by date + clustered by user/course so dashboard queries that filter
-- on a date range only scan the partitions they need (cheaper and faster).
CREATE OR REPLACE TABLE learnpath_marts.fct_lesson_events
PARTITION BY event_date
CLUSTER BY user_id, course_id AS
SELECT event_id, user_id, course_id, lesson_no, event_type, event_ts, event_date
FROM learnpath_staging.stg_lesson_events;
