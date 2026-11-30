-- Q: Did the new "guided" onboarding raise 7-day activation vs control?
-- Two-proportion z-test computed in SQL. |z| > 1.96  ->  significant at 95%.
WITH v AS (
  SELECT
    onboarding_variant,
    COUNT(*)              AS n,
    COUNTIF(activated_7d) AS activated
  FROM learnpath_marts.dim_users
  GROUP BY onboarding_variant
),
t AS (
  SELECT
    MAX(IF(onboarding_variant = 'control', n, NULL))         AS n_c,
    MAX(IF(onboarding_variant = 'control', activated, NULL)) AS x_c,
    MAX(IF(onboarding_variant = 'guided',  n, NULL))         AS n_t,
    MAX(IF(onboarding_variant = 'guided',  activated, NULL)) AS x_t
  FROM v
)
SELECT
  n_c, n_t,
  ROUND(100 * x_c / n_c, 2)                                     AS control_rate_pct,
  ROUND(100 * x_t / n_t, 2)                                     AS guided_rate_pct,
  ROUND(100 * (x_t / n_t - x_c / n_c), 2)                       AS uplift_pp,
  ROUND(100 * (x_t / n_t - x_c / n_c) / (x_c / n_c), 1)         AS relative_uplift_pct,
  ROUND((x_t / n_t - x_c / n_c) /
        SQRT(((x_c + x_t) / (n_c + n_t)) * (1 - (x_c + x_t) / (n_c + n_t))
             * (1 / n_c + 1 / n_t)), 2)                         AS z_score
FROM t;
