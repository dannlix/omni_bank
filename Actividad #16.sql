
INSERT INTO transactions (
    transaction_id, 
    account_id, 
    tx_type, 
    amount, 
    tx_timestamp, 
    description
)
VALUES 
    (
        '10000000-0000-0000-0000-000000000005', 
        'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 
        'WITHDRAWAL', 
        75.00, 
        '2026-10-01 10:00:00+00', 
        'Retiro histórico de octubre'
    ),
    (
        '10000000-0000-0000-0000-000000000006', 
        'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 
        'DEPOSIT', 
        125.00, 
        '2026-10-02 10:00:00+00', 
        'Depósito histórico de octubre'
    )
ON CONFLICT (transaction_id) DO NOTHING;

SELECT 
    COUNT(*) AS total_transactions_count
FROM transactions;


WITH account_volume AS (
    SELECT 
        a.account_id,
        a.currency,
        COALESCE(SUM(t.amount), 0) AS total_volume
    FROM accounts a
    LEFT JOIN transactions t 
        ON a.account_id = t.account_id
    GROUP BY 
        a.account_id, 
        a.currency
)
SELECT 
    account_id,
    currency,
    total_volume,
    DENSE_RANK() OVER (
        PARTITION BY currency 
        ORDER BY total_volume DESC
    ) AS volume_dense_rank,

    NTILE(2) OVER (
        PARTITION BY currency 
        ORDER BY total_volume DESC
    ) AS volume_quantile
FROM account_volume
ORDER BY 
    currency ASC, 
    total_volume DESC, 
    account_id ASC;

SELECT 
    t.account_id,
    t.transaction_id,
    t.tx_timestamp,
    t.amount,
    LAG(t.amount) OVER (
        PARTITION BY t.account_id 
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
    ) AS prev_event_amount,
    LEAD(t.amount) OVER (
        PARTITION BY t.account_id 
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
    ) AS next_event_amount
FROM transactions t
ORDER BY 
    t.account_id ASC, 
    t.tx_timestamp ASC, 
    t.transaction_id ASC;