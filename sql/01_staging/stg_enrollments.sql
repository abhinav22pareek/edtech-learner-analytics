-- Staging: course enrollments.
CREATE OR REPLACE VIEW learnpath_staging.stg_enrollments AS
SELECT
  enrollment_id,
  user_id,
  course_id,
  CAST(enrolled_ts AS TIMESTAMP) AS enrolled_ts,
  plan,
  amount_paid_inr
FROM learnpath_raw.enrollments
WHERE user_id NOT LIKE 'TEST_%';
