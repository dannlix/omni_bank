
CREATE OR REPLACE FUNCTION core.fn_customer_gross(
    p_customer_id UUID
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_gross_volume NUMERIC;
BEGIN
    SELECT COALESCE(SUM(t.amount), 0.00)
    INTO v_gross_volume
    FROM core.accounts a
    JOIN core.transactions t 
        ON a.account_id = t.account_id
    WHERE a.customer_id = p_customer_id;

    RETURN v_gross_volume;
END;
$$;

SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    core.fn_customer_gross(c.customer_id) AS fn_gross_volume
FROM core.customers c
WHERE c.first_name = 'John';
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    core.fn_customer_gross(c.customer_id) AS fn_gross_volume
FROM core.customers c
WHERE c.first_name = 'Humberto';

SELECT 
    c.customer_id,
    c.first_name,
    COUNT(t.transaction_id) AS direct_tx_count,
    COALESCE(SUM(t.amount), 0.00) AS direct_gross_volume
FROM core.customers c
LEFT JOIN core.accounts a 
    ON c.customer_id = a.customer_id
LEFT JOIN core.transactions t 
    ON a.account_id = t.account_id
WHERE c.first_name IN ('John', 'Humberto')
GROUP BY 
    c.customer_id, 
    c.first_name;