CREATE TABLE raw_subscriptions (
    account_id INT,
    subscription_id TEXT,
    subscription_quantity INT,
    subscription_deal_close_date DATE,
    subscription_product_line TEXT,
    subscription_status TEXT,
    subscription_start_date DATE,
    subscription_end_date DATE,
    subscription_arr_usd NUMERIC
);

SELECT current_database();

COPY raw_subscriptions
FROM 'C:/Users/ADMIN/Desktop/DataEngineerAssessment/data/subscriptions.csv'
DELIMITER ','
CSV HEADER;

SELECT COUNT(*) AS total_filas FROM raw_subscriptions;

SELECT *
FROM raw_subscriptions
LIMIT 10;

CREATE TABLE clean_subscriptions AS
SELECT *
FROM raw_subscriptions
WHERE subscription_start_date <= subscription_end_date;

ALTER TABLE clean_subscriptions
ADD COLUMN normalized_arr NUMERIC;

UPDATE clean_subscriptions
SET normalized_arr = 
    CASE 
        WHEN subscription_arr_usd < 0.01 THEN 0
        ELSE subscription_arr_usd
    END;

SELECT subscription_id, subscription_arr_usd, normalized_arr
FROM clean_subscriptions
LIMIT 10;


UPDATE clean_subscriptions
SET subscription_start_date = subscription_end_date
WHERE subscription_start_date > subscription_end_date;


UPDATE clean_subscriptions
SET subscription_start_date = subscription_deal_close_date
WHERE subscription_start_date IS NULL;

UPDATE clean_subscriptions
SET subscription_end_date = subscription_deal_close_date
WHERE subscription_end_date IS NULL;



WITH months AS (
    SELECT account_id,
           subscription_id,
           normalized_arr,
           subscription_start_date,
           subscription_end_date,
           DATE_TRUNC('month', subscription_start_date) + (interval '1 month' * generate_series(0,
               EXTRACT(YEAR FROM subscription_end_date) * 12 + EXTRACT(MONTH FROM subscription_end_date)
             - EXTRACT(YEAR FROM subscription_start_date) * 12 - EXTRACT(MONTH FROM subscription_start_date)
           )) AS month
    FROM clean_subscriptions
)
SELECT *
FROM months
ORDER BY account_id, month
LIMIT 20;




CREATE TABLE subscription_monthly AS
WITH months AS (
    SELECT account_id,
           subscription_id,
           normalized_arr,
           DATE_TRUNC('month', subscription_start_date) + (interval '1 month' * generate_series(0,
               EXTRACT(YEAR FROM subscription_end_date) * 12 + EXTRACT(MONTH FROM subscription_end_date)
             - EXTRACT(YEAR FROM subscription_start_date) * 12 - EXTRACT(MONTH FROM subscription_start_date)
           )) AS month
    FROM clean_subscriptions
)
SELECT account_id,
       month,
       SUM(normalized_arr) AS active_arr
FROM months
GROUP BY account_id, month
ORDER BY account_id, month;


ALTER TABLE subscription_monthly ADD COLUMN prev_arr NUMERIC;

UPDATE subscription_monthly s
SET prev_arr = sub.prev_arr
FROM (
    SELECT account_id, month,
           LAG(active_arr) OVER (PARTITION BY account_id ORDER BY month) AS prev_arr
    FROM subscription_monthly
) sub
WHERE s.account_id = sub.account_id AND s.month = sub.month;

ALTER TABLE subscription_monthly ADD COLUMN arr_change_category TEXT;

UPDATE subscription_monthly s
SET arr_change_category = CASE
    WHEN active_arr > 0 AND prev_arr IS NULL THEN 'New'
    WHEN active_arr = 0 AND prev_arr > 0 THEN 'Churn'
    WHEN active_arr > prev_arr THEN 'Upgrade'
    WHEN active_arr < prev_arr THEN 'Downgrade'
    WHEN active_arr > 0 AND prev_arr = 0 THEN 'Reactivation'
    ELSE 'No-change'
END;

SELECT *
FROM subscription_monthly
ORDER BY account_id, month
LIMIT 20;