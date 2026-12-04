SELECT 
    transaction_id,
    account_id,
    tx_type,
    amount,
    created_at AS tx_timestamp
FROM core.transactions
WHERE account_id = '11111111-1111-1111-1111-111111111001'::UUID
  AND created_at >= '2024-09-01 00:00:00+00'
ORDER BY created_at DESC;

SELECT 
    account_id,
    customer_id,
    account_number,
    balance,
    status
FROM core.accounts
WHERE customer_id = '00000000-0000-0000-0000-000000000001'::UUID
  AND status = 'ACTIVE';

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    transaction_id,
    account_id,
    tx_type,
    amount,
    created_at AS tx_timestamp
FROM core.transactions
WHERE account_id = '11111111-1111-1111-1111-111111111001'::UUID
  AND created_at >= '2024-09-01 00:00:00+00'
ORDER BY created_at DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    account_id,
    customer_id,
    account_number,
    balance,
    status
FROM core.accounts
WHERE customer_id = '00000000-0000-0000-0000-000000000001'::UUID
  AND status = 'ACTIVE';

CREATE INDEX IF NOT EXISTS idx_transactions_account_timestamp 
ON core.transactions (account_id, created_at DESC) 
INCLUDE (tx_type, amount);

CREATE INDEX IF NOT EXISTS idx_accounts_active_customer 
ON core.accounts (customer_id) 
WHERE status = 'ACTIVE';

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    transaction_id,
    account_id,
    tx_type,
    amount,
    created_at AS tx_timestamp
FROM core.transactions
WHERE account_id = '11111111-1111-1111-1111-111111111001'::UUID
  AND created_at >= '2024-09-01 00:00:00+00'
ORDER BY created_at DESC;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    account_id,
    customer_id,
    account_number,
    balance,
    status
FROM core.accounts
WHERE customer_id = '00000000-0000-0000-0000-000000000001'::UUID
  AND status = 'ACTIVE';