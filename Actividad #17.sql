
SELECT 
    t.transaction_id,
    t.account_id,
    t.tx_timestamp,
    t.amount,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
        ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
    ) AS rolling_sum_2_events,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
        EXCLUDE CURRENT ROW
    ) AS avg_other_events

FROM transactions t
ORDER BY 
    t.account_id ASC, 
    t.tx_timestamp ASC, 
    t.transaction_id ASC;

SELECT 
    account_id,
    COUNT(transaction_id) AS total_events,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY account_id
ORDER BY account_id ASC;