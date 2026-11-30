-- Data-quality report on the RAW layer. Run before refreshing marts.
-- Every row is one check; failing_rows > 0 means the staging layer is doing work
-- (or something new broke and needs a look before numbers reach stakeholders).
SELECT 'duplicate event_ids' AS check_name,
       COUNT(*) - COUNT(DISTINCT event_id) AS failing_rows
FROM learnpath_raw.lesson_events
UNION ALL
SELECT 'events from TEST_ accounts', COUNTIF(user_id LIKE 'TEST_%')
FROM learnpath_raw.lesson_events
UNION ALL
SELECT 'events before user signup', COUNT(*)
FROM learnpath_raw.lesson_events e
JOIN learnpath_raw.users u USING (user_id)
WHERE CAST(e.event_ts AS TIMESTAMP) < CAST(u.signup_ts AS TIMESTAMP)
UNION ALL
SELECT 'assessment scores outside 0-100', COUNTIF(score NOT BETWEEN 0 AND 100)
FROM learnpath_raw.assessments
UNION ALL
SELECT 'users with missing city', COUNTIF(city IS NULL)
FROM learnpath_raw.users
UNION ALL
SELECT 'non-standard city spellings', COUNTIF(city != INITCAP(TRIM(city)) OR city IN ('HYD','Bangalore','New Delhi','Visakhapatnam'))
FROM learnpath_raw.users
UNION ALL
SELECT 'enrollments for unknown users', COUNT(*)
FROM learnpath_raw.enrollments e
LEFT JOIN learnpath_raw.users u USING (user_id)
WHERE u.user_id IS NULL
ORDER BY failing_rows DESC;
