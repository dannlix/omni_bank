CREATE OR REPLACE FUNCTION core.fn_account_tx_count(
    p_account_id UUID
)
RETURNS BIGINT
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_tx_count BIGINT;
BEGIN
    SELECT COUNT(*)
    INTO v_tx_count
    FROM core.transactions
    WHERE account_id = p_account_id;

    RETURN v_tx_count;
END;
$$;

SELECT 
    a.account_id,
    a.account_type,
    core.fn_account_tx_count(a.account_id) AS fn_tx_count
FROM core.accounts a
WHERE a.account_id = '10000000-0000-0000-0000-000000000001'; 

SELECT 
    a.account_id,
    a.account_type,
    core.fn_account_tx_count(a.account_id) AS fn_tx_count
FROM core.accounts a
WHERE a.account_id = '10000000-0000-0000-0000-000000000002'; 
SELECT 
    '00000000-0000-0000-0000-000000000000'::UUID AS unknown_uuid,
    core.fn_account_tx_count('00000000-0000-0000-0000-000000000000'::UUID) AS fn_tx_count;

SELECT 
    t.account_id,
    COUNT(*) AS direct_tx_count
FROM core.transactions t
WHERE t.account_id IN (
    '10000000-0000-0000-0000-000000000001'::UUID,
    '10000000-0000-0000-0000-000000000002'::UUID
)
GROUP BY t.account_id;

SELECT 
    COUNT(*) AS direct_unknown_count
FROM core.transactions
WHERE account_id = '00000000-0000-0000-0000-000000000000'::UUID;