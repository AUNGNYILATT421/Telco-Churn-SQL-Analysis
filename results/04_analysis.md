### Q1. What is the overall churn rate, and how much monthly revenue left with churned customers?

| customers | churned | churn_rate_pct | total_monthly_revenue | monthly_revenue_lost | revenue_lost_pct |
|---|---|---|---|---|---|
| 7043 | 1869 | 26.5 | 456117.0 | 139131.0 | 30.5 |

### Q2. How does churn differ by contract type?

| contract | customers | churn_rate_pct | avg_monthly_charge | monthly_revenue_lost |
|---|---|---|---|---|
| Month-to-month | 3875 | 42.7 | 66.4 | 120847.0 |
| One year | 1473 | 11.3 | 65.05 | 14118.0 |
| Two year | 1695 | 2.8 | 60.77 | 4165.0 |

### Q3. When in the customer lifecycle does churn happen? (tenure bands)

| tenure_band | customers | churned | churn_rate_pct | share_of_all_churn_pct |
|---|---|---|---|---|
| 1) 0-5 months | 1371 | 744 | 54.3 | 39.8 |
| 2) 6-11 months | 698 | 255 | 36.5 | 13.6 |
| 3) 12-23 months | 1047 | 309 | 29.5 | 16.5 |
| 4) 24-47 months | 1624 | 339 | 20.9 | 18.1 |
| 5) 48+ months | 2303 | 222 | 9.6 | 11.9 |

### Q4. Do customers with Tech Support churn less? (internet customers only, split by contract so the result is not just a contract effect)

| contract | customers | churn_with_support_pct | churn_without_support_pct | gap_pct_points |
|---|---|---|---|---|
| Month-to-month | 3351 | 30.7 | 50.4 | 19.7 |
| One year | 1109 | 13.6 | 14.7 | 1.1 |
| Two year | 1057 | 3.5 | 5.9 | 2.4 |

### Q5. Which payment methods have the highest churn?

| payment_method | customers | churn_rate_pct | churn_rank |
|---|---|---|---|
| Electronic check | 2365 | 45.3 | 1 |
| Mailed check | 1612 | 19.1 | 2 |
| Bank transfer (automatic) | 1544 | 16.7 | 3 |
| Credit card (automatic) | 1522 | 15.2 | 4 |

### Q6. Does having more add-on services keep customers longer? (internet customers)

| addons | customers | churn_rate_pct |
|---|---|---|
| 0 | 693 | 52.2 |
| 1 | 966 | 45.8 |
| 2 | 1033 | 35.8 |
| 3 | 1118 | 27.4 |
| 4 | 852 | 22.3 |
| 5 | 571 | 12.4 |
| 6 | 284 | 5.3 |

### Q7. Which segments account for most of the lost revenue? (Pareto view)

| contract | internet_type | customers | churn_rate_pct | monthly_revenue_lost | cumulative_share_pct |
|---|---|---|---|---|---|
| Month-to-month | Fiber optic | 2128 | 54.6 | 100482.0 | 72.2 |
| Month-to-month | DSL | 1223 | 32.2 | 18367.0 | 85.4 |
| One year | Fiber optic | 539 | 19.3 | 10572.0 | 93.0 |
| One year | DSL | 570 | 9.3 | 3356.0 | 95.4 |
| Two year | Fiber optic | 429 | 7.2 | 3246.0 | 97.8 |
| Month-to-month | No internet | 524 | 18.9 | 1998.0 | 99.2 |
| Two year | DSL | 628 | 1.9 | 806.0 | 99.8 |
| One year | No internet | 364 | 2.5 | 190.0 | 99.9 |
| Two year | No internet | 638 | 0.8 | 114.0 | 100.0 |

### Q8. Retention target list: active customers who match the highest-risk profile (month-to-month, fiber, no tech support, first year).

| active_customers_at_risk | monthly_revenue_at_risk | avg_monthly_charge | historical_churn_rate_pct |
|---|---|---|---|
| 227 | 17945.0 | 79.05 | 71.6 |

