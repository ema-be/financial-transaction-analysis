Financial Transaction Analysis
A data analysis portfolio project exploring customer spending behaviour, segmentation, and fraud detection across a synthetic UK fintech dataset.
Built using MySQL, Power BI, and Python — progressing from database design through to an interactive dashboard and rule-based fraud detection engine.

Project Overview
This project simulates the kind of analysis a data analyst would perform at a UK fintech company. Working with a synthetic dataset of 200 transactions across 30 customers and 40 merchants throughout 2024, the analysis surfaces actionable insights across spending patterns, customer segmentation, seasonal trends, and risk monitoring.
Tools used: MySQL 8.3 · Power BI · Python (pandas, matplotlib, seaborn) · Excel

Key Findings

Shopping and travel dominate lifestyle spend when transfers and investments are excluded
May spend peaks due to large business transfers — not a broad seasonal trend, highlighting the importance of customer segmentation before drawing conclusions
Business customers spend significantly more per transaction on average despite being a minority of the customer base
Groceries generate the highest transaction frequency — the strongest indicator of account engagement
22 transactions flagged as suspicious by the fraud detection engine (11% flag rate) — with Rule 1 (large round numbers) generating the most flags, driven largely by legitimate investment payments, highlighting the false positive challenge in rule-based fraud systems


Dashboard
A three-page Power BI dashboard built on the transaction dataset, modelled using a star schema with DAX measures for calculated KPIs.
Page 1 — Executive Overview
KPI cards, monthly spending trend, spend by account type, and top 5 merchants.
Show Image
Page 2 — Spending Intelligence
Category analysis, monthly volume vs spend combo chart, geographic treemap, and personal vs business segmentation.
Show Image
Page 3 — Risk & Customer Health
Fraud detection KPIs, flagged transactions by customer, fraud rules breakdown, balance trajectory, and transactions requiring attention.
Show Image

Spending Visualisations
Three charts produced in Python summarising the key SQL findings.
Show Image
Customer Spending Variance
Box plot analysis identifying customers with the most inconsistent monthly spend — a useful signal for risk and engagement teams.
Show Image

Fraud Detection Engine
A rule-based fraud detection system built in Python applying five rules based on common fintech fraud patterns:
RuleLogicFlagsRule 1Large round number over £50013Rule 2Night transaction (1am–5am)0Rule 3Failed payment1Rule 4High value vs customer average (3x)9Rule 5Pending transaction1
Key insight: Rule 1 generates the most flags but is largely driven by legitimate investment payments to Hargreaves Lansdown and Coinbase — a classic false positive problem. A merchant exclusion list would improve precision in a production environment.
Output exported as transactions_with_fraud.csv for use in the Power BI risk page.

Repository Contents
FileDescriptionfintech_setup.sqlDatabase schema and synthetic data for MySQLfintech_analysis_clean.sqlSQL analysis across four stages — exploration, aggregation, joins, window functionsfintech_analysis_clean.pyPython visualisations and fraud detection enginefintech_analysis_writeup.mdFull analytical write-up with findings and recommendationsfintech_analysis_charts.pngMonthly trend, category spend, and top customer chartscustomer_variance.pngCustomer spending variance box plotsdashboard_page1.pngPower BI — Executive Overviewdashboard_page2.pngPower BI — Spending Intelligencedashboard_page3.pngPower BI — Risk & Customer Health

SQL Skills Demonstrated
StageTechniquesData explorationSELECT, DISTINCT, LIMIT, MIN/MAX, date functionsAggregationsGROUP BY, HAVING, SUM, COUNT, AVG, ROUNDMulti-table analysisINNER JOIN, correlated subqueriesWindow functionsRANK(), SUM() OVER, LAG(), PARTITION BY

Customer Profiles of Interest
James Fletcher (C001) — Balance declines steadily across 2024, ending the year negative. Classic affordability risk profile — consistent spending his balance cannot sustain.
Priya Sharma (C002) — Seasonal spender with holiday booking spikes in June and August. Predictable pattern suitable for targeted travel savings product.
Aisha Khan (C008) — Escalating crypto investment across 2024, growing from £200 to £2,000 per transaction. One pending transaction in August is the only anomaly in an otherwise consistent pattern — highlights the importance of reviewing all transaction statuses, not just completed ones.

Dataset: Synthetic — no real customer data used
