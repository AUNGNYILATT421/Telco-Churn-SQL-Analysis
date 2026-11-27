-- 04_analysis.sql
-- Business questions about churn, customer support and revenue.
-- "Monthly revenue lost" = sum of monthly_charges for churned customers.

-- Q1. What is the overall churn rate, and how much monthly revenue left with churned customers?
SELECT COUNT(*)                                                  AS customers,
       SUM(churned)                                              AS churned,
       ROUND(100.0 * AVG(churned), 1)                            AS churn_rate_pct,
       ROUND(SUM(monthly_charges), 0)                            AS total_monthly_revenue,
       ROUND(SUM(CASE WHEN churned = 1 THEN monthly_charges END), 0) AS monthly_revenue_lost,
       ROUND(100.0 * SUM(CASE WHEN churned = 1 THEN monthly_charges END)
             / SUM(monthly_charges), 1)                          AS revenue_lost_pct
FROM accounts;

-- Q2. How does churn differ by contract type?
SELECT contract,
       COUNT(*)                                    AS customers,
       ROUND(100.0 * AVG(churned), 1)              AS churn_rate_pct,
       ROUND(AVG(monthly_charges), 2)              AS avg_monthly_charge,
       ROUND(SUM(CASE WHEN churned = 1 THEN monthly_charges END), 0) AS monthly_revenue_lost
FROM accounts
GROUP BY contract
ORDER BY churn_rate_pct DESC;

-- Q3. When in the customer lifecycle does churn happen? (tenure bands)
WITH banded AS (
    SELECT churned,
           CASE WHEN tenure_months < 6  THEN '1) 0-5 months'
                WHEN tenure_months < 12 THEN '2) 6-11 months'
                WHEN tenure_months < 24 THEN '3) 12-23 months'
                WHEN tenure_months < 48 THEN '4) 24-47 months'
                ELSE                         '5) 48+ months' END AS tenure_band
    FROM accounts
)
SELECT tenure_band,
       COUNT(*)                                          AS customers,
       SUM(churned)                                      AS churned,
       ROUND(100.0 * AVG(churned), 1)                    AS churn_rate_pct,
       ROUND(100.0 * SUM(churned) / SUM(SUM(churned)) OVER (), 1) AS share_of_all_churn_pct
FROM banded
GROUP BY tenure_band
ORDER BY tenure_band;

-- Q4. Do customers with Tech Support churn less? (internet customers only,
--     split by contract so the result is not just a contract effect)
WITH internet_customers AS (
    SELECT a.customer_id, a.contract, a.churned,
           EXISTS (SELECT 1 FROM customer_services s
                   WHERE s.customer_id = a.customer_id
                     AND s.service = 'Tech Support') AS has_tech_support
    FROM accounts a
    WHERE EXISTS (SELECT 1 FROM customer_services s
                  WHERE s.customer_id = a.customer_id AND s.service = 'Internet')
)
SELECT contract,
       COUNT(*)                                                         AS customers,
       ROUND(100.0 * AVG(CASE WHEN has_tech_support = 1 THEN churned END), 1) AS churn_with_support_pct,
       ROUND(100.0 * AVG(CASE WHEN has_tech_support = 0 THEN churned END), 1) AS churn_without_support_pct,
       ROUND(100.0 * AVG(CASE WHEN has_tech_support = 0 THEN churned END)
           - 100.0 * AVG(CASE WHEN has_tech_support = 1 THEN churned END), 1) AS gap_pct_points
FROM internet_customers
GROUP BY contract
ORDER BY CASE contract WHEN 'Month-to-month' THEN 1 WHEN 'One year' THEN 2 ELSE 3 END;

-- Q5. Which payment methods have the highest churn?
SELECT payment_method,
       COUNT(*)                       AS customers,
       ROUND(100.0 * AVG(churned), 1) AS churn_rate_pct,
       RANK() OVER (ORDER BY AVG(churned) DESC) AS churn_rank
FROM accounts
GROUP BY payment_method
ORDER BY churn_rank;

-- Q6. Does having more add-on services keep customers longer? (internet customers)
WITH addon_counts AS (
    SELECT a.customer_id, a.churned,
           COUNT(s.service) AS addons
    FROM accounts a
    JOIN customer_services i
      ON i.customer_id = a.customer_id AND i.service = 'Internet'
    LEFT JOIN customer_services s
      ON s.customer_id = a.customer_id
     AND s.service IN ('Online Security', 'Online Backup', 'Device Protection',
                       'Tech Support', 'Streaming TV', 'Streaming Movies')
    GROUP BY a.customer_id, a.churned
)
SELECT addons,
       COUNT(*)                       AS customers,
       ROUND(100.0 * AVG(churned), 1) AS churn_rate_pct
FROM addon_counts
GROUP BY addons
ORDER BY addons;

-- Q7. Which segments account for most of the lost revenue? (Pareto view)
WITH segments AS (
    SELECT a.contract,
           COALESCE(i.detail, 'No internet') AS internet_type,
           SUM(CASE WHEN a.churned = 1 THEN a.monthly_charges ELSE 0 END) AS revenue_lost,
           COUNT(*)                          AS customers,
           ROUND(100.0 * AVG(a.churned), 1)  AS churn_rate_pct
    FROM accounts a
    LEFT JOIN customer_services i
      ON i.customer_id = a.customer_id AND i.service = 'Internet'
    GROUP BY a.contract, internet_type
)
SELECT contract,
       internet_type,
       customers,
       churn_rate_pct,
       ROUND(revenue_lost, 0) AS monthly_revenue_lost,
       ROUND(100.0 * SUM(revenue_lost) OVER (ORDER BY revenue_lost DESC
                                             ROWS UNBOUNDED PRECEDING)
             / SUM(revenue_lost) OVER (), 1) AS cumulative_share_pct
FROM segments
ORDER BY revenue_lost DESC;

-- Q8. Retention target list: active customers who match the highest-risk
--     profile (month-to-month, fiber, no tech support, first year).
WITH at_risk AS (
    SELECT a.customer_id, a.tenure_months, a.monthly_charges, a.payment_method
    FROM accounts a
    JOIN customer_services i
      ON i.customer_id = a.customer_id
     AND i.service = 'Internet' AND i.detail = 'Fiber optic'
    WHERE a.churned = 0
      AND a.contract = 'Month-to-month'
      AND a.tenure_months < 12
      AND NOT EXISTS (SELECT 1 FROM customer_services t
                      WHERE t.customer_id = a.customer_id
                        AND t.service = 'Tech Support')
)
SELECT COUNT(*)                        AS active_customers_at_risk,
       ROUND(SUM(monthly_charges), 0)  AS monthly_revenue_at_risk,
       ROUND(AVG(monthly_charges), 2)  AS avg_monthly_charge,
       (SELECT ROUND(100.0 * AVG(a.churned), 1)
        FROM accounts a
        JOIN customer_services i
          ON i.customer_id = a.customer_id
         AND i.service = 'Internet' AND i.detail = 'Fiber optic'
        WHERE a.contract = 'Month-to-month' AND a.tenure_months < 12
          AND NOT EXISTS (SELECT 1 FROM customer_services t
                          WHERE t.customer_id = a.customer_id
                            AND t.service = 'Tech Support')) AS historical_churn_rate_pct
FROM at_risk;
