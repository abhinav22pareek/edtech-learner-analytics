-- Q: Does the guided onboarding help some learner segments more than others?
SELECT
  college_tier,
  ROUND(100 * COUNTIF(activated_7d AND onboarding_variant = 'control')
            / COUNTIF(onboarding_variant = 'control'), 1)  AS control_rate_pct,
  ROUND(100 * COUNTIF(activated_7d AND onboarding_variant = 'guided')
            / COUNTIF(onboarding_variant = 'guided'), 1)   AS guided_rate_pct,
  ROUND(100 * COUNTIF(activated_7d AND onboarding_variant = 'guided')
            / COUNTIF(onboarding_variant = 'guided')
      - 100 * COUNTIF(activated_7d AND onboarding_variant = 'control')
            / COUNTIF(onboarding_variant = 'control'), 1)  AS uplift_pp
FROM learnpath_marts.dim_users
GROUP BY college_tier
ORDER BY college_tier;
