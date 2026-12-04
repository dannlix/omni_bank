
SELECT 
    t.transaction_id,
    t.account_id,
    a.currency,
    t.tx_timestamp,
    t.amount,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS account_avg_amount,

    AVG(t.amount) OVER (
        PARTITION BY a.currency
    ) AS currency_avg_amount,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp ASC, t.transaction_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_volume

FROM transactions t
INNER JOIN accounts a 
    ON t.account_id = a.account_id
ORDER BY 
    t.account_id ASC, 
    t.tx_timestamp ASC, 
    t.transaction_id ASC;

SELECT 
    t.account_id,
    COUNT(t.transaction_id) AS total_events,
    AVG(t.amount) AS avg_acct_1001
FROM transactions t
WHERE t.account_id = 'ACCT-1001'
GROUP BY t.account_id;

SELECT 
    a.currency,
    COUNT(t.transaction_id) AS total_events,
    AVG(t.amount) AS avg_usd_currency
FROM transactions t
INNER JOIN accounts a 
    ON t.account_id = a.account_id
WHERE a.currency = 'USD'
GROUP BY a.currency;