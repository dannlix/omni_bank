CREATE OR REPLACE FUNCTION core.fn_signed_amount(
    p_type core.tipo_transaccion,
    p_amount NUMERIC
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
STRICT
AS $$
BEGIN
    IF p_type = 'DEPOSIT' THEN
        RETURN ABS(p_amount);
    ELSIF p_type IN ('WITHDRAWAL', 'TRANSFER') THEN
        RETURN -ABS(p_amount);
    ELSE
        RAISE EXCEPTION 'Tipo de transacción no soportado: %', p_type;
    END IF;
END;
$$;

SELECT 
    core.fn_signed_amount('DEPOSIT'::core.tipo_transaccion, 25) AS deposit_test,
    core.fn_signed_amount('WITHDRAWAL'::core.tipo_transaccion, 5) AS withdrawal_test,
    core.fn_signed_amount('TRANSFER'::core.tipo_transaccion, 50) AS transfer_test;

CREATE OR REPLACE PROCEDURE core.prc_record_deposit(
    p_account_id UUID,
    p_amount NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status TEXT;
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe del depósito debe ser mayor a cero. Valor recibido: %', p_amount;
    END IF;

    SELECT status INTO v_status
    FROM core.accounts
    WHERE account_id = p_account_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cuenta especificada no existe: %', p_account_id;
    END IF;

    IF v_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'La cuenta % no está activa. Estado actual: %', p_account_id, v_status;
    END IF;

    UPDATE core.accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;

    INSERT INTO core.transactions (
        account_id,
        tx_type,
        amount
    )
    VALUES (
        p_account_id,
        'DEPOSIT'::core.tipo_transaccion,
        p_amount
    );
END;
$$;

SELECT 
    'ANTES (Inicial)' AS estado,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;

BEGIN;
    CALL core.prc_record_deposit(
        '11111111-1111-1111-1111-111111111001'::UUID,
        25
    );

    SELECT 
        'DENTRO DE TX' AS estado,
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
        t.amount AS monto_original,
        core.fn_signed_amount(t.tx_type, t.amount) AS monto_con_signo,
        t.created_at
    FROM core.transactions t
    WHERE t.account_id = '11111111-1111-1111-1111-111111111001'::UUID
    ORDER BY t.created_at DESC
    LIMIT 1;

ROLLBACK;

SELECT 
    'DESPUÉS (Rollback)' AS estado,
    a.account_number,
    a.balance,
    COUNT(t.transaction_id) AS total_eventos
FROM core.accounts a
LEFT JOIN core.transactions t ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.account_number, a.balance;