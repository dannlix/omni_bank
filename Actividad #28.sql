
WITH stg_raw_deliveries AS (
    SELECT * FROM (VALUES
        ('EXT-1001', '11111111-1111-1111-1111-111111111001'::UUID, 'DEPOSIT'::core.tipo_transaccion, 100.00, '2024-09-01 10:00:00+00'::TIMESTAMPTZ, 1),
        ('EXT-1001', '11111111-1111-1111-1111-111111111001'::UUID, 'DEPOSIT'::core.tipo_transaccion, 100.00, '2024-09-01 10:00:05+00'::TIMESTAMPTZ, 2), 
        ('EXT-1002', '11111111-1111-1111-1111-111111111001'::UUID, 'WITHDRAWAL'::core.tipo_transaccion, 50.00, '2024-09-02 12:00:00+00'::TIMESTAMPTZ, 1)
    ) AS t(external_tx_id, account_id, tx_type, amount, received_at, retry_attempt)
),
deduplicated_deliveries AS (
    SELECT 
        external_tx_id,
        account_id,
        tx_type,
        amount,
        received_at,
        retry_attempt,
        ROW_NUMBER() OVER (
            PARTITION BY external_tx_id 
            ORDER BY retry_attempt ASC, received_at ASC
        ) AS rn
    FROM stg_raw_deliveries
)
SELECT 
    external_tx_id,
    account_id,
    tx_type,
    amount,
    received_at,
    retry_attempt AS intento_conservado
FROM deduplicated_deliveries
WHERE rn = 1;


CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT 
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount AS gross_amount,
    core.fn_signed_amount(t.tx_type, t.amount) AS net_recorded_amount,
    t.created_at AS tx_timestamp,

    COUNT(*) OVER (
        PARTITION BY t.account_id
        ORDER BY t.created_at
        RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW
    ) AS events_last_72h,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.created_at
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_gross_volume
FROM core.transactions t;

WITH customer_accounts_agg AS (
    SELECT 
        c.customer_id,
        c.full_name,
        COUNT(a.account_id) AS distinct_accounts_count,
        COALESCE(SUM(a.balance), 0) AS total_stored_balance
    FROM core.customers c
    LEFT JOIN core.accounts a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.full_name
),
account_flow_agg AS (
    SELECT 
        a.customer_id,
        COUNT(f.transaction_id) AS total_recorded_events,
        COALESCE(SUM(f.gross_amount), 0) AS total_gross_volume,
        COALESCE(SUM(f.net_recorded_amount), 0) AS total_net_recorded_flow
    FROM core.accounts a
    JOIN analytics.vw_account_recorded_flow f ON a.account_id = f.account_id
    GROUP BY a.customer_id
)
SELECT 
    ca.customer_id,
    ca.full_name,
    ca.distinct_accounts_count,
    COALESCE(fa.total_recorded_events, 0) AS total_recorded_events,
    COALESCE(fa.total_gross_volume, 0) AS total_gross_volume,
    COALESCE(fa.total_net_recorded_flow, 0) AS total_net_recorded_flow,
    ca.total_stored_balance
FROM customer_accounts_agg ca
LEFT JOIN account_flow_agg fa ON ca.customer_id = fa.customer_id
ORDER BY ca.full_name;

SELECT 
    f.transaction_id,
    f.account_id,
    f.tx_type,
    f.gross_amount,
    f.net_recorded_amount,
    f.tx_timestamp,
    f.events_last_72h
FROM analytics.vw_account_recorded_flow f
WHERE f.account_id = '11111111-1111-1111-1111-111111111001'::UUID
ORDER BY f.tx_timestamp ASC;

WITH customer_accounts_agg AS (
    SELECT 
        c.customer_id,
        c.full_name,
        COUNT(a.account_id) AS distinct_accounts_count,
        COALESCE(SUM(a.balance), 0) AS total_stored_balance
    FROM core.customers c
    LEFT JOIN core.accounts a ON c.customer_id = a.customer_id
    WHERE c.full_name IN ('John', 'Humberto')
    GROUP BY c.customer_id, c.full_name
),
account_flow_agg AS (
    SELECT 
        a.customer_id,
        COUNT(f.transaction_id) AS total_recorded_events,
        COALESCE(SUM(f.gross_amount), 0) AS total_gross_volume,
        COALESCE(SUM(f.net_recorded_amount), 0) AS total_net_recorded_flow
    FROM core.accounts a
    JOIN analytics.vw_account_recorded_flow f ON a.account_id = f.account_id
    GROUP BY a.customer_id
)
SELECT 
    ca.full_name,
    ca.distinct_accounts_count,
    COALESCE(fa.total_recorded_events, 0) AS total_events,
    COALESCE(fa.total_gross_volume, 0) AS total_gross_volume,
    COALESCE(fa.total_net_recorded_flow, 0) AS total_net_recorded_flow,
    ca.total_stored_balance
FROM customer_accounts_agg ca
LEFT JOIN account_flow_agg fa ON ca.customer_id = fa.customer_id
ORDER BY ca.full_name;