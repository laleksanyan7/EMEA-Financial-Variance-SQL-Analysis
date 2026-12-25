-- ============================================================================
-- PROJECT: EMEA Financial Variance, Cash Flow & Audit Anomaly Analysis
-- AUTHOR: Liana Aleksanyan
-- TOOLS: SQL (SQLite / PostgreSQL compatible)
-- DESCRIPTION: End-to-end financial analysis of 2025 General Ledger postings
--              across 4 EMEA entities (Poland, Czechia, Slovakia, Germany).
-- ============================================================================

-- 1. ACTUAL VS. BUDGET VARIANCE BY ENTITY & ACCOUNT CATEGORY
-- Business Question: Which entities and account categories exceeded budget in 2025?
SELECT 
    entity,
    account_category,
    COUNT(transaction_id) AS total_transactions,
    ROUND(SUM(budget_amount_eur), 2) AS total_budget_eur,
    ROUND(SUM(actual_amount_eur), 2) AS total_actual_eur,
    ROUND(SUM(actual_amount_eur - budget_amount_eur), 2) AS variance_eur,
    ROUND(
        ((SUM(actual_amount_eur) - SUM(budget_amount_eur)) / SUM(budget_amount_eur)) * 100, 
        2
    ) AS variance_pct
FROM emea_financial_ledger
GROUP BY entity, account_category
ORDER BY variance_pct DESC;


-- 2. QUARTERLY COST CENTER OVERRUN DETECTION (ROOT-CAUSE DRILLDOWN)
-- Business Question: Which specific cost centers drove Q3 OPEX/COGS spikes?
SELECT 
    entity,
    cost_center,
    STRFTIME('%Y-%m', posting_date) AS posting_month,
    ROUND(SUM(budget_amount_eur), 2) AS monthly_budget,
    ROUND(SUM(actual_amount_eur), 2) AS monthly_actual,
    ROUND(SUM(actual_amount_eur - budget_amount_eur), 2) AS overrun_eur
FROM emea_financial_ledger
WHERE account_category IN ('OPEX', 'COGS')
  AND posting_date BETWEEN '2025-07-01' AND '2025-09-30'
GROUP BY entity, cost_center, posting_month
HAVING SUM(actual_amount_eur - budget_amount_eur) > 5000
ORDER BY overrun_eur DESC;


-- 3. MONTH-OVER-MONTH (MoM) REVENUE TREND USING CTE & WINDOW FUNCTIONS
-- Business Question: How did monthly revenue grow or contract across the year?
WITH monthly_revenue AS (
    SELECT 
        SUBSTR(posting_date, 1, 7) AS year_month,
        ROUND(SUM(actual_amount_eur), 2) AS revenue_eur
    FROM emea_financial_ledger
    WHERE account_category = 'Revenue'
    GROUP BY SUBSTR(posting_date, 1, 7)
)
SELECT 
    year_month,
    revenue_eur,
    LAG(revenue_eur) OVER (ORDER BY year_month) AS prev_month_revenue,
    ROUND(
        ((revenue_eur - LAG(revenue_eur) OVER (ORDER BY year_month)) / 
         LAG(revenue_eur) OVER (ORDER BY year_month)) * 100, 
        2
    ) AS mom_growth_pct
FROM monthly_revenue
ORDER BY year_month;


-- 4. WORKING CAPITAL & OVERDUE AGING BUCKETS (AR/AP RISK)
-- Business Question: How much capital is tied up in overdue items by aging bucket?
SELECT 
    entity,
    CASE 
        WHEN days_overdue BETWEEN 1 AND 30 THEN '1-30 Days Overdue'
        WHEN days_overdue BETWEEN 31 AND 60 THEN '31-60 Days Overdue'
        WHEN days_overdue > 60 THEN '60+ Days Overdue'
        ELSE 'Current / Not Overdue'
    END AS aging_bucket,
    COUNT(transaction_id) AS item_count,
    ROUND(SUM(actual_amount_eur), 2) AS total_exposure_eur
FROM emea_financial_ledger
WHERE payment_status = 'Overdue'
GROUP BY entity, aging_bucket
ORDER BY entity, total_exposure_eur DESC;


-- 5. INTERNAL AUDIT & RECONCILIATION: DUPLICATE POSTING CHECK
-- Business Question: Are there duplicate transaction IDs posted to the ledger?
SELECT 
    transaction_id,
    posting_date,
    entity,
    cost_center,
    actual_amount_eur,
    COUNT(*) AS duplicate_count
FROM emea_financial_ledger
GROUP BY transaction_id, posting_date, entity, cost_center, actual_amount_eur
HAVING COUNT(*) > 1;
