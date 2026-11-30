"""
Generate a synthetic learner-activity dataset for "LearnPath", a FICTIONAL online
coding-education platform. All values are randomly simulated - no real company,
platform or learner data is used.

Realistic data-quality issues are deliberately planted so the pipeline has to
catch them (duplicates, dirty city names, out-of-range scores, test accounts,
events before signup, a 2-day tracking outage).

Usage:  python scripts/generate_data.py   ->  writes CSVs into data/
"""
import numpy as np
import pandas as pd
from pathlib import Path

rng = np.random.default_rng(42)
OUT = Path(__file__).resolve().parents[1] / "data"
OUT.mkdir(exist_ok=True)

N_USERS = 12000
START, END = pd.Timestamp("2026-01-05"), pd.Timestamp("2026-06-28")

# ---------------- courses ----------------
courses = pd.DataFrame({
    "course_id": ["C101", "C102", "C103", "C104", "C105"],
    "course_name": ["Python Foundations", "DSA Essentials", "SQL for Analytics",
                    "Web Development Basics", "Interview Readiness"],
    "track": ["Programming", "Programming", "Data", "Development", "Career"],
    "num_lessons": [12, 15, 10, 14, 8],
    "paid_price_inr": [0, 2999, 1999, 2499, 1499],
})

# ---------------- users ----------------
channels = ["organic", "referral", "paid_social", "youtube", "college_partnership"]
ch_p = [0.28, 0.14, 0.26, 0.17, 0.15]
ch_activation = {"organic": 0.44, "referral": 0.54, "paid_social": 0.27,
                 "youtube": 0.39, "college_partnership": 0.57}
tiers, tier_p = ["Tier 1", "Tier 2", "Tier 3"], [0.18, 0.42, 0.40]
tier_adj = {"Tier 1": 0.05, "Tier 2": 0.0, "Tier 3": -0.04}
cities = ["Hyderabad", "Bengaluru", "Pune", "Chennai", "Jaipur", "Delhi",
          "Lucknow", "Kolkata", "Indore", "Vizag"]
city_p = [0.17, 0.15, 0.10, 0.11, 0.08, 0.12, 0.07, 0.07, 0.06, 0.07]

days = (END - START).days
day_w = np.ones(days)
dates = pd.date_range(START, periods=days)
day_w[dates.dayofweek >= 5] *= 0.7                      # weekend dip
day_w[(dates >= "2026-03-02") & (dates <= "2026-03-22")] *= 1.9  # paid campaign
day_w /= day_w.sum()

signup_day = rng.choice(days, N_USERS, p=day_w)
signup_ts = START + pd.to_timedelta(signup_day, "D") + pd.to_timedelta(
    rng.integers(7 * 3600, 23 * 3600, N_USERS), "s")
channel = rng.choice(channels, N_USERS, p=ch_p)
in_campaign = (signup_ts >= "2026-03-02") & (signup_ts < "2026-03-23")
channel = np.where(in_campaign & (rng.random(N_USERS) < 0.45), "paid_social", channel)

users = pd.DataFrame({
    "user_id": [f"U{100000 + i}" for i in range(N_USERS)],
    "signup_ts": signup_ts,
    "acquisition_channel": channel,
    "college_tier": rng.choice(tiers, N_USERS, p=tier_p),
    "city": rng.choice(cities, N_USERS, p=city_p),
    "device": rng.choice(["android", "web", "ios"], N_USERS, p=[0.62, 0.30, 0.08]),
    "onboarding_variant": rng.choice(["control", "guided"], N_USERS),
})

# ---------------- activity simulation ----------------
enr_rows, ev_rows, as_rows, pl_rows = [], [], [], []
course_lessons = dict(zip(courses.course_id, courses.num_lessons))
course_price = dict(zip(courses.course_id, courses.paid_price_inr))
enr_id = ev_id = at_id = 0

for u in users.itertuples(index=False):
    p_act = ch_activation[u.acquisition_channel] + tier_adj[u.college_tier]
    if u.onboarding_variant == "guided":
        p_act += 0.06 + (0.03 if u.college_tier == "Tier 3" else 0.0)
    activated = rng.random() < p_act
    if not activated and rng.random() > 0.55:
        continue                                          # never enrolled

    first = rng.choice(["C101", "C102", "C103", "C104"], p=[0.38, 0.30, 0.17, 0.15])
    my_courses = [first]
    if activated and rng.random() < 0.35:
        my_courses.append(rng.choice([c for c in course_lessons if c != first]))

    t = u.signup_ts + pd.Timedelta(minutes=int(rng.integers(5, 600)))
    finished_any = False
    for c in my_courses:
        enr_id += 1
        paid = c != "C101" and rng.random() < (0.22 if activated else 0.04)
        enr_rows.append((f"E{enr_id}", u.user_id, c, t, "paid" if paid else "free",
                         course_price[c] if paid else 0))
        if not activated:
            break
        # first lesson inside 7 days for activated users
        lt = t + pd.Timedelta(hours=float(rng.uniform(0.2, 120)))
        stay = 0.93 if paid else 0.89
        for lesson in range(1, course_lessons[c] + 1):
            ev_id += 1
            ev_rows.append((f"V{ev_id}", u.user_id, c, lesson, "lesson_start", lt))
            p_complete = 0.72 if (c == "C102" and lesson == 3) else 0.93
            if rng.random() > p_complete:
                break
            lt2 = lt + pd.Timedelta(minutes=float(rng.uniform(12, 55)))
            ev_id += 1
            ev_rows.append((f"V{ev_id}", u.user_id, c, lesson, "lesson_complete", lt2))
            if lesson in (5, course_lessons[c]):
                at_id += 1
                base = 60 + {"Tier 1": 8, "Tier 2": 2, "Tier 3": -3}[u.college_tier]
                score = int(np.clip(rng.normal(base + lesson * 0.6, 13), 0, 100))
                as_rows.append((f"A{at_id}", u.user_id, c, lesson, score,
                                lt2 + pd.Timedelta(minutes=10)))
            if lesson == course_lessons[c]:
                finished_any = True
                break
            if rng.random() > stay:
                break
            lt = lt2 + pd.Timedelta(hours=float(rng.exponential(30)) + 2)
            if lt > pd.Timestamp("2026-07-31"):
                break
        t = lt + pd.Timedelta(days=float(rng.uniform(1, 10)))

    if finished_any and rng.random() < 0.30:
        pl_rows.append((u.user_id, t + pd.Timedelta(days=float(rng.uniform(20, 90))),
                        round(float(rng.lognormal(np.log(4.5), 0.35)), 2)))

enrollments = pd.DataFrame(enr_rows, columns=["enrollment_id", "user_id", "course_id",
                                              "enrolled_ts", "plan", "amount_paid_inr"])
events = pd.DataFrame(ev_rows, columns=["event_id", "user_id", "course_id",
                                        "lesson_no", "event_type", "event_ts"])
assessments = pd.DataFrame(as_rows, columns=["attempt_id", "user_id", "course_id",
                                             "after_lesson", "score", "attempt_ts"])
placements = pd.DataFrame(pl_rows, columns=["user_id", "placed_ts", "ctc_lpa"])

# ---------------- plant data-quality issues ----------------
# 1) tracking outage: 14-15 Apr 2026 lose ~90% of events
out = (events.event_ts >= "2026-04-14") & (events.event_ts < "2026-04-16")
events = events[~(out & (rng.random(len(events)) < 0.9))]
# 2) duplicate events (~1.5%) - same event_id sent twice
events = pd.concat([events, events.sample(frac=0.015, random_state=1)])
# 3) events timestamped before signup (clock skew, ~0.3%)
idx = events.sample(frac=0.003, random_state=2).index.unique()
events.loc[idx, "event_ts"] = events.loc[idx, "event_ts"] - pd.Timedelta(days=30)
# 4) out-of-range scores
bad = assessments.sample(12, random_state=3).index
assessments.loc[bad, "score"] = rng.choice([-5, 105, 110, 999], len(bad))
# 5) dirty city values + missing cities
dirty = {"Hyderabad": ["hyderabad", "Hyderabad ", "HYD"], "Bengaluru": ["Bangalore", "bengaluru"],
         "Delhi": ["New Delhi", "delhi"], "Vizag": ["Visakhapatnam"]}
for clean, variants in dirty.items():
    m = (users.city == clean) & (rng.random(N_USERS) < 0.18)
    users.loc[m, "city"] = rng.choice(variants, m.sum())
users.loc[rng.random(N_USERS) < 0.03, "city"] = None
# 6) internal test accounts with heavy fake activity
test = pd.DataFrame({
    "user_id": [f"TEST_{i:03d}" for i in range(20)],
    "signup_ts": pd.Timestamp("2026-02-10 10:00"),
    "acquisition_channel": "organic", "college_tier": "Tier 1", "city": "Hyderabad",
    "device": "web", "onboarding_variant": "control"})
users = pd.concat([users, test], ignore_index=True)
tev = [(f"VT{i}", f"TEST_{i % 20:03d}", "C101", 1, "lesson_complete",
        pd.Timestamp("2026-02-10") + pd.Timedelta(minutes=i)) for i in range(3000)]
events = pd.concat([events, pd.DataFrame(tev, columns=events.columns)])
events = events.sample(frac=1, random_state=4)            # unordered, like a real export

for name, df in [("courses", courses), ("users", users), ("enrollments", enrollments),
                 ("lesson_events", events), ("assessments", assessments),
                 ("placements", placements)]:
    df.to_csv(OUT / f"{name}.csv", index=False)
    print(f"{name:14s} {len(df):>8,} rows")
