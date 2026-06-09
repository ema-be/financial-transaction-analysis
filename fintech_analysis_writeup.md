# UK Fintech Customer Spending Analysis
**Analyst:** Ema
**Date:** May 2026  
**Dataset:** Simulated UK fintech transaction data — 30 customers, 200 transactions, full year 2024  
**Tools:** MySQL 8.3, MySQL Workbench

---

## Executive Summary

This analysis explores customer spending behaviour across a simulated UK fintech platform throughout 2024. Using SQL across four areas of increasing complexity — data exploration, aggregation, multi-table joins, and window functions — the analysis surfaces actionable insights across customer segmentation, category spend, seasonal trends, and individual spending trajectories.

Three themes emerged consistently: the outsized influence of a small number of high-value business customers, strong seasonal signals in travel and shopping, and identifiable customers whose spending trajectories represent either growth or churn risk.

---

## 1. Dataset Overview

The database consists of four tables:

| Table | Description | Rows |
|---|---|---|
| `customers` | 30 UK customers across 8 cities, personal and business accounts | 30 |
| `merchants` | 40 UK merchants across 10 categories | 40 |
| `transactions` | Completed, pending, failed, and refunded transactions across 2024 | 200 |
| `account_balances` | Monthly balance snapshots for selected customers | 25 |

Transactions span January to December 2024 and cover a range of statuses. All spending analysis filters to `status = 'completed'` to ensure accuracy.

---

## 2. Spending by Category

When all transaction types are included, **transfers and investments dominate total spend** — accounting for the largest share of volume. This is a known challenge in fintech data: large infrequent transfers inflate raw spend figures and obscure day-to-day behavioural patterns.

Excluding transfers and investments to focus on lifestyle spending reveals a clearer picture:

| Category | Total Spent | Avg Transaction | Insight |
|---|---|---|---|
| Shopping | Highest | Moderate | Driven by volume — frequent smaller purchases |
| Travel | Second | Highest of all | Infrequent but high-value — flights and Airbnb bookings |
| Groceries | Third | Low | Highest transaction count — most habitual category |
| Food & drink | Fourth | Low-moderate | Regular delivery and dining spend |

**Key insight:** Groceries generate the highest transaction volume and represent the most reliable signal of account engagement. In a live environment, declining grocery frequency would be an early churn indicator — suggesting a customer has switched their primary card elsewhere.

Travel's high average transaction value (roughly twice that of shopping) makes it a high-impact category for targeted product offers such as travel insurance or foreign exchange fee waivers.

---

## 3. Monthly Spending Trend

Total spend across 2024 showed clear seasonal patterns:

- **January–April:** Steady baseline spend driven by recurring subscriptions, groceries, and commuting
- **May:** Highest total spend of the year — driven by large business transfers and equipment purchases rather than a broad customer uplift
- **June–August:** Elevated travel spend as customers booked holidays via Airbnb and Booking.com
- **November:** Notable spike coinciding with Black Friday — multiple customers made large purchases on Amazon and ASOS on 29 November
- **December:** Christmas grocery shops and John Lewis gift purchases visible across several customers

**Key insight:** May's spend peak is misleading at the aggregate level — it is driven by two business customers rather than a broad seasonal trend. This highlights the importance of segmenting personal and business customers before drawing conclusions from total spend figures.

---

## 4. Customer Segmentation — Personal vs Business

| Account Type | Customers | Transactions | Total Spent | Avg Transaction |
|---|---|---|---|---|
| Personal | Majority | Majority | Majority | Lower |
| Business | Minority | Minority | Significant share | Much higher |

Business customers transact less frequently but spend significantly more per transaction. The top spender overall — William Lewis — is a business account holder whose spend is largely composed of Revolut transfers.

**Key insight:** Business and personal customers require different analytical lenses. Business customer spend is skewed by transfers and bulk purchases, making average transaction value a more useful metric than total spend. Personal customers are the engine of transaction volume and recurring revenue.

---

## 5. Individual Customer Profiles of Interest

Window functions (RANK, LAG, running totals) enabled customer-level trend analysis that reveals three distinct profiles worth highlighting:

### Customer C001 — James Fletcher (Declining trajectory)
James's account balance declines steadily across every month of 2024, ending the year in negative territory. His spending remains consistent — regular Tesco shops, Netflix, Deliveroo — but his balance cannot sustain it. This is a classic affordability risk profile. A real fintech risk team would flag this customer for proactive intervention before the account goes into arrears.

### Customer C002 — Priya Sharma (Seasonal spender)
Priya's spending spikes in June and August, driven by Booking.com holiday bookings totalling over £2,000. Her baseline spend is stable and modest. She represents an ideal target for a dedicated holiday savings pot or travel-linked cashback feature — her behaviour is predictable and her intent is clear.

### Customer C008 — Aisha Khan (High-value crypto investor)
Aisha is the most financially distinct customer in the dataset. Across 2024 she made five crypto purchases via Coinbase totalling £4,450, with transaction sizes escalating from £200 in January to £2,000 in December — a clear pattern of growing confidence and commitment to crypto investment.

The August transaction of £1,000 sits in pending status and never completed — the only anomaly in an otherwise consistent pattern. This warrants investigation: it could indicate a failed payment, a platform issue, or deliberate cancellation. Importantly, a naive spend analysis filtering only to `status = 'completed'` would undercount her total investment activity, highlighting the importance of reviewing all transaction statuses before drawing conclusions.

Her return in December with a £2,000 purchase — her largest single crypto transaction — suggests the August interruption did not affect her loyalty to the platform. She is a high-value, growing customer whose escalating investment pattern makes her a strong candidate for a premium investment feature or crypto-linked savings product.

---

## 6. Top Merchants

Excluding transfers and investments, the top three merchants by total spend are:

1. **Amazon** — consistent across the year with a significant spike on Black Friday (29 November)
2. **Airbnb** — concentrated in summer months (June, July, August), high average transaction value
3. **Booking.com** — two large bookings driving the total, both holiday-related

**Key insight:** Amazon and Airbnb together represent a significant share of discretionary spend. Partnership-level cashback offers with either merchant would likely drive strong customer engagement given existing spending patterns.

---

## 7. SQL Skills Demonstrated

This project progressively applied SQL from foundational to advanced:

| Stage | Techniques Used |
|---|---|
| Data exploration | `SELECT`, `DISTINCT`, `LIMIT`, `MIN/MAX`, date functions |
| Aggregations | `GROUP BY`, `HAVING`, `SUM`, `COUNT`, `AVG`, `ROUND` |
| Multi-table analysis | `INNER JOIN`, filtering across joined tables, correlated subqueries |
| Window functions | `RANK() OVER`, `SUM() OVER` (running totals), `LAG()` (month-on-month change), `PARTITION BY` |

---

## 8. Recommendations

Based on the analysis, three product or commercial opportunities stand out:

**1. Affordability monitoring**
Customers showing consistent month-on-month balance decline (e.g. James Fletcher) should trigger proactive outreach before they reach a negative balance. A balance trajectory feature — showing customers their projected end-of-month position — could reduce arrears risk while improving customer trust.

**2. Seasonal travel product**
A dedicated travel savings pot, surfaced to customers in March or April ahead of summer booking season, could capture spend that currently flows to third-party platforms. Priya Sharma's pattern is representative of a broader seasonal cohort.

**3. Business customer retention**
Business customers generate disproportionate revenue per head. A tailored business dashboard — showing expense categorisation, transfer history, and monthly spend trends — would increase stickiness and reduce the risk of migration to specialist business banking platforms.

---

*Analysis conducted using MySQL 8.3. Full query set available in fintech_analysis_clean.sql*
