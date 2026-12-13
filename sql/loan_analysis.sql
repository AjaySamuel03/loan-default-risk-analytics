/* =====================================================================
   Loan Default Risk & Portfolio Analytics — SQL Analysis
   Author : Ajay Samuel
   DB     : loan_analytics   Table: loans (~1.06M completed loans, 2014-2017)
   Each query answers one business question from docs/BRD.md
   ===================================================================== */
USE loan_analytics;

/* ---------- KPI 1: Portfolio summary ---------- */
SELECT
    COUNT(*)                                            AS total_loans,
    ROUND(SUM(funded_amnt) / 1e6, 1)                    AS funded_amount_mn,
    ROUND(SUM(total_pymnt) / 1e6, 1)                    AS amount_received_mn,
    ROUND(AVG(is_default) * 100, 2)                     AS default_rate_pct,
    ROUND(SUM(net_loss) / 1e6, 1)                       AS net_loss_mn,
    ROUND(SUM(net_loss) / SUM(funded_amnt) * 100, 2)    AS loss_rate_pct,
    ROUND(AVG(int_rate), 2)                             AS avg_int_rate,
    ROUND(AVG(dti), 2)                                  AS avg_dti
FROM loans;

/* ---------- Q1: Default rate trend by issue year ---------- */
SELECT
    issue_year,
    COUNT(*)                                   AS loans,
    ROUND(SUM(funded_amnt) / 1e6, 1)           AS funded_mn,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(AVG(is_default) * 100, 2)
      - LAG(ROUND(AVG(is_default) * 100, 2)) OVER (ORDER BY issue_year) AS yoy_change_pts
FROM loans
GROUP BY issue_year
ORDER BY issue_year;

/* ---------- Q2: Default rate & loss by grade ---------- */
SELECT
    grade,
    COUNT(*)                                   AS loans,
    ROUND(AVG(int_rate), 2)                    AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(SUM(net_loss) / 1e6, 1)              AS net_loss_mn
FROM loans
GROUP BY grade
ORDER BY grade;

/* ---------- Q3: Riskiest loan purposes (Pareto of losses) ---------- */
WITH p AS (
    SELECT purpose,
           COUNT(*)                 AS loans,
           AVG(is_default) * 100    AS default_rate_pct,
           SUM(net_loss)            AS net_loss
    FROM loans
    GROUP BY purpose
)
SELECT purpose,
       loans,
       ROUND(default_rate_pct, 2)                                         AS default_rate_pct,
       ROUND(net_loss / 1e6, 1)                                           AS net_loss_mn,
       ROUND(net_loss / SUM(net_loss) OVER () * 100, 1)                   AS loss_share_pct,
       ROUND(SUM(net_loss) OVER (ORDER BY net_loss DESC) / SUM(net_loss) OVER () * 100, 1) AS cumulative_loss_pct
FROM p
ORDER BY net_loss DESC;

/* ---------- Q4: 36 vs 60 month term ---------- */
SELECT
    term_months,
    COUNT(*)                                   AS loans,
    ROUND(AVG(int_rate), 2)                    AS avg_int_rate,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(SUM(net_loss) / SUM(funded_amnt) * 100, 2) AS loss_rate_pct
FROM loans
GROUP BY term_months;

/* ---------- Q5: Borrower profile — income, DTI, FICO, employment ---------- */
SELECT income_band, COUNT(*) AS loans, ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans GROUP BY income_band ORDER BY MIN(annual_inc);

SELECT dti_band, COUNT(*) AS loans, ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans GROUP BY dti_band ORDER BY MIN(dti);

SELECT fico_band, COUNT(*) AS loans, ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans GROUP BY fico_band ORDER BY MIN(fico_score);

SELECT emp_length, COUNT(*) AS loans, ROUND(AVG(is_default) * 100, 2) AS default_rate_pct
FROM loans GROUP BY emp_length ORDER BY MIN(emp_years);

/* ---------- Q6: Top 10 states by default rate (min 5,000 loans) ---------- */
SELECT
    addr_state,
    COUNT(*)                                   AS loans,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(SUM(net_loss) / 1e6, 1)              AS net_loss_mn,
    RANK() OVER (ORDER BY AVG(is_default) DESC) AS risk_rank
FROM loans
GROUP BY addr_state
HAVING COUNT(*) >= 5000
ORDER BY risk_rank
LIMIT 10;

/* ---------- Q7: Highest-loss segments (grade x term x purpose) ---------- */
SELECT
    grade, term_months, purpose,
    COUNT(*)                                   AS loans,
    ROUND(AVG(is_default) * 100, 2)            AS default_rate_pct,
    ROUND(SUM(net_loss) / 1e6, 1)              AS net_loss_mn
FROM loans
GROUP BY grade, term_months, purpose
HAVING COUNT(*) >= 1000
ORDER BY net_loss_mn DESC
LIMIT 15;

/* ---------- Q8: Policy simulation — what if we stop approving the riskiest segment? ----------
   Scenario: decline 60-month loans in grades E, F, G                                        */
SELECT
    CASE WHEN term_months = 60 AND grade IN ('E','F','G') THEN 'Declined under new policy'
         ELSE 'Still approved' END                       AS policy_bucket,
    COUNT(*)                                             AS loans,
    ROUND(COUNT(*) / SUM(COUNT(*)) OVER () * 100, 1)     AS share_of_volume_pct,
    ROUND(AVG(is_default) * 100, 2)                      AS default_rate_pct,
    ROUND(SUM(net_loss) / 1e6, 1)                        AS net_loss_mn,
    ROUND(SUM(net_loss) / SUM(SUM(net_loss)) OVER () * 100, 1) AS share_of_loss_pct
FROM loans
GROUP BY policy_bucket;
