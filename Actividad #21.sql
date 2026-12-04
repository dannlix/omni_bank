CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT 
    a.account_id,
    a.customer_id,
    a.account_type,
    a.currency,
    a.status,
    a.balance,
    COALESCE(COUNT(t.transaction_id), 0) AS total_tx_count,
    COALESCE(SUM(t.amount), 0.00) AS gross_volume
FROM core.accounts a
LEFT JOIN core.transactions t 
    ON a.account_id = t.account_id
GROUP BY 
    a.account_id,
    a.customer_id,
    a.account_type,
    a.currency,
    a.status,
    a.balance;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT 
    t.account_id,
    DATE_TRUNC('month', t.tx_timestamp) AS month,
    COUNT(t.transaction_id) AS tx_count,
    SUM(t.amount) AS gross_volume
FROM core.transactions t
GROUP BY 
    t.account_id,
    DATE_TRUNC('month', t.tx_timestamp)
WITH DATA;

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_monthly_account_volume 
ON analytics.mv_monthly_account_volume (account_id, month);

SELECT 
    account_id,
    account_type,
    status,
    total_tx_count,
    gross_volume
FROM analytics.vw_customer_activity
ORDER BY account_id ASC;
SELECT 
    account_id,
    month,
    tx_count,
    gross_volume
FROM analytics.mv_monthly_account_volume
ORDER BY account_id ASC, month ASC;

SELECT 
    SUM(tx_count) AS total_materialized_events,
    SUM(gross_volume) AS total_materialized_volume
FROM analytics.mv_monthly_account_volume;

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;