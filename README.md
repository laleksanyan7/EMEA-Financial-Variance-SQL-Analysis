# EMEA Financial Variance, Cash Flow & Audit Anomaly Analysis

## Business Objective
Analyze 2025 General Ledger postings across 4 EMEA entities (`PL_Warsaw`, `CZ_Prague`, `SK_Bratislava`, `DE_Berlin`) to identify budget variances, working capital risks, month-over-month revenue trends, and duplicate ledger postings.

## Tools Used
* **SQL (SQLite):** `GROUP BY`, `HAVING`, CTEs (`WITH`), `LAG()` window functions, `CASE WHEN` aging buckets, and date functions (`STRFTIME`, `SUBSTR`).
* **Dataset:** `emea_financial_ledger_2025.csv` (503 simulated multi-entity GL records).
* **Script:** `emea_financial_analysis.sql`

## Key Findings & Insights
1. **Budget vs. Actual Variance:** Compared total budget against actual EUR spend across all 4 entities and account categories (`Revenue`, `COGS`, `OPEX`) to highlight top variance drivers.
2. **Q3 Cost Center Overrun:** Root-cause drilldown isolated a **38% Q3 Logistics cost overrun** in `CZ_Prague`, flagging it for vendor and pricing review.
3. **Month-over-Month Revenue Trend:** Used a CTE and `LAG()` window function to track monthly revenue growth and contraction across 2025.
4. **Overdue Aging Exposure (AR/AP Risk):** Grouped overdue items into `1-30`, `31-60`, and `60+` day buckets by entity to prioritize cash collection efforts.
5. **Internal Audit & Reconciliation:** Automated duplicate check identified **3 exact duplicate ledger postings** (`TRX-10015`, `TRX-10088`, `TRX-10210`) requiring reversal before month-end close.

## Files in This Repository
* `emea_financial_ledger_2025.csv` — Source financial ledger dataset.
* `emea_financial_analysis.sql` — Complete SQL analysis script with 5 business-driven queries.
* Screenshots — Query execution outputs verifying the analysis results.
