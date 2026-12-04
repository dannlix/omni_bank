
SELECT 
    CASE 
        WHEN GROUPING(currency) = 1 THEN 'ALL CURRENCIES'
        ELSE currency 
    END AS currency,
    CASE 
        WHEN GROUPING(account_type) = 1 THEN 'ALL ACCOUNT TYPES'
        ELSE account_type 
    END AS account_type,
    SUM(balance) AS total_balance,
    COUNT(account_id) AS total_accounts,
    GROUPING(currency) AS g_currency,
    GROUPING(account_type) AS g_account_type,
    CONCAT(GROUPING(currency), GROUPING(account_type)) AS grouping_code
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY CUBE (currency, account_type)
ORDER BY 
    g_currency ASC,
    g_account_type ASC,
    currency ASC,
    account_type ASC;

SELECT 
    COUNT(*) AS total_active_accounts,
    SUM(balance) AS control_active_balance
FROM accounts
WHERE status = 'ACTIVE';