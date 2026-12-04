CREATE OR REPLACE FUNCTION core.fn_protect_transaction_history()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        RAISE EXCEPTION 'Violación de Inmutabilidad: No está permitido modificar eventos históricos en core.transactions (ID: %).', OLD.transaction_id;
    ELSIF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'Violación de Inmutabilidad: No está permitido eliminar eventos históricos en core.transactions (ID: %).', OLD.transaction_id;
    END IF;
    RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_immutable_transaction_history ON core.transactions;

CREATE TRIGGER trg_immutable_transaction_history
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION core.fn_protect_transaction_history();


SELECT 
    '1. ESTADO PREVIO' AS punto_control,
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount,
    t.created_at
FROM core.transactions t
WHERE t.transaction_id = '10000000-0000-0000-0000-000000000001'::UUID;

DO $$
BEGIN
    UPDATE core.transactions
    SET amount = 9999.99
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001'::UUID;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Excepción UPDATE capturada: %', SQLERRM;
END;
$$;

SELECT 
    '2. POSTERIOR A INTENTO UPDATE' AS punto_control,
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount
FROM core.transactions t
WHERE t.transaction_id = '10000000-0000-0000-0000-000000000001'::UUID;

DO $$
BEGIN
    DELETE FROM core.transactions
    WHERE transaction_id = '10000000-0000-0000-0000-000000000001'::UUID;
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Excepción DELETE capturada: %', SQLERRM;
END;
$$;

SELECT 
    '3. POSTERIOR A INTENTO DELETE' AS punto_control,
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount
FROM core.transactions t
WHERE t.transaction_id = '10000000-0000-0000-0000-000000000001'::UUID;

SELECT 
    l.event_id,
    l.source_table,
    l.event_type,
    l.record_id,
    l.payload,
    l.recorded_at
FROM audit.universal_cdc_ledger l
WHERE l.record_id = '33333333-3333-3333-3333-333333333001'::UUID
  AND l.event_type = 'BALANCE_UPDATED';