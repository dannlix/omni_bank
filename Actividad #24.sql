CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
  event_id BIGSERIAL PRIMARY KEY,
  source_table TEXT NOT NULL,
  event_type TEXT NOT NULL,
  record_id UUID NOT NULL,
  payload JSONB NOT NULL,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION audit.fn_log_account_balance_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO audit.universal_cdc_ledger (
        source_table,
        event_type,
        record_id,
        payload
    )
    VALUES (
        'core.accounts',
        'BALANCE_UPDATED',
        NEW.account_id,
        jsonb_build_object(
            'old_balance', OLD.balance,
            'new_balance', NEW.balance
        )
    );
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_account_balance_change ON core.accounts;

CREATE TRIGGER trg_audit_account_balance_change
AFTER UPDATE ON core.accounts
FOR EACH ROW
WHEN (OLD.balance IS DISTINCT FROM NEW.balance)
EXECUTE FUNCTION audit.fn_log_account_balance_change();

SELECT 
    'ESTADO PREVIO' AS punto_control,
    a.account_number,
    a.balance,
    (SELECT COUNT(*) 
     FROM audit.universal_cdc_ledger 
     WHERE record_id = a.account_id 
       AND event_type = 'BALANCE_UPDATED') AS eventos_ledger_cuenta
FROM core.accounts a
WHERE a.account_number = 'ACCT-3001';

UPDATE core.accounts
SET balance = 1.00
WHERE account_number = 'ACCT-3001';

UPDATE core.accounts
SET balance = 1.00
WHERE account_number = 'ACCT-3001';

SELECT 
    event_id,
    source_table,
    event_type,
    record_id,
    payload,
    payload->>'old_balance' AS old_balance,
    payload->>'new_balance' AS new_balance,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE record_id = '33333333-3333-3333-3333-333333333001'::UUID
  AND event_type = 'BALANCE_UPDATED';

SELECT 
    a.account_number,
    a.balance AS saldo_actual,
    COUNT(l.event_id) AS total_eventos_cdc
FROM core.accounts a
LEFT JOIN audit.universal_cdc_ledger l 
       ON a.account_id = l.record_id 
      AND l.event_type = 'BALANCE_UPDATED'
WHERE a.account_number = 'ACCT-3001'
GROUP BY a.account_number, a.balance;