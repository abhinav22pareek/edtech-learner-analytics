-- Staging: clean user records.
--   * removes internal TEST_ accounts
--   * standardises dirty city spellings (HYD, Bangalore, New Delhi, ...)
CREATE OR REPLACE VIEW learnpath_staging.stg_users AS
SELECT
  user_id,
  CAST(signup_ts AS TIMESTAMP)                        AS signup_ts,
  DATE(CAST(signup_ts AS TIMESTAMP))                  AS signup_date,
  acquisition_channel,
  college_tier,
  CASE LOWER(TRIM(city))
    WHEN 'hyd'           THEN 'Hyderabad'
    WHEN 'hyderabad'     THEN 'Hyderabad'
    WHEN 'bangalore'     THEN 'Bengaluru'
    WHEN 'bengaluru'     THEN 'Bengaluru'
    WHEN 'new delhi'     THEN 'Delhi'
    WHEN 'delhi'         THEN 'Delhi'
    WHEN 'visakhapatnam' THEN 'Vizag'
    WHEN 'vizag'         THEN 'Vizag'
    ELSE COALESCE(INITCAP(TRIM(city)), 'Unknown')
  END                                                 AS city,
  device,
  onboarding_variant
FROM learnpath_raw.users
WHERE user_id NOT LIKE 'TEST_%';
