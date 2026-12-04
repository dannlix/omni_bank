
CREATE INDEX IF NOT EXISTS idx_transactions_withdrawal_min50
ON core.transactions (account_id, amount)
WHERE tx_type = 'WITHDRAWAL' AND amount >= 50;

CREATE INDEX IF NOT EXISTS idx_accounts_active_status
ON core.accounts (account_id, customer_id)
WHERE status = 'ACTIVE';


SELECT 
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount,
    t.created_at
FROM core.transactions t
WHERE t.account_id = '11111111-1111-1111-1111-111111111001'::UUID
  AND t.tx_type = 'WITHDRAWAL'
  AND t.amount >= 50;

SELECT 
    a.account_id,
    a.customer_id,
    a.account_number,
    a.balance,
    a.status
FROM core.accounts a
WHERE a.account_number = 'ACCT-1001'
  AND a.status = 'ACTIVE';

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount,
    t.created_at
FROM core.transactions t
WHERE t.account_id = '11111111-1111-1111-1111-111111111001'::UUID
  AND t.tx_type = 'WITHDRAWAL'
  AND t.amount >= 50;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    a.account_id,
    a.customer_id,
    a.account_number,
    a.balance,
    a.status
FROM core.accounts a
WHERE a.account_number = 'ACCT-1001'
  AND a.status = 'ACTIVE';