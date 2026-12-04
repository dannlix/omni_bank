
WITH monthly_account_volume AS (
    SELECT 
        account_id,
        DATE_TRUNC('month', tx_timestamp) AS observed_month,
        SUM(amount) AS monthly_volume,
        COUNT(transaction_id) AS total_events
    FROM transactions
    GROUP BY 
        account_id,
        DATE_TRUNC('month', tx_timestamp)
)
SELECT 
    account_id,
    observed_month,
    monthly_volume,
    total_events,
    LAG(observed_month) OVER (
        PARTITION BY account_id
        ORDER BY observed_month ASC
    ) AS prev_observed_month,
    LAG(monthly_volume) OVER (
        PARTITION BY account_id
        ORDER BY observed_month ASC
    ) AS prev_observed_volume,
    monthly_volume - LAG(monthly_volume) OVER (
        PARTITION BY account_id
        ORDER BY observed_month ASC
    ) AS volume_change
FROM monthly_account_volume
ORDER BY 
    account_id ASC,
    observed_month ASC;


SELECT 
    DATE_TRUNC('month', tx_timestamp) AS observed_month,
    COUNT(DISTINCT account_id) AS active_accounts_count,
    COUNT(*) AS group_count,
    SUM(amount) AS total_month_volume
FROM transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY observed_month ASC;