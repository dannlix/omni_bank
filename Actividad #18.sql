
SELECT 
    COUNT(*) AS total_active_accounts,
    SUM(balance) AS control_active_balance
FROM accounts
WHERE status = 'ACTIVE';

SELECT 
    CASE 
        WHEN GROUPING(currency) = 1 THEN 'ALL CURRENCIES (TOTAL)'
        ELSE currency 
    END AS currency,
    CASE 
        WHEN GROUPING(account_type) = 1 THEN 'ALL ACCOUNT TYPES (SUBTOTAL)'
        ELSE account_type 
    END AS account_type,
    SUM(balance) AS total_balance,
    COUNT(account_id) AS total_accounts,
    GROUPING(currency) AS g_currency,
    GROUPING(account_type) AS g_account_type,
    (GROUPING(currency) * 2 + GROUPING(account_type)) AS grouping_level
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY ROLLUP (currency, account_type)
ORDER BY 
    g_currency ASC,
    g_account_type ASC,
    currency ASC,
    account_type ASC;

SELECT 
    CASE 
        WHEN GROUPING(currency) = 1 THEN 'ALL CURRENCIES (TOTAL)'
        ELSE currency 
    END AS currency,
    CASE 
        WHEN GROUPING(account_type) = 1 THEN 'ALL ACCOUNT TYPES (SUBTOTAL)'
        ELSE account_type 
    END AS account_type,
    SUM(balance) AS total_balance,
    COUNT(account_id) AS total_accounts,
    GROUPING(currency) AS g_currency,
    GROUPING(account_type) AS g_account_type
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY GROUPING SETS (
    (currency, account_type), 
    (currency),        
    ()                        
)
ORDER BY 
    g_currency ASC,
    g_account_type ASC,
    currency ASC,
    account_type ASC;