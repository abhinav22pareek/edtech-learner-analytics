-- Staging: placement outcomes reported by learners.
CREATE OR REPLACE VIEW learnpath_staging.stg_placements AS
SELECT
  user_id,
  CAST(placed_ts AS TIMESTAMP) AS placed_ts,
  ctc_lpa
FROM learnpath_raw.placements;
