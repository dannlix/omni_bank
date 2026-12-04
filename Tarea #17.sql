
SELECT 
    t.transaction_id,
    t.account_id,
    t.tx_timestamp,
    t.amount,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_volume_rows,
    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp ASC
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_volume_range

FROM transactions t
ORDER BY 
    t.account_id ASC, 
    t.tx_timestamp ASC, 
    t.transaction_id ASC;

WITH diagnostic_sample (id, tx_timestamp, amount) AS (
    VALUES 
        (1, TIMESTAMP '2026-10-01 10:00:00+00', 10.00),
        (2, TIMESTAMP '2026-10-01 10:00:00+00', 20.00), -- Marca temporal idéntica a ID 1
        (3, TIMESTAMP '2026-10-02 10:00:00+00', 30.00)
)
SELECT 
    id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        ORDER BY tx_timestamp ASC, id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS rows_accumulated,
    SUM(amount) OVER (
        ORDER BY tx_timestamp ASC
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS range_accumulated

FROM diagnostic_sample
ORDER BY 
    tx_timestamp ASC, 
    id ASC;