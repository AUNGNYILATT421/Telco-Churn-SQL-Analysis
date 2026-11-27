-- 02_load_clean.sql
-- Moves data from staging_raw into the clean tables.
-- Cleaning rules:
--   * trim whitespace from every field
--   * Yes/No flags become 1/0
--   * 11 new customers (tenure = 0) have a blank TotalCharges because they
--     have not been billed yet, so it is set to 0 instead of being dropped
--   * only services the customer actually has are stored in customer_services

-- Remove the CSV header row if the import kept it.
DELETE FROM staging_raw WHERE customerID = 'customerID';

INSERT INTO customers (customer_id, gender, senior_citizen, has_partner, has_dependents)
SELECT TRIM(customerID),
       TRIM(gender),
       CAST(TRIM(SeniorCitizen) AS INTEGER),
       CASE TRIM(Partner)    WHEN 'Yes' THEN 1 ELSE 0 END,
       CASE TRIM(Dependents) WHEN 'Yes' THEN 1 ELSE 0 END
FROM staging_raw;

INSERT INTO accounts (customer_id, tenure_months, contract, paperless_billing,
                      payment_method, monthly_charges, total_charges, churned)
SELECT TRIM(customerID),
       CAST(TRIM(tenure) AS INTEGER),
       TRIM(Contract),
       CASE TRIM(PaperlessBilling) WHEN 'Yes' THEN 1 ELSE 0 END,
       TRIM(PaymentMethod),
       CAST(TRIM(MonthlyCharges) AS REAL),
       CASE WHEN TRIM(TotalCharges) = '' THEN 0
            ELSE CAST(TRIM(TotalCharges) AS REAL) END,
       CASE TRIM(Churn) WHEN 'Yes' THEN 1 ELSE 0 END
FROM staging_raw;

-- Unpivot the 9 service columns into one row per customer per service.
INSERT INTO customer_services (customer_id, service, detail)
SELECT customer_id, service, detail
FROM (
    SELECT TRIM(customerID) AS customer_id, 'Phone'             AS service, TRIM(PhoneService)     AS detail FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Multiple Lines',    TRIM(MultipleLines)    FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Internet',          TRIM(InternetService)  FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Online Security',   TRIM(OnlineSecurity)   FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Online Backup',     TRIM(OnlineBackup)     FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Device Protection', TRIM(DeviceProtection) FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Tech Support',      TRIM(TechSupport)      FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Streaming TV',      TRIM(StreamingTV)      FROM staging_raw
    UNION ALL SELECT TRIM(customerID), 'Streaming Movies',  TRIM(StreamingMovies)  FROM staging_raw
)
WHERE detail NOT IN ('No', 'No internet service', 'No phone service');

DROP TABLE staging_raw;
