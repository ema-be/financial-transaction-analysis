# =============================================================
# UK FINTECH TRANSACTION ANALYSIS — PYTHON NOTEBOOK
# Author: Ema
# Date: May 2026
# Tools: Python, pandas, matplotlib, seaborn
# Dataset: Synthetic UK fintech transaction data
#          200 transactions · 30 customers · 40 merchants · 2024
#
# This notebook produces three outputs:
#   1. Spending visualisations (charts 1-3) — fintech_analysis_charts.png
#   2. Spending variance analysis — customer_variance.png
#   3. Rule-based fraud detection engine — transactions_with_fraud.csv
#
# Key findings:
#   - Shopping and travel dominate lifestyle spend
#   - May spend peaks due to business transfers, not broad customer uplift
#   - Business customers spend significantly more per transaction on average
#   - 22 transactions flagged as suspicious (11% flag rate)
#   - Rule 1 (large round numbers) generates most flags — driven by
#     legitimate investment payments, highlighting false positive risk
# =============================================================


# ── Imports ──────────────────────────────────────────────────
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from matplotlib.patches import Patch

# ── Global chart style ───────────────────────────────────────
sns.set_theme(style="whitegrid")
plt.rcParams["font.family"] = "sans-serif"
plt.rcParams["figure.dpi"] = 130


# =============================================================
# SECTION 1: DATA
# Key outputs from the SQL analysis loaded as DataFrames
# Data is sourced from fintech_db (MySQL) and exported as CSV
# =============================================================

# Monthly spending trend — derived from Stage 2 SQL aggregation
# Covers all transaction statuses combined
monthly_spend = pd.DataFrame({
    "month": ["Jan","Feb","Mar","Apr","May","Jun",
               "Jul","Aug","Sep","Oct","Nov","Dec"],
    "total_spent": [3186.08, 3456.72, 2486.30, 2142.87,
                    6305.46, 2436.89, 2754.60, 2530.49,
                    2123.40, 1916.30, 1213.96, 2380.90],
    "num_transactions": [37, 25, 17, 20, 17, 15, 15, 13, 12, 15, 9, 6]
})

# Category spend — transfers and investments excluded to focus on lifestyle spending
# Shopping leads by total spend; travel leads by average transaction value
# Groceries has the highest transaction count — strongest customer engagement signal
category_spend = pd.DataFrame({
    "category": ["Shopping","Travel","Groceries","Food & drink",
                  "Transport","Health & beauty","Utilities",
                  "Health & fitness","Entertainment","Government"],
    "total_spent": [2344.42, 2084.98, 1876.34, 672.16,
                    558.00, 145.90, 116.99, 89.97, 62.94, 0],
    "avg_transaction": [155.0, 347.5, 58.6, 24.2,
                         57.8, 38.0, 58.5, 24.9, 10.4, 0]
})

# Top 10 customers by total spend — transfers and investments excluded
# Business accounts (orange) spend significantly more per transaction on average
top_customers = pd.DataFrame({
    "name": ["Aisha Khan","Alexander King","Priya Sharma",
              "William Lewis","Charlotte Brown","Oliver Bennett",
              "James Fletcher","Lucas Baker","Sophie Williams",
              "Isabella Martin"],
    "total_spent": [3700, 3200, 2890, 2800, 2650, 2100,
                    1980, 1750, 1620, 1500],
    "account_type": ["business","business","personal","business",
                     "personal","personal","personal","personal",
                     "business","business"]
})

print("✓ Data loaded successfully")


# =============================================================
# SECTION 2: SPENDING VISUALISATIONS
# Three charts showing monthly trends, category breakdown,
# and top customers — saved as a single PNG file
# =============================================================

# Set up a single canvas with three vertically stacked charts
# figsize sets width and height in inches; suptitle adds a shared heading
fig, axes = plt.subplots(3, 1, figsize=(12, 16))
fig.suptitle("UK Fintech — Customer Spending Analysis 2024",
             fontsize=16, fontweight="bold", y=0.98)


# ── Chart 1: Monthly Spending Trend ──────────────────────────
# May is highlighted in orange as it is the clear outlier month
# A connecting line is overlaid to make the trend easier to read
ax1 = axes[0]
bars = ax1.bar(monthly_spend["month"], monthly_spend["total_spent"],
               color=["#E85D24" if m == "May" else "#378ADD"
                      for m in monthly_spend["month"]],
               width=0.6, zorder=3)

ax1.plot(monthly_spend["month"], monthly_spend["total_spent"],
         color="#1A3A5C", linewidth=1.5, marker="o",
         markersize=4, zorder=4)

ax1.set_title("Monthly Spending Trend", fontsize=13, fontweight="bold", pad=10)
ax1.set_ylabel("Total Spent (£)", fontsize=11)
ax1.set_xlabel("")

# Format y-axis values as pounds sterling
ax1.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"£{x:,.0f}"))

# Annotation explains why May spikes — business transfers, not a seasonal trend
ax1.annotate("May spike:\nBusiness transfers\n& equipment",
             xy=(4, 6305), xytext=(6, 5800),
             arrowprops=dict(arrowstyle="->", color="#E85D24"),
             fontsize=9, color="#E85D24")

ax1.set_ylim(0, 7500)
ax1.grid(axis="y", alpha=0.4, zorder=0)
ax1.spines[["top","right"]].set_visible(False)


# ── Chart 2: Spend by Category ───────────────────────────────
# Sorted ascending so the largest bar appears at the top
# Shopping is highlighted in orange as the leading lifestyle category
ax2 = axes[1]
category_sorted = category_spend[category_spend["total_spent"] > 0]\
                  .sort_values("total_spent", ascending=True)

colours = ["#B5D4F4" if c != "Shopping" else "#E85D24"
           for c in category_sorted["category"]]

bars2 = ax2.barh(category_sorted["category"],
                 category_sorted["total_spent"],
                 color=colours, height=0.6, zorder=3)

# Add £ value labels at the end of each bar
for bar, val in zip(bars2, category_sorted["total_spent"]):
    ax2.text(bar.get_width() + 30, bar.get_y() + bar.get_height()/2,
             f"£{val:,.0f}", va="center", fontsize=10)

ax2.set_title("Spend by Category (Transfers & Investments Excluded)",
              fontsize=13, fontweight="bold", pad=10)
ax2.set_xlabel("Total Spent (£)", fontsize=11)
ax2.xaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"£{x:,.0f}"))
ax2.set_xlim(0, 2900)
ax2.grid(axis="x", alpha=0.4, zorder=0)
ax2.spines[["top","right"]].set_visible(False)


# ── Chart 3: Top 10 Customers by Spend ───────────────────────
# Orange = business account; blue = personal account
# Business customers dominate the top of the list despite being a minority
ax3 = axes[2]
colours3 = ["#E85D24" if t == "business" else "#378ADD"
            for t in top_customers["account_type"]]

bars3 = ax3.barh(top_customers["name"], top_customers["total_spent"],
                 color=colours3, height=0.6, zorder=3)

for bar, val in zip(bars3, top_customers["total_spent"]):
    ax3.text(bar.get_width() + 30, bar.get_y() + bar.get_height()/2,
             f"£{val:,.0f}", va="center", fontsize=10)

ax3.set_title("Top 10 Customers by Total Spend",
              fontsize=13, fontweight="bold", pad=10)
ax3.set_xlabel("Total Spent (£)", fontsize=11)
ax3.xaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"£{x:,.0f}"))
ax3.set_xlim(0, 4500)
ax3.grid(axis="x", alpha=0.4, zorder=0)
ax3.spines[["top","right"]].set_visible(False)

# Manual legend — colours come from a list so matplotlib can't auto-generate it
legend_elements = [Patch(facecolor="#E85D24", label="Business account"),
                   Patch(facecolor="#378ADD", label="Personal account")]
ax3.legend(handles=legend_elements, loc="center right", fontsize=10)


# ── Save and display ─────────────────────────────────────────
plt.tight_layout(rect=[0, 0, 1, 0.97])
plt.savefig("fintech_analysis_charts.png", dpi=150,
            bbox_inches="tight", facecolor="white")
plt.show()
print("✓ Charts saved as fintech_analysis_charts.png")


# =============================================================
# SECTION 3: SPENDING VARIANCE ANALYSIS
# Identifies which customers have the most inconsistent
# monthly spend — a useful signal for risk and engagement teams
# =============================================================

# Monthly spend per customer — derived from SQL transaction data
# Each row represents one customer's spend in one month
customer_monthly = pd.DataFrame({
    "name": [
        "James Fletcher","James Fletcher","James Fletcher","James Fletcher",
        "James Fletcher","James Fletcher","James Fletcher","James Fletcher",
        "James Fletcher","James Fletcher","James Fletcher","James Fletcher",
        "Priya Sharma","Priya Sharma","Priya Sharma","Priya Sharma",
        "Priya Sharma","Priya Sharma","Priya Sharma","Priya Sharma",
        "Aisha Khan","Aisha Khan","Aisha Khan","Aisha Khan","Aisha Khan",
        "Oliver Bennett","Oliver Bennett","Oliver Bennett","Oliver Bennett",
        "Oliver Bennett","Oliver Bennett",
        "Charlotte Brown","Charlotte Brown","Charlotte Brown",
        "Charlotte Brown","Charlotte Brown",
        "Mohammed Ali","Mohammed Ali","Mohammed Ali","Mohammed Ali",
        "Mohammed Ali","Mohammed Ali",
        "Alexander King","Alexander King",
        "Lucas Baker","Lucas Baker",
        "Sophie Williams","Sophie Williams","Sophie Williams",
        "Emily Johnson","Emily Johnson","Emily Johnson","Emily Johnson",
        "Noah Thompson","Noah Thompson","Noah Thompson","Noah Thompson"
    ],
    "month": [
        "Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec",
        "Jan","Feb","Mar","Jun","Aug","Oct","Nov","Dec",
        "Jan","Mar","May","Aug","Dec",
        "Jan","Feb","Mar","Apr","May","Jun",
        "Feb","Mar","Jul","Oct","Nov",
        "Jan","Mar","May","Jul","Sep","Oct",
        "May","Sep",
        "Jan","Jun",
        "Jan","Feb","Mar",
        "Jan","Feb","Apr","Jun",
        "Feb","Mar","Apr","Jul"
    ],
    "monthly_spent": [
        114.28, 45.30, 93.89, 48.70, 540.79, 36.00, 703.40, 66.59,
        48.70, 51.60, 111.97, 441.40,
        626.49, 557.29, 216.30, 899.00, 1200.00, 73.60, 149.99, 95.60,
        1949.00, 574.00, 959.00, 1000.00, 2000.00,
        45.99, 18.90, 88.50, 12.99, 12.99, 10.99,
        76.00, 320.00, 149.99, 320.00, 450.00,
        119.20, 121.80, 124.60, 117.30, 55.40, 55.40,
        3000.00, 2200.00,
        750.00, 750.00,
        201.40, 124.99, 89.00,
        84.49, 71.79, 41.79, 32.20,
        114.49, 164.49, 150.49, 114.49
    ]
})

# Calculate standard deviation of monthly spend per customer
# Higher std_dev = more inconsistent spending behaviour
name_group = customer_monthly.groupby("name")["monthly_spent"]
variance = name_group.std().sort_values(ascending=False).head(10).reset_index()
variance.columns = ["name", "std_dev"]

# Side-by-side box plots — full dataset vs outliers excluded
# Aisha Khan and Alexander King are excluded from the right chart because their
# large business transactions compress the scale, making other customers unreadable
# Both are profiled separately in the write-up
fig, axes = plt.subplots(1, 2, figsize=(18, 10))

# Left chart — all customers including high-variance outliers
sns.boxplot(data=customer_monthly,
            x="monthly_spent",
            y="name",
            palette="Blues",
            order=variance["name"],
            ax=axes[0])

axes[0].set_title("All Top 10 Customers", fontsize=13, fontweight="bold", pad=10)
axes[0].set_xlabel("Monthly Spend (£)", fontsize=11)
axes[0].set_ylabel("Customer Name", fontsize=11)
axes[0].xaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"£{x:,.0f}"))
axes[0].spines[["top", "right"]].set_visible(False)

# Right chart — Aisha Khan and Alexander King excluded for readability
# Their outlier transactions are documented in the project write-up
boxplot_data = customer_monthly[~customer_monthly["name"].isin(
    ["Aisha Khan", "Alexander King"])]

sns.boxplot(data=boxplot_data,
            x="monthly_spent",
            y="name",
            palette="Blues",
            order=variance[~variance["name"].isin(
                ["Aisha Khan", "Alexander King"])]["name"],
            ax=axes[1])

axes[1].set_title("Excl. Aisha Khan & Alexander King (see write-up)",
                   fontsize=13, fontweight="bold", pad=10)
axes[1].set_xlabel("Monthly Spend (£)", fontsize=11)
axes[1].set_ylabel("")
axes[1].xaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f"£{x:,.0f}"))
axes[1].spines[["top", "right"]].set_visible(False)

fig.suptitle("Customer Spending Variance 2024",
             fontsize=15, fontweight="bold", y=1.01)

plt.tight_layout()
plt.savefig("customer_variance.png", dpi=150, bbox_inches="tight", facecolor="white")
plt.show()
print("✓ Variance chart saved as customer_variance.png")


# =============================================================
# SECTION 4: RULE-BASED FRAUD DETECTION ENGINE
# Applies five rules to flag suspicious transactions
# Output is exported as transactions_with_fraud.csv for Power BI
#
# Rules are based on common fintech fraud detection patterns:
#   Rule 1 — Large round numbers (money laundering signal)
#   Rule 2 — Night transactions 1am-5am (off-hours activity)
#   Rule 3 — Failed payments (card testing behaviour)
#   Rule 4 — High value vs customer average (account takeover signal)
#   Rule 5 — Pending transactions (unresolved payments)
#
# Note: This is a rule-based system, not a machine learning model.
# It flags transactions for review — not confirmed fraud.
# An 11% flag rate is typical for an initial rules engine before tuning.
# =============================================================

# Load the transactions CSV exported from MySQL Workbench
# Place transactions.csv in the same folder as this script before running
transactions = pd.read_csv("transactions.csv")
customers = pd.read_csv("customers.csv")

# Convert transaction_date to datetime to enable hour extraction
transactions['transaction_date'] = pd.to_datetime(transactions['transaction_date'])
transactions['hour'] = transactions['transaction_date'].dt.hour


# ── Rule 1: Large round number over £500 ─────────────────────
# Fraudsters and money launderers often move funds in large round amounts
# Known limitation: also flags legitimate investment payments (false positives)
# A merchant whitelist (e.g. excluding Hargreaves Lansdown) would improve precision
transactions['rule1_large_round'] = (
    (transactions['amount'] > 500) &
    (transactions['amount'] % 100 == 0)
)

# ── Rule 2: Night transaction (1am–5am) ──────────────────────
# Fraudulent activity often occurs in off-hours when monitoring is reduced
# No transactions triggered this rule in the current dataset — expected,
# as the synthetic data was built with realistic UK transaction times
transactions['rule2_night'] = (
    (transactions['hour'] >= 1) &
    (transactions['hour'] <= 5)
)

# ── Rule 3: Failed payment ───────────────────────────────────
# Failed payments can indicate card testing — trying a stolen card
# with small amounts before a larger fraudulent purchase
transactions['rule3_failed'] = (
    transactions['status'] == 'failed'
)

# ── Rule 4: High value relative to customer average ──────────
# A transaction more than 3x a customer's average is flagged
# Step 1: calculate each customer's average spend
customer_avg = transactions.groupby('customer_id')['amount'].mean()

# Step 2: map that average back to every transaction row for comparison
transactions['customer_avg'] = transactions['customer_id'].map(customer_avg)

# Step 3: flag transactions that exceed 3x the customer's personal average
transactions['rule4_high_value'] = (
    transactions['amount'] > (transactions['customer_avg'] * 3)
)

# ── Rule 5: Pending transaction ──────────────────────────────
# Unresolved pending transactions warrant investigation
# Aisha Khan's August Coinbase transaction (£1,000) is the key example
transactions['rule5_pending'] = (
    transactions['status'] == 'pending'
)

# ── Combine all rules into a single is_fraud flag ────────────
# Any transaction triggering at least one rule is flagged for review
transactions['is_fraud'] = (
    transactions['rule1_large_round'] |
    transactions['rule2_night'] |
    transactions['rule3_failed'] |
    transactions['rule4_high_value'] |
    transactions['rule5_pending']
)

# ── Results summary ──────────────────────────────────────────
total = len(transactions)
flagged = transactions['is_fraud'].sum()
fraud_rate = (flagged / total * 100).round(2)

print(f"Total transactions: {total}")
print(f"Flagged as suspicious: {flagged}")
print(f"Fraud flag rate: {fraud_rate}%")
print(f"\nBreakdown by rule:")
print(f"  Rule 1 - Large round number: {transactions['rule1_large_round'].sum()}")
print(f"  Rule 2 - Night transaction:  {transactions['rule2_night'].sum()}")
print(f"  Rule 3 - Failed payment:     {transactions['rule3_failed'].sum()}")
print(f"  Rule 4 - High value:         {transactions['rule4_high_value'].sum()}")
print(f"  Rule 5 - Pending:            {transactions['rule5_pending'].sum()}")

# ── Flagged transactions by customer ─────────────────────────
# Finding: C014 (Isabella Martin) has the most flags — all driven by
# legitimate £1,000 monthly investments triggering Rule 1 (false positives)
# This highlights the need for merchant exclusion lists in production systems
fraud_by_customer = transactions[transactions['is_fraud'] == True]\
    .groupby('customer_id')['is_fraud']\
    .count()\
    .sort_values(ascending=False)\
    .reset_index()
fraud_by_customer.columns = ['customer_id', 'flagged_transactions']
print(f"\nFlagged transactions by customer:")
print(fraud_by_customer)

# ── Export enriched dataset ──────────────────────────────────
# Output used as the data source for the Power BI fraud detection page
transactions.to_csv('transactions_with_fraud.csv', index=False)
print("\n✓ Exported as transactions_with_fraud.csv")
