-- Q: How are assessment scores distributed across college tiers?
SELECT
  u.college_tier,
  COUNT(*)                                                  AS attempts,
  ROUND(AVG(a.score), 1)                                    AS mean_score,
  APPROX_QUANTILES(a.score, 4)[OFFSET(1)]                   AS p25,
  APPROX_QUANTILES(a.score, 4)[OFFSET(2)]                   AS median,
  APPROX_QUANTILES(a.score, 4)[OFFSET(3)]                   AS p75,
  ROUND(STDDEV(a.score), 1)                                 AS std_dev,
  ROUND(100 * COUNTIF(a.score >= 70) / COUNT(*), 1)         AS pct_scoring_70_plus
FROM learnpath_staging.stg_assessments a
JOIN learnpath_marts.dim_users u USING (user_id)
GROUP BY u.college_tier
ORDER BY u.college_tier;
