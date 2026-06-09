# Financial Transaction Analysis
A data analysis portfolio project exploring customer spending behaviour, segmentation, and fraud detection across a synthetic UK fintech dataset.

Built using **MySQL**, **Power BI**, and **Python** — progressing from database design through to an interactive dashboard and rule-based fraud detection engine.

---

## Project Overview

This project simulates the kind of analysis a data analyst would perform at a UK fintech company. Working with a synthetic dataset of 200 transactions across 30 customers and 40 merchants throughout 2024, the analysis surfaces actionable insights across spending patterns, customer segmentation, seasonal trends, and risk monitoring.

**Tools used:** MySQL 8.3 · Power BI · Python (pandas, matplotlib, seaborn) · Excel

---

## Key Findings

- **Shopping and travel** dominate lifestyle spend when transfers and investments are excluded
- **May spend peaks** due to large business transfers — not a broad seasonal trend, highlighting the importance of customer segmentation before drawing conclusions
- **Business customers** spend significantly more per transaction on average despite being a minority of the customer base
- **Groceries** generate the highest transaction frequency — the strongest indicator of account engagement
- **22 transactions flagged** as suspicious by the fraud detection engine (11% flag rate) — with Rule 1 (large round numbers) generating the most flags, driven largely by legitimate investment payments, highlighting the false positive challenge in rule-based fraud systems

---

## Dashboard

A three-page Power BI dashboard built on the transaction dataset, modelled using a star schema with DAX measures for calculated KPIs.

### Page 1 — Executive Overview
KPI cards, monthly spending trend, spend by account type, and top 5 merchants.

![Executive Overview](dashboard_page1.png)

### Page 2 — Spending Intelligence
Category analysis, monthly volume vs spend combo chart, geographic treemap, and personal vs business segmentation.

![Spending Intelligence](dashboard_page2.png)

### Page 3 — Risk & Customer Health
Fraud detection KPIs, flagged transactions by customer, fraud rules breakdown, balance trajectory, and transactions requiring attention.

![Risk & Customer Health](dashboard_page3.png)

---

## Spending Visualisations

Three charts produced in Python summarising the key SQL findings.

![Spending Analysis Charts](fintech_analysis_charts.png)

### Customer Spending Variance
Box plot analysis identifying customers with the most inconsistent monthly spend — a useful signal for risk and engagement teams.

![Customer Variance](customer_variance.png)

---

## Fraud Detection Engine

A rule-based fraud detection system built in Python applying five rules based on common fintech fraud patterns:

| Rule | Logic | Flags |
|---|---|---|
| Rule 1 | Large round number over £500 | 13 |
| Rule 2 | Night transaction (1am–5am) | 0 |
| Rule 3 | Failed payment | 1 |
| Rule 4 | High value vs customer average (3x) | 9 |
| Rule 5 | Pending transaction | 1 |

**Key insight:** Rule 1 generates the most flags but is largely driven by legitimate investment payments to Hargreaves Lansdown and Coinbase — a classic false positive problem. A merchant exclusion list would improve precision in a production environment.

Output exported as `transactions_with_fraud.csv` for use in the Power BI risk page.

---

## Repository Contents

| File | Description |
|---|---|
| `fintech_setup.sql` | Database schema and synthetic data for MySQL |
| `fintech_analysis_clean.sql` | SQL analysis across four stages — exploration, aggregation, joins, window functions |
| `fintech_analysis_clean.py` | Python visualisations and fraud detection engine |
| `fintech_analysis_writeup.md` | Full analytical write-up with findings and recommendations |
| `fintech_analysis_charts.png` | Monthly trend, category spend, and top customer charts |
| `customer_variance.png` | Customer spending variance box plots |
| `dashboard_page1.png` | Power BI — Executive Overview |
| `dashboard_page2.png` | Power BI — Spending Intelligence |
| `dashboard_page3.png` | Power BI — Risk & Customer Health |

---

## SQL Skills Demonstrated

| Stage | Techniques |
|---|---|
| Data exploration | `SELECT`, `DISTINCT`, `LIMIT`, `MIN/MAX`, date functions |
| Aggregations | `GROUP BY`, `HAVING`, `SUM`, `COUNT`, `AVG`, `ROUND` |
| Multi-table analysis | `INNER JOIN`, correlated subqueries |
| Window functions | `RANK()`, `SUM() OVER`, `LAG()`, `PARTITION BY` |

---

## Customer Profiles of Interest

**James Fletcher (C001)** — Balance declines steadily across 2024, ending the year negative. Classic affordability risk profile — consistent spending his balance cannot sustain.

**Priya Sharma (C002)** — Seasonal spender with holiday booking spikes in June and August. Predictable pattern suitable for targeted travel savings product.

**Aisha Khan (C008)** — Escalating crypto investment across 2024, growing from £200 to £2,000 per transaction. One pending transaction in August is the only anomaly in an otherwise consistent pattern — highlights the importance of reviewing all transaction statuses, not just completed ones.

---

*Dataset: Synthetic — no real customer data used*
