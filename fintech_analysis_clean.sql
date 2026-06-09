-- ============================================================
-- UK FINTECH TRANSACTION ANALYSIS
-- Author: Ema
-- Date: May 2026
-- Tool: MySQL 8.3
-- Dataset: Synthetic UK fintech database (fintech_db)
--
-- This script analyses 200 transactions across 30 customers
-- and 40 merchants throughout 2024, progressing from basic
-- exploration through to advanced window functions.
--
-- Key findings:
--   1. Shopping and travel dominate lifestyle spend
--   2. Business customers spend 3x more per transaction
--   3. May spend peak driven by business transfers, not broad uplift
--   4. Groceries show highest transaction frequency — key engagement signal
-- ============================================================
USE fintech_db;

-- ============================================================
-- STAGE 1: DATA EXPLORATION
-- Understanding the shape and range of the dataset
-- ============================================================

-- Verify row counts across all four tables
SELECT 'customers'         AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'merchants',        COUNT(*) FROM merchants
UNION ALL
SELECT 'transactions',     COUNT(*) FROM transactions
UNION ALL
SELECT 'account_balances', COUNT(*) FROM account_balances;

-- What date range do our transactions cover?
SELECT 
    MIN(transaction_date) AS earliest_transaction,
    MAX(transaction_date) AS latest_transaction
FROM transactions;

-- What transaction statuses exist in the dataset?
SELECT DISTINCT status
FROM transactions;

-- Overall spend summary — completed transactions only
-- Filtering to completed avoids inflating totals with failed or pending amounts
SELECT 
    ROUND(SUM(amount), 2)  AS total_spent,
    COUNT(*)               AS total_transactions,
    ROUND(AVG(amount), 2)  AS avg_transaction
FROM transactions
WHERE status = 'completed';


-- ============================================================
-- STAGE 2: AGGREGATIONS
-- Summarising spend by category, time period, customer and city
-- ============================================================

-- Total spending by merchant category
-- Finding: Transfers and investments dominate raw totals — see Stage 2b for lifestyle view
SELECT 
    m.category,
    COUNT(*)                AS num_transactions,
    ROUND(SUM(t.amount), 2) AS total_spent,
    ROUND(AVG(t.amount), 2) AS avg_transaction
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'completed'
GROUP BY m.category
ORDER BY total_spent DESC;

-- Monthly spending trend across 2024
-- Finding: May peaks due to large business transfers, not broad customer uplift
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    COUNT(*)                               AS num_transactions,
    ROUND(SUM(amount), 2)                  AS total_spent
FROM transactions
WHERE status = 'completed'
GROUP BY month
ORDER BY month;

-- Top 10 customers by total spend
SELECT 
    t.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*)                AS num_transactions,
    ROUND(SUM(t.amount), 2) AS total_spent
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.status = 'completed'
GROUP BY t.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 10;

-- Spend and transaction volume by city
-- Finding: London dominates volume and spend — partly a customer count effect
SELECT 
    c.city,
    COUNT(DISTINCT t.customer_id) AS num_customers,
    COUNT(*)                      AS num_transactions,
    ROUND(SUM(t.amount), 2)       AS total_spent
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.status = 'completed'
GROUP BY c.city
ORDER BY total_spent DESC;

-- Lifestyle spend only — transfers and investments excluded
-- Finding: Shopping leads by volume; travel leads by average transaction value
-- Groceries has highest transaction count — strongest engagement signal
SELECT 
    m.category,
    COUNT(*)                AS num_transactions,
    ROUND(SUM(t.amount), 2) AS total_spent,
    ROUND(AVG(t.amount), 2) AS avg_transaction
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'completed'
    AND m.category NOT IN ('transfers', 'investments')
GROUP BY m.category
ORDER BY total_spent DESC;


-- ============================================================
-- STAGE 3: MULTI-TABLE JOINS & SUBQUERIES
-- Richer analysis combining customer, merchant and transaction data
-- ============================================================

-- Top 10 merchants by lifestyle spend (transfers and investments excluded)
-- Finding: Amazon, Airbnb and Booking.com are the top three merchants
SELECT 
    m.merchant_name,
    m.category,
    COUNT(*)                AS num_transactions,
    ROUND(SUM(t.amount), 2) AS total_spent
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'completed'
    AND m.category NOT IN ('transfers', 'investments')
GROUP BY m.merchant_name, m.category
ORDER BY total_spent DESC
LIMIT 10;

-- Personal vs business account spend comparison
-- Note: merchants table must be joined to filter on m.category
-- Finding: Business customers spend significantly more per transaction on average
SELECT 
    c.account_type,
    COUNT(DISTINCT t.customer_id) AS num_customers,
    COUNT(*)                      AS num_transactions,
    ROUND(SUM(t.amount), 2)       AS total_spent,
    ROUND(AVG(t.amount), 2)       AS avg_transaction
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'completed'
    AND m.category NOT IN ('transfers', 'investments')
GROUP BY c.account_type;

-- Most frequently visited merchant category per customer (correlated subquery)
-- The inner query runs once per customer to find their category visit counts
-- HAVING then keeps only the row matching their personal maximum
-- Finding: Most customers visit groceries most frequently; exceptions include
--          Lucas Baker (investments), Oliver Bennett (shopping),
--          Charlotte Brown (health & beauty / travel)
SELECT 
    c.first_name,
    c.last_name,
    m.category,
    COUNT(*) AS visit_count
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.status = 'completed'
GROUP BY t.customer_id, c.first_name, c.last_name, m.category
HAVING visit_count = (
    SELECT MAX(visit_count)
    FROM (
        SELECT 
            t2.customer_id,
            COUNT(*) AS visit_count
        FROM transactions t2
        JOIN merchants m2 ON t2.merchant_id = m2.merchant_id
        WHERE t2.status = 'completed'
            AND t2.customer_id = t.customer_id
        GROUP BY m2.category
    ) AS inner_counts
)
ORDER BY c.last_name;


-- ============================================================
-- STAGE 4: WINDOW FUNCTIONS
-- Customer-level trend analysis using RANK, SUM OVER and LAG
-- ============================================================

-- Rank customers by total spend
-- RANK() runs across grouped results after GROUP BY collapses to one row per customer
SELECT 
    c.first_name,
    c.last_name,
    ROUND(SUM(t.amount), 2)                   AS total_spent,
    RANK() OVER (ORDER BY SUM(t.amount) DESC) AS spend_rank
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.status = 'completed'
GROUP BY t.customer_id, c.first_name, c.last_name
ORDER BY spend_rank;

-- Running total of spend per customer across 2024
-- Inner SUM groups by month; outer SUM accumulates across months using the window
SELECT 
    c.first_name,
    c.last_name,
    DATE_FORMAT(t.transaction_date, '%Y-%m') AS month,
    ROUND(SUM(t.amount), 2)                  AS monthly_spent,
    ROUND(SUM(SUM(t.amount)) OVER (
        PARTITION BY t.customer_id 
        ORDER BY DATE_FORMAT(t.transaction_date, '%Y-%m')
    ), 2)                                    AS running_total
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.status = 'completed'
GROUP BY t.customer_id, c.first_name, c.last_name, month
ORDER BY t.customer_id, month;

-- Month-on-month spend change per customer
-- LAG() retrieves the previous row's value within each customer partition
-- First month per customer returns NULL for previous_month — expected behaviour
SELECT 
    c.first_name,
    c.last_name,
    DATE_FORMAT(t.transaction_date, '%Y-%m')  AS month,
    ROUND(SUM(t.amount), 2)                   AS monthly_spent,
    ROUND(LAG(SUM(t.amount)) OVER (
        PARTITION BY t.customer_id
        ORDER BY DATE_FORMAT(t.transaction_date, '%Y-%m')
    ), 2)                                     AS previous_month,
    ROUND(SUM(t.amount) - LAG(SUM(t.amount)) OVER (
        PARTITION BY t.customer_id
        ORDER BY DATE_FORMAT(t.transaction_date, '%Y-%m')
    ), 2)                                     AS month_on_month_change
FROM transactions t
JOIN customers c ON t.customer_id = c.customer_id
WHERE t.status = 'completed'
GROUP BY t.customer_id, c.first_name, c.last_name, month
ORDER BY t.customer_id, month;

-- Individual customer deep dive — Aisha Khan (C008)
-- Running total shows escalating crypto investment pattern throughout 2024
-- August pending transaction (£1,000) is the only anomaly in otherwise consistent behaviour
SELECT 
    t.transaction_date,
    m.merchant_name,
    m.category,
    t.amount,
    t.status,
    ROUND(SUM(t.amount) OVER (
        PARTITION BY t.customer_id
        ORDER BY t.transaction_date
    ), 2) AS running_total
FROM transactions t
JOIN merchants m ON t.merchant_id = m.merchant_id
WHERE t.customer_id = 'C008'
ORDER BY t.transaction_date;
