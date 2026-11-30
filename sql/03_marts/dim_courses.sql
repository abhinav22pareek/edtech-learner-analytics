CREATE OR REPLACE TABLE learnpath_marts.dim_courses AS
SELECT course_id, course_name, track, num_lessons, paid_price_inr
FROM learnpath_raw.courses;
