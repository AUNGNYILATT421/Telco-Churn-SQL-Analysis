-- 01_schema.sql
-- Normalised schema: the flat CSV is split into three tables.
--   customers         one row per customer (demographics)
--   accounts          one row per customer (contract, billing, churn)
--   customer_services one row per customer per service (long format)

DROP TABLE IF EXISTS customer_services;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS staging_raw;

-- Raw CSV lands here as text, exactly as it appears in the file.
CREATE TABLE staging_raw (
    customerID       TEXT,
    gender           TEXT,
    SeniorCitizen    TEXT,
    Partner          TEXT,
    Dependents       TEXT,
    tenure           TEXT,
    PhoneService     TEXT,
    MultipleLines    TEXT,
    InternetService  TEXT,
    OnlineSecurity   TEXT,
    OnlineBackup     TEXT,
    DeviceProtection TEXT,
    TechSupport      TEXT,
    StreamingTV      TEXT,
    StreamingMovies  TEXT,
    Contract         TEXT,
    PaperlessBilling TEXT,
    PaymentMethod    TEXT,
    MonthlyCharges   TEXT,
    TotalCharges     TEXT,
    Churn            TEXT
);

CREATE TABLE customers (
    customer_id    TEXT PRIMARY KEY,
    gender         TEXT    NOT NULL CHECK (gender IN ('Male', 'Female')),
    senior_citizen INTEGER NOT NULL CHECK (senior_citizen IN (0, 1)),
    has_partner    INTEGER NOT NULL CHECK (has_partner IN (0, 1)),
    has_dependents INTEGER NOT NULL CHECK (has_dependents IN (0, 1))
);

CREATE TABLE accounts (
    customer_id       TEXT PRIMARY KEY REFERENCES customers (customer_id),
    tenure_months     INTEGER NOT NULL CHECK (tenure_months >= 0),
    contract          TEXT    NOT NULL,
    paperless_billing INTEGER NOT NULL CHECK (paperless_billing IN (0, 1)),
    payment_method    TEXT    NOT NULL,
    monthly_charges   REAL    NOT NULL CHECK (monthly_charges > 0),
    total_charges     REAL    NOT NULL CHECK (total_charges >= 0),
    churned           INTEGER NOT NULL CHECK (churned IN (0, 1))
);

CREATE TABLE customer_services (
    customer_id TEXT NOT NULL REFERENCES customers (customer_id),
    service     TEXT NOT NULL,
    detail      TEXT NOT NULL,  -- e.g. 'Fiber optic', 'DSL', 'Yes'
    PRIMARY KEY (customer_id, service)
);

CREATE INDEX idx_accounts_contract ON accounts (contract);
CREATE INDEX idx_services_service  ON customer_services (service);
