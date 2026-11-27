-- 03_data_quality.sql
-- Checks run after loading. Every check should come back as expected
-- before any analysis is trusted.

-- Q1. Row counts: every customer should have exactly one account row.
SELECT (SELECT COUNT(*) FROM customers)                    AS customers,
       (SELECT COUNT(*) FROM accounts)                     AS accounts,
       (SELECT COUNT(DISTINCT customer_id) FROM customers) AS distinct_ids,
       (SELECT COUNT(*) FROM customer_services)            AS service_rows;

-- Q2. Orphans: account or service rows without a matching customer (expect 0).
SELECT 'accounts' AS table_name, COUNT(*) AS orphan_rows
FROM accounts a LEFT JOIN customers c ON c.customer_id = a.customer_id
WHERE c.customer_id IS NULL
UNION ALL
SELECT 'customer_services', COUNT(*)
FROM customer_services s LEFT JOIN customers c ON c.customer_id = s.customer_id
WHERE c.customer_id IS NULL;

-- Q3. Customers whose TotalCharges was blank in the raw file (tenure = 0).
SELECT COUNT(*) AS zero_tenure_customers,
       SUM(total_charges = 0) AS with_zero_total_charges
FROM accounts
WHERE tenure_months = 0;

-- Q4. Consistency: total charges should be close to tenure x monthly charge.
--     Flags accounts that differ by more than 25% (price changes are normal,
--     large gaps would point to bad data).
SELECT COUNT(*) AS checked_accounts,
       SUM(ABS(total_charges - tenure_months * monthly_charges)
           > 0.25 * tenure_months * monthly_charges) AS over_25pct_gap
FROM accounts
WHERE tenure_months > 0;

-- Q5. Internet add-ons should only exist for customers who have internet (expect 0).
SELECT COUNT(*) AS addons_without_internet
FROM customer_services s
WHERE s.service IN ('Online Security', 'Online Backup', 'Device Protection',
                    'Tech Support', 'Streaming TV', 'Streaming Movies')
  AND NOT EXISTS (SELECT 1 FROM customer_services i
                  WHERE i.customer_id = s.customer_id AND i.service = 'Internet');
