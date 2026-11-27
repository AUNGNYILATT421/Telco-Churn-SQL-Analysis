### Q1. Row counts: every customer should have exactly one account row.

| customers | accounts | distinct_ids | service_rows |
|---|---|---|---|
| 7043 | 7043 | 7043 | 29202 |

### Q2. Orphans: account or service rows without a matching customer (expect 0).

| table_name | orphan_rows |
|---|---|
| accounts | 0 |
| customer_services | 0 |

### Q3. Customers whose TotalCharges was blank in the raw file (tenure = 0).

| zero_tenure_customers | with_zero_total_charges |
|---|---|
| 11 | 11 |

### Q4. Consistency: total charges should be close to tenure x monthly charge. Flags accounts that differ by more than 25% (price changes are normal, large gaps would point to bad data).

| checked_accounts | over_25pct_gap |
|---|---|
| 7032 | 27 |

### Q5. Internet add-ons should only exist for customers who have internet (expect 0).

| addons_without_internet |
|---|
| 0 |

