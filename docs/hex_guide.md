# Hex version of this project (step by step)

Hex is a browser-based data notebook: SQL, Python, charts and text in one place, publishable as an interactive app. The **Community plan is free** (a few projects, small compute).

## 1. Account (5 min)
1. Go to hex.tech → **Get started** → sign up with your Google account → choose the free **Community** plan.

## 2. Connect BigQuery (15 min)
1. In Google Cloud console (same project as the BigQuery sandbox): **IAM & Admin → Service Accounts → Create service account** (name: `hex-reader`).
2. Give it two roles: **BigQuery Data Viewer** and **BigQuery Job User**.
3. Open the account → **Keys → Add key → JSON**. A key file downloads. Keep it private and never commit it to GitHub.
4. In Hex: **Settings → Data connections → Add → BigQuery** → upload the JSON key → Test → Save.

> **Fallback if the connection gives trouble:** in BigQuery, run `SELECT * FROM learnpath_marts.dim_users`, save the results as CSV, and upload the CSV into Hex (**Add data → Upload file**). Everything below still works.

## 3. Build the notebook (45–60 min)
Create a project called **LearnPath: Activation & A/B Test** and add these cells in order:
1. **Markdown:** the business question ("Did guided onboarding raise 7-day activation?").
2. **Input parameter (dropdown):** `college_tier` with options All / Tier 1 / Tier 2 / Tier 3.
3. **SQL cell (funnel):** paste `sql/04_analysis/01_acquisition_funnel.sql` and add a `WHERE` filter that uses the dropdown, e.g. `WHERE ({{college_tier}} = 'All' OR college_tier = {{college_tier}})`.
4. **Chart cell:** bar chart of `activated_7d_pct` by `acquisition_channel`.
5. **SQL cell (A/B):** paste `sql/04_analysis/04_ab_test_guided_onboarding.sql`.
6. **Python cell:** compute the p-value and 95% CI from the SQL result (copy the logic from the notebook, section 7).
7. **Markdown:** 3 findings + 1 recommendation, in plain English.
8. Try Hex's **AI assistant** once: ask it to write a cohort retention query, **then check it against** `02_weekly_cohort_retention.sql` and note any differences. This is your "how I use AI tools" story.

## 4. Publish (10 min)
1. Open the **App** tab → arrange the dropdown, the chart, the A/B table and the findings text.
2. **Publish** → **Share** → allow anyone with the link to view → copy the link.
3. Paste the link into this README (`<HEX_APP_LINK>` below) and add it to the resume.

## Interview talking points
- "I saw Hex in the job description, so I learned it and rebuilt my analysis there."
- **Why Hex rather than Jupyter:** SQL and Python in the same notebook, built-in charts, and you can publish a filterable app for stakeholders without writing a web page. That's the self-serve analytics the JD talks about.
- **How the dropdown works:** the input parameter is passed into the SQL as a variable, so the same query re-runs for each tier.
- **AI in Hex:** "I used it to draft a query, then checked it against my own SQL before trusting it."
