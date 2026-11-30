-- Q: Which acquisition channels bring learners who actually learn?
-- Funnel: signup -> enrolled -> activated in 7 days -> paid -> placed
SELECT
  acquisition_channel,
  COUNT(*)                                                       AS signups,
  ROUND(100 * COUNTIF(is_enrolled)   / COUNT(*), 1)              AS enrolled_pct,
  ROUND(100 * COUNTIF(activated_7d)  / COUNT(*), 1)              AS activated_7d_pct,
  ROUND(100 * COUNTIF(is_paid)       / COUNT(*), 1)              AS paid_pct,
  ROUND(100 * COUNTIF(is_placed)     / COUNT(*), 2)              AS placed_pct,
  ROUND(SUM(revenue_inr) / COUNT(*), 0)                          AS revenue_per_signup_inr
FROM learnpath_marts.dim_users
GROUP BY acquisition_channel
ORDER BY activated_7d_pct DESC;
