Data Engineer Assessment - Subscription Revenue Modeling
Project Description

This project focused on modeling the monthly evolution of ARR (Annual Recurring Revenue) for a subscription-based client using SQL and PostgreSQL. The approach was inspired by dbt best practices but implemented entirely with SQL, without using dbt or any external tools. The goal was to reflect how subscription ARR behaves over time, considering new subscriptions, upgrades, downgrades, churn, and reactivations.

Delivered Files

clean_subscriptions.csv : cleaned and normalized subscription data

subscription_monthly.csv : monthly ARR per account with ARR change categories

scripts/ : SQL scripts used for data cleaning and modeling

README.md : project documentation (this file)

Assumptions and Decisions

Subscriptions with ARR less than $0.01 were considered $0, representing free subscriptions.

Inconsistent dates were corrected using the subscription_deal_close_date column.

Monthly ARR was assigned only to months where the subscription was active (from subscription_start_date to subscription_end_date).

ARR change categories were defined as follows:

New: revenue appears for the first time for an account

No-change: total ARR remains the same as the previous month

Upgrade: ARR increases compared to the previous month

Downgrade: ARR decreases compared to the previous month

Churn: ARR drops to zero after being positive

Reactivation: ARR becomes positive again after being zero

Step-by-Step Process

Raw Data Loading

The provided CSV (subscriptions.csv) was loaded into PostgreSQL using COPY or \copy.

All rows were verified to ensure proper loading.

Data Cleaning (clean_subscriptions)

ARR values were normalized (normalized_arr), replacing free subscriptions with $1e-9.

Inconsistent dates were corrected using subscription_deal_close_date.

The clean_subscriptions table was created with all necessary columns for monthly modeling.

Monthly Model Preparation (subscription_monthly)

A series of months was generated for each active subscription using generate_series and DATE_TRUNC.

Active ARR per month was calculated by summing all active subscriptions per account.

The prev_arr column was created using LAG() to determine the previous month's ARR.

ARR change categories (arr_change_category) were assigned based on business rules.

The final table subscription_monthly_final included: account_id, month, active_arr, prev_arr, and arr_change_category.

Data Verification and Exploration

Queries were run to check total monthly ARR, number of active accounts per month, and ARR changes by category.

Categories were verified to be correctly assigned according to the rules.

Answers to Assessment Questions

Date	Active ARR	ARR Change Category
2023-09-01 00:00:00-06	48182.4	Upgrade
2024-01-01 00:00:00-06	18900	No-change
2025-12-01 00:00:00-06	18900	No-change

Total ARR for the client in December 2025: 18900 USD

Graph Generation (Optional for Video)

A chart of total monthly ARR was created using Python (pandas and matplotlib) to visualize ARR behavior over time.

Project Organization for Submission

DataEngineerAssessment/
├─ data/                 ← Original CSV
├─ output/               ← Final CSV tables
│   ├─ clean_subscriptions.csv
│   └─ subscription_monthly.csv
├─ scripts/              ← SQL scripts used
└─ README.md