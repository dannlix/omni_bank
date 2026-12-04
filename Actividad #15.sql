
SELECT 
    transaction_id,
    account_id,
    tx_timestamp,
    amount,

    AVG(amount) OVER (
        PARTITION BY account_id
    ) AS account_avg_amount,

    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp ASC, transaction_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_volume
FROM transactions
ORDER BY 
    account_id ASC, 
    tx_timestamp ASC, 
    transaction_id ASC;

SELECT 
    account_id,
    COUNT(transaction_id) AS total_events,
    AVG(amount) AS group_avg_amount,
    SUM(amount) AS total_account_volume
FROM transactions
GROUP BY account_id
ORDER BY account_id ASC;