
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'omnibank_app') THEN
        CREATE ROLE omnibank_app NOLOGIN NOINHERIT NOCREATEDB NOCREATEROLE NOBYPASSRLS;
    END IF;
END;
$$;
GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;

ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS p_accounts_select_customer ON core.accounts;

CREATE POLICY p_accounts_select_customer ON core.accounts
    FOR SELECT
    TO omnibank_app
    USING (
        customer_id = NULLIF(current_setting('omnibank.customer_id', true), '')::UUID
    );

BEGIN;

    SET LOCAL ROLE omnibank_app;

    SELECT set_config('omnibank.customer_id', '', true);

    SELECT 
        '1. SIN CONTEXTO' AS escenario,
        COUNT(*) AS total_cuentas_visibles
    FROM core.accounts;

    SELECT 
        account_number,
        customer_id,
        balance,
        status
    FROM core.accounts;

    SELECT set_config('omnibank.customer_id', '00000000-0000-0000-0000-000000000001', true);

    SELECT 
        '2. CONTEXTO JOHN' AS escenario,
        current_setting('omnibank.customer_id', true) AS contexto_activo,
        COUNT(*) AS total_cuentas_visibles
    FROM core.accounts;

    SELECT 
        account_number,
        customer_id,
        balance,
        status
    FROM core.accounts
    ORDER BY account_number;

ROLLBACK;