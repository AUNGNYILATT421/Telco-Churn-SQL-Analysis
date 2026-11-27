# Telco Customer Churn: SQL Analysis

A SQL project that loads 7,043 telecom customer records into a relational database, checks the data quality, and answers business questions about churn, customer support and lost revenue.

**Tools:** SQL (SQLite 3.46), Bash, Python (only to export query results to Markdown)
**Dataset:** [IBM Telco Customer Churn](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) (7,043 customers, 21 columns)

---

## Project Goal

I wanted to practise SQL on a realistic customer dataset and answer questions a customer-experience or retention team would ask:

- How many customers leave, and how much monthly revenue leaves with them?
- When in the customer lifecycle does churn happen?
- Do customers who use tech support stay longer?
- Which customer segments make up most of the lost revenue?
- Which active customers should a retention team contact first?

## How I Built It

1. **Schema design ([01_schema.sql](sql/01_schema.sql)):** I split the flat CSV into three tables: `customers`, `accounts` and `customer_services`. I added primary keys, foreign keys and `CHECK` constraints so bad values are rejected on load.
2. **Loading and cleaning ([02_load_clean.sql](sql/02_load_clean.sql)):** I imported the raw CSV into a text-only staging table, then trimmed fields, converted Yes/No to 1/0, and set the 11 blank `TotalCharges` values (customers with 0 months of tenure who had not yet been billed) to 0. I unpivoted the 9 service columns into one row per customer per service with `UNION ALL`.
3. **Data quality checks ([03_data_quality.sql](sql/03_data_quality.sql)):** I checked row counts, orphan rows, blank values, whether total charges match tenure × monthly charge, and whether any customer has internet add-ons without internet.
4. **Analysis ([04_analysis.sql](sql/04_analysis.sql)):** I wrote 8 business queries using `JOIN`s, CTEs, `CASE`, `EXISTS` subqueries and window functions (`RANK`, running totals with `SUM() OVER`).

### SQL concepts used

| Concept | Where |
| --- | --- |
| Normalisation, keys, constraints | `01_schema.sql` |
| Staging table, type casting, `UNION ALL` unpivot | `02_load_clean.sql` |
| `LEFT JOIN` orphan checks, `NOT EXISTS` | `03_data_quality.sql` |
| CTEs, `CASE` bucketing, conditional aggregation | Q3, Q4, Q6 |
| Window functions: `RANK()`, `SUM() OVER ()`, running totals | Q3, Q5, Q7 |
| Correlated `EXISTS` subqueries | Q4, Q8 |

## Data Quality Results

| Check | Result |
| --- | --- |
| Customers / accounts / distinct IDs | 7,043 / 7,043 / 7,043 |
| Orphan rows | 0 |
| Blank `TotalCharges` (tenure = 0) | 11, set to 0 |
| Total charges more than 25% away from tenure × monthly charge | 27 of 7,032 (0.4%), kept, since price changes over time are normal |
| Internet add-ons without internet service | 0 |

## Key Findings

Full result tables are in [results/04_analysis.md](results/04_analysis.md).

| # | Question | Finding |
| --- | --- | --- |
| Q1 | Overall churn | **26.5%** of customers churned (1,869), taking **30.5%** of monthly revenue ($139K of $456K). |
| Q2 | Contract type | Month-to-month customers churn at **42.7%**, compared with 11.3% for one-year and 2.8% for two-year contracts. |
| Q3 | Lifecycle | **54.3%** of customers in their first 6 months churned. This group makes up 39.8% of all churn. |
| Q4 | Tech support | Among month-to-month internet customers, churn is **30.7% with tech support vs 50.4% without**. On longer contracts the gap is small (1–2 points). |
| Q5 | Payment method | Electronic check users churn at **45.3%**, about 3× the rate of automatic payment users (15–17%). |
| Q6 | Add-on services | Churn falls steadily as add-ons increase: 52.2% with none, 5.3% with all six. |
| Q7 | Lost revenue | Month-to-month fiber customers alone account for **72%** of lost monthly revenue. |
| Q8 | Retention list | **227 active customers** ($17.9K monthly revenue) match a profile that churned at **71.6%** in the past: month-to-month, fiber, no tech support, under 12 months. |

## Recommendations

- **Focus on onboarding in the first 6 months**, when 40% of churn happens.
- **Offer tech support to new month-to-month customers.** This is where the churn gap is largest (about 20 points).
- **Encourage automatic payment and longer contracts**, for example with a small discount for switching away from electronic check.
- **Start with the 227 at-risk customers in Q8** as a pilot retention list.

**Limitation:** these are correlations, not causes. For example, customers who choose tech support may already be more engaged. An A/B test, such as offering free tech support to half of the new month-to-month customers, would be needed to measure the real effect.

## How to Run

Requires `sqlite3` (3.33 or newer) and Python 3.

```bash
./run_all.sh
```

This builds `telco_churn.db` from the CSV, runs every query, and writes the results to [results/](results/).

To explore the data yourself:

```bash
sqlite3 telco_churn.db
sqlite> .mode box
sqlite> SELECT contract, ROUND(100.0 * AVG(churned), 1) AS churn_pct FROM accounts GROUP BY contract;
```

## Project Structure

```
├── data/telco_customer_churn.csv   raw dataset
├── sql/
│   ├── 01_schema.sql               tables, keys, constraints
│   ├── 02_load_clean.sql           staging → clean tables
│   ├── 03_data_quality.sql         data integrity checks
│   └── 04_analysis.sql             8 business questions
├── results/                        query outputs (Markdown)
└── run_all.sh                      builds the database and runs everything
```
