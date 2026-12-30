# Cookie Cats A/B Testing — Gate Placement & Retention Analysis

An end-to-end **Product Experimentation & Retention Analytics** pipeline analyzing whether moving the first progression gate in *Cookie Cats* from **Level 30 (`gate_30`)** to **Level 40 (`gate_40`)** impacts player retention and engagement. Built with **SQL**, **Python (Google Colab)**, and **Microsoft Power BI Desktop (DAX)**.

---

## Key Metrics & Results

| Metric | `gate_30` (Level 30) | `gate_40` (Level 40) | Overall / Result |
| :--- | :---: | :---: | :---: |
| **Total Players** | `44,699` (49.56%) | `45,489` (50.44%) | `90,188` |
| **Avg Game Rounds** | `51.34` | `51.30` | `51.32` |
| **Day-1 Retained Players** | `20,034` | `20,119` | `40,153` |
| **Day-1 Retention Rate** | `44.82%` | `44.23%` | `44.52%` (*p* = `0.0739`, **Not Significant**) |
| **Day-7 Retained Players** | `8,501` | `8,279` | `16,780` |
| **Day-7 Retention Rate** | `19.02%` | `18.20%` | `18.61%` (*p* = `0.0016`, **Statistically Significant**) |

**Recommendation: Keep `gate_30`.** Moving the gate to Level 40 significantly reduces Day-7 retention by `0.82%` (`19.02%` vs. `18.20%`, *p* = `0.0016`), while the Day-1 drop (`-0.59%`, *p* = `0.0739`) is not statistically significant. Do not roll out `gate_40`.

---

## Tech Stack

* **SQL** — Data validation, null/duplicate checks, outlier detection, and bucketed retention queries
* **Python (Google Colab)** — Data cleaning (`pandas`, `numpy`) and two-proportion z-tests (`scipy`, `statsmodels`)
* **Power BI Desktop & DAX** — Interactive 2-page report, custom DAX measures and calculated columns, two-way page navigation, and statistical status badges

---

## Project Pipeline

### 1. SQL — Data Audit & Exploration
* Verified row counts (`90,189` raw rows), checked for NULLs, and confirmed `0.0%` duplicate `userid` records.
* Isolated the single extreme outlier (`userid 6390605` with `49,854` game rounds played).
* Aggregated user counts, average game rounds, and Day-1 / Day-7 retention counts and rates by `version` (`gate_30` vs. `gate_40`).
* Grouped players into engagement buckets (`0`, `1–10`, `11–30`, `31–50`, `51–100`, `100+`) to evaluate retention across play volume.

### 2. Python (Google Colab) — Cleaning & Hypothesis Testing
* Loaded `cookie_cats_raw.csv`, removed outlier `userid 6390605`, and exported `cookie_cats_cleaned.csv` (`90,188` rows).
* Computed descriptive statistics and group-level retention metrics across both variants.
* Ran **two-proportion z-tests** ($\alpha = 0.05$) for Day-1 retention (*p* = `0.0739`, not significant) and Day-7 retention (*p* = `0.0016`, statistically significant).

### 3. Power BI Desktop & DAX — Dashboard & Modeling
Built a two-page, light-themed report (`Overview` and `Deep Dive`) with built-in two-way page navigation, a consistent teal (`#00B8D4`) and coral (`#FF6B6B`) palette, and custom **DAX** measures and calculated columns inside `cookie_cats_cleaned`:

```dax
-- Measures
Total Players = COUNTROWS(cookie_cats_cleaned)

Avg Game Rounds = AVERAGE(cookie_cats_cleaned[sum_gamerounds])

Ret 1 Count =
CALCULATE(
    COUNTROWS(cookie_cats_cleaned),
    cookie_cats_cleaned[retention_1] = TRUE()
)

Ret 7 Count =
CALCULATE(
    COUNTROWS(cookie_cats_cleaned),
    cookie_cats_cleaned[retention_7] = TRUE()
)

Day 1 Retention Rate = DIVIDE([Ret 1 Count], [Total Players], 0)

Day 7 Retention Rate = DIVIDE([Ret 7 Count], [Total Players], 0)

-- Calculated Columns
Rounds Bucket =
SWITCH(
    TRUE(),
    cookie_cats_cleaned[sum_gamerounds] = 0, "0",
    cookie_cats_cleaned[sum_gamerounds] <= 10, "1–10",
    cookie_cats_cleaned[sum_gamerounds] <= 30, "11–30",
    cookie_cats_cleaned[sum_gamerounds] <= 50, "31–50",
    cookie_cats_cleaned[sum_gamerounds] <= 100, "51–100",
    "100+"
)

Bucket Sort =
SWITCH(
    TRUE(),
    cookie_cats_cleaned[sum_gamerounds] = 0, 1,
    cookie_cats_cleaned[sum_gamerounds] <= 10, 2,
    cookie_cats_cleaned[sum_gamerounds] <= 30, 3,
    cookie_cats_cleaned[sum_gamerounds] <= 50, 4,
    cookie_cats_cleaned[sum_gamerounds] <= 100, 5,
    6
)

Day 7 Status =
IF(
    cookie_cats_cleaned[retention_7] = TRUE(),
    "Retained (Day 7 True)",
    "Churned (Day 7 False)"
)
```

---

## Dashboard Previews

### Page 1: Overview
![Overview Page](images/page1_overview.png)
* Executive KPI cards (`Total Players: 90,188`, `Day 1 Retention: 44.52%`, `Day 7 Retention: 18.61%`, `Avg Game Rounds: 51.32`), `Retention Rate by Version (Day 1 vs. Day 7)` clustered column chart, `Total Players by Version` donut chart, and recommendation banner.

### Page 2: Deep Dive
![Deep Dive Page](images/page2_deep_dive.png)
* Statistical lift cards (`+0.82%` Day-7 Retention Lift — `STATISTICALLY SIGNIFICANT`, `+0.59%` Day-1 Retention Lift — `NOT SIGNIFICANT`, `1 Outlier Removed` — `DATA CLEANED`), `Retention Summary by Version` table, `Total Players by Game Rounds Bucket` column chart, and `Day-7 Retention Share by Game Rounds Bucket` 100% stacked bar chart.

---

## Repository Structure

```text
Cookie-Cats-AB-Testing-PowerBI/
├── data/
│   ├── cookie_cats_raw.csv
│   └── cookie_cats_cleaned.csv
├── sql/
│   └── cookie_cats_analysis.sql
├── python/
│   └── Cookie_Cats_AB_Testing.ipynb
├── powerbi/
│   ├── Cookie_Cats_AB_Testing.pbix
│   └── Cookie_Cats_Dashboard.pdf
├── images/
│   ├── page1_overview.png
│   └── page2_deep_dive.png
└── README.md
```

---

## How to Run
1. Clone the repository.
2. Open `python/Cookie_Cats_AB_Testing.ipynb` in Google Colab or Jupyter Notebook to reproduce data cleaning and z-tests.
3. Open `powerbi/Cookie_Cats_AB_Testing.pbix` in Power BI Desktop, point the source to `data/cookie_cats_cleaned.csv`, and click **Refresh**.
Version Label =
IF(
    cookie_cats_cleaned[version] = "gate_30",
    "gate_30 (Level 30)",
    "gate_40 (Level 40)"
)
