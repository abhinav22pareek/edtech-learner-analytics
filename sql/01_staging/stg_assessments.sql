-- Staging: assessment attempts. Scores outside 0-100 are invalid and excluded.
CREATE OR REPLACE VIEW learnpath_staging.stg_assessments AS
SELECT
  attempt_id,
  user_id,
  course_id,
  after_lesson,
  score,
  CAST(attempt_ts AS TIMESTAMP) AS attempt_ts
FROM learnpath_raw.assessments
WHERE score BETWEEN 0 AND 100
  AND user_id NOT LIKE 'TEST_%';
