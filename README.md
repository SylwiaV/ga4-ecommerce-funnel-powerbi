# GA4 E-commerce Funnel & Channel Performance (BigQuery SQL + Power BI)
Contact: [LinkedIn](https://pl.linkedin.com/in/sylwiavogel)

## Business questions
1. Where in the funnel do we lose most customers, and does mobile lose more than desktop?
2. Which acquisition channels generate revenue efficiently, and which one needs an audit?
3. What did the holiday season change in traffic, conversion and revenue (December vs November), and what happened in January?

## Data
- **Source:** Google Merchandise Store, GA4 obfuscated sample (`bigquery-public-data.ga4_obfuscated_sample_ecommerce`)
- **Period: **1 Nov 2020 – 31 Jan 2021, raw event-level data aggregated to ~360K sessions, 4,907 orders, $339K revenue
- **Limitations:** obfuscated values (`(data deleted)`, `<Other>`) grouped as "Anonymised"; revenue in whole dollars; incomplete tracking in early November (see Data quality)

## Tools
**BigQuery SQL** (`UNNEST` on `event_params`, CTEs, `ARRAY_AGG`, window functions with `QUALIFY`) · Power Query (M) · DAX · Power BI Desktop

## Data quality check (before building the dashboard)
- **Found zero-value purchase** events without a transaction ID (94 in December, 300 in January) and ~14% duplicated transactions in November.
- **Cleaned in SQL**: a purchase = purchase event with revenue > 0, each transaction ID counted once.
- **Impact:** December vs November revenue growth is **+27% after cleaning vs +11% on raw data** — without the check, the holiday effect would have been understated by more than half.
- `add_to_cart` was not tracked in early November → cart step flagged as less reliable.

## Key insights
1. **The biggest loss is at the top of the funnel:** ~79% of sessions end without viewing a single product (360K → 77K). Device is not the problem: mobile and desktop convert almost identically (1.27% vs 1.21%, AOV $68.56 vs $69.76) — the lever is product discovery, not mobile UX.
2. **Referral is the strongest channel** (2.69% session conversion, $2.17 revenue per session), while paid search converts at 0.59% — about 2.5× lower than organic (1.49%) → candidate for a campaign audit.
3. **Holiday season:** December revenue +27% MoM, driven by order volume (+34%) while AOV fell 6% ($72.78 → $68.67). In January conversion halved (1.52% → 0.71%) and revenue dropped 64%.

## Recommendations
- Prioritise product discovery and landing pages over checkout or mobile-specific optimisation.
- Audit paid search (targeting, landing pages), tracked with a balanced KPI pair: conversion + revenue per session.
- Plan a post-holiday re-engagement campaign for December buyers.
- Fix tracking first (`transaction_id`, `add_to_cart`) — reliable data is a prerequisite for any optimisation.

## Dashboard

### Conversion funnel
![Conversion funnel](images/01_funnel.png)

### Acquisition channels by month
![Channels: conversion and revenue per session](images/02_channels.png)

## How it was built
- [`/sql`](sql): 01 event overview · 02a `event_params` keys · 02b session funnel by channel · 03 fact table (day × channel × device) · 04/04b revenue & duplicate checks
- **Model:** star schema — fact table + date table (marked as date table), many-to-one relationship
- **Key measures:** Conversion = `DIVIDE(sessions with purchase, sessions)` · AOV · Revenue per session · Revenue MoM % (`CALCULATE` + `DATEADD`)

## What I'd do next
- Sequential (per-user) funnel instead of an open funnel
- Cohort analysis of December buyers in January
- Statistical test of paid vs organic conversion
