GRANT UPDATE ON core.accounts TO omnibank_app;

ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS p_accounts_update_customer ON core.accounts;

CREATE POLICY p_accounts_update_customer ON core.accounts
    FOR UPDATE
    TO omnibank_app
    USING (
        customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::UUID
    )
    WITH CHECK (
        customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::UUID
    );

BEGIN;

    SET LOCAL ROLE omnibank_app;
    SELECT set_config('omnibank.customer_id', '00000000-0000-0000-0000-000000000001', true);

    SELECT 
        '1. LECTURA CONTEXTO JOHN' AS punto_control,
        account_number,
        customer_id,
        balance,
        status
    FROM core.accounts
    ORDER BY account_number;

    UPDATE core.accounts
    SET balance = balance + 50.00
    WHERE account_number = 'ACCT-1001';

    SELECT 
        '2. POSTERIOR A UPDATE PROPIO' AS punto_control,
        account_number,
        balance
    FROM core.accounts
    WHERE account_number = 'ACCT-1001';

    UPDATE core.accounts
    SET balance = balance + 100.00
    WHERE account_number = 'ACCT-2001';

    SELECT 
        '3. INTENTO LECTURA CUENTA AJENA' AS punto_control,
        COUNT(*) AS filas_visibles_jane
    FROM core.accounts
    WHERE account_number = 'ACCT-2001';

ROLLBACK;

RESET ROLE;

SELECT 
    '4. POST ROLLBACK (ADMIN)' AS punto_control,
    account_number,
    balance,
    status
FROM core.accounts
WHERE account_number = 'ACCT-1001';

BEGIN;
    SET LOCAL ROLE omnibank_app;
    SELECT set_config('omnibank.customer_id', '', true);

    SELECT 
        '5. LECTURA SIN CONTEXTO' AS punto_control,
        COUNT(*) AS total_cuentas_visibles
    FROM core.accounts;
ROLLBACK;