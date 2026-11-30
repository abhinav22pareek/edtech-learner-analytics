# Setup guide: BigQuery + Looker Studio (about 25 minutes)

Everything here runs on the free **BigQuery sandbox**. No credit card needed.

## 1. Create the BigQuery project (5 min)
1. Go to https://console.cloud.google.com/bigquery and sign in with your Google account.
2. Create a new project, e.g. `learnpath-analytics`. The sandbox turns on automatically.
3. In the Explorer panel, click ⋮ next to the project → **Create dataset** three times:
   `learnpath_raw`, `learnpath_staging`, `learnpath_marts` (location: **asia-south1 (Mumbai)**, the same for all three).

## 2. Load the raw CSVs (8 min)
For each file in `data/` (`users`, `lesson_events`, `enrollments`, `assessments`, `courses`, `placements`):
1. Open `learnpath_raw` → **Create table**.
2. Source: **Upload** → pick the CSV. File format: CSV.
3. Table name = the file name without `.csv` (e.g. `lesson_events`).
4. Schema: tick **Auto detect**.
5. Advanced options → **Header rows to skip = 1**. Click **Create table**.

## 3. Run the pipeline (5 min)
Open a new query tab and run each file **in this order** (copy, paste, Run):

| Order | File | What it creates |
|---|---|---|
| 1 | `sql/02_quality/data_quality_checks.sql` | Report of what is broken in the raw data |
| 2 | `sql/01_staging/stg_users.sql` | Clean users view |
| 3 | `sql/01_staging/stg_lesson_events.sql` | De-duplicated events view |
| 4 | `sql/01_staging/stg_assessments.sql`, `stg_enrollments.sql`, `stg_placements.sql` | Clean views |
| 5 | `sql/03_marts/dim_courses.sql` | Course dimension |
| 6 | `sql/03_marts/fct_lesson_events.sql` | Partitioned + clustered fact table |
| 7 | `sql/03_marts/dim_users.sql` | One row per learner with all metrics |
| 8 | `sql/03_marts/fct_daily_activity.sql` | Daily KPI table |
| 9 | `sql/04_analysis/*.sql` | The analysis queries (results match the notebook) |

> Tip: after step 6, run `SELECT COUNT(*) FROM learnpath_marts.fct_lesson_events WHERE event_date = '2026-04-14'` and compare the **bytes processed** with the same query without the date filter. That's partition pruning, and it's a good thing to show in an interview.

## 4. Explore Looker Studio: a basic KPI view (about 20 min)
1. Go to https://lookerstudio.google.com → **Blank report** → **BigQuery** → your project → `learnpath_marts` → `dim_users`.
2. Add a second data source: `fct_daily_activity`.
3. Build **Page 1: Overview**
   - **Scorecards** (from `dim_users`): Record Count (Signups); Activation rate = `SUM(CASE WHEN activated_7d THEN 1 ELSE 0 END)/COUNT(user_id)`; Paid rate (same pattern with `is_paid`); Revenue = `SUM(revenue_inr)`.
   - **Time series** (from `fct_daily_activity`): `activity_date` vs `new_signups` and `lessons_completed`.
   - **Bar chart:** `acquisition_channel` vs the Activation rate field.
   - **Controls:** date range, plus drop-down filters for `college_tier`, `acquisition_channel`, `device`.
4. Build **Page 2: Onboarding A/B test**
   - Bar chart: `onboarding_variant` vs Activation rate, broken down by `college_tier`.
   - Table: `onboarding_variant`, Record Count, Activation rate.
5. Add a text box on the time series: *"14-15 Apr: tracking outage, data incomplete"*.
6. **Share** → *Anyone with the link can view* → copy the link into the README (`<LOOKER_STUDIO_LINK>`).
