
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(
    p_account_id UUID,
    p_amount NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status TEXT;
    v_current_balance NUMERIC;
    v_rows_updated INT;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe del retiro debe ser mayor a cero. Valor recibido: %', p_amount;
    END IF;
    SELECT status, balance 
    INTO v_status, v_current_balance
    FROM core.accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cuenta especificada no existe: %', p_account_id;
    END IF;

    IF v_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'La cuenta % no está activa. Estado actual: %', p_account_id, v_status;
    END IF;

    IF v_current_balance < p_amount THEN
        RAISE EXCEPTION 'Fondos insuficientes para retirar %. Saldo disponible: %', p_amount, v_current_balance;
    END IF;

    UPDATE core.accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id
      AND balance >= p_amount;

    GET DIAGNOSTICS v_rows_updated = ROW_COUNT;

    IF v_rows_updated = 0 THEN
        RAISE EXCEPTION 'La actualización de saldo falló por inconsistencia de fondos concurrentes en la cuenta %.', p_account_id;
    END IF;

    INSERT INTO core.transactions (
        account_id,
        tx_type,
        amount
    )
    VALUES (
        p_account_id,
        'WITHDRAWAL'::core.tipo_transaccion,
        p_amount
    );
END;
$$;

SELECT 
    'ANTES RECHAZO' AS punto_control,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;

DO $$
BEGIN
    CALL core.prc_record_withdrawal(
        '11111111-1111-1111-1111-111111111001'::UUID,
        10000.00
    );
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Excepción capturada correctamente: %', SQLERRM;
END;
$$;

SELECT 
    'DESPUÉS RECHAZO' AS punto_control,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;

SELECT 
    '1. ANTES DE TX' AS punto_control,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;

BEGIN;

    CALL core.prc_record_withdrawal(
        '11111111-1111-1111-1111-111111111001'::UUID,
        150.00
    );

    SELECT 
        '2. DENTRO DE TX' AS punto_control,
        a.account_number,
        a.balance,
        COUNT(t.transaction_id) AS total_eventos
    FROM core.accounts a
    LEFT JOIN core.transactions t ON a.account_id = t.account_id
    WHERE a.account_number = 'ACCT-1001'
    GROUP BY a.account_number, a.balance;

    SELECT 
        t.transaction_id,
        t.account_id,
        t.tx_type,
        t.amount AS monto_almacenado,
        core.fn_signed_amount(t.tx_type, t.amount) AS impacto_flujo,
        t.created_at
    FROM core.transactions t
    WHERE t.account_id = '11111111-1111-1111-1111-111111111001'::UUID
    ORDER BY t.created_at DESC
    LIMIT 1;

ROLLBACK;

SELECT 
    '3. TRAS ROLLBACK' AS punto_control,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;