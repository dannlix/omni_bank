CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_monthly_account_volume 
ON analytics.mv_monthly_account_volume (account_id, month);

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT 
    DATE_TRUNC('month', tx_timestamp) AS month,
    COUNT(transaction_id) AS source_tx_count,
    SUM(amount) AS source_gross_volume
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY month ASC;
SELECT 
    month,
    SUM(tx_count) AS materialized_tx_count,
    SUM(gross_volume) AS materialized_gross_volume
FROM analytics.mv_monthly_account_volume
GROUP BY month
ORDER BY month ASC;

WITH source_agg AS (
    SELECT 
        DATE_TRUNC('month', tx_timestamp) AS month,
        COUNT(transaction_id) AS total_events,
        SUM(amount) AS total_volume
    FROM core.transactions
    GROUP BY DATE_TRUNC('month', tx_timestamp)
),
mv_agg AS (
    SELECT 
        month,
        SUM(tx_count) AS total_events,
        SUM(gross_volume) AS total_volume
    FROM analytics.mv_monthly_account_volume
    GROUP BY month
)
SELECT 
    s.month,
    s.total_events AS source_events,
    m.total_events AS materialized_events,
    s.total_volume AS source_volume,
    m.total_volume AS materialized_volume,
    (s.total_events = m.total_events AND s.total_volume = m.total_volume) AS is_reconciled
FROM source_agg s
FULL OUTER JOIN mv_agg m ON s.month = m.month
ORDER BY s.month ASC;