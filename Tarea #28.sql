CREATE MATERIALIZED VIEW analytics.mv_customer_flow AS
WITH customer_accounts_agg AS (
    SELECT 
        c.customer_id,
        c.full_name,
        COUNT(a.account_id) AS distinct_accounts_count,
        COALESCE(SUM(a.balance), 0) AS total_stored_balance
    FROM core.customers c
    LEFT JOIN core.accounts a ON c.customer_id = a.customer_id
    GROUP BY c.customer_id, c.full_name
),
account_flow_agg AS (
    SELECT 
        a.customer_id,
        COUNT(f.transaction_id) AS total_recorded_events,
        COALESCE(SUM(f.gross_amount), 0) AS total_gross_volume,
        COALESCE(SUM(f.net_recorded_amount), 0) AS total_net_recorded_flow
    FROM core.accounts a
    JOIN analytics.vw_account_recorded_flow f ON a.account_id = f.account_id
    GROUP BY a.customer_id
)
SELECT 
    ca.customer_id,
    ca.full_name,
    ca.distinct_accounts_count,
    COALESCE(fa.total_recorded_events, 0) AS total_recorded_events,
    COALESCE(fa.total_gross_volume, 0) AS total_gross_volume,
    COALESCE(fa.total_net_recorded_flow, 0) AS total_net_recorded_flow,
    ca.total_stored_balance
FROM customer_accounts_agg ca
LEFT JOIN account_flow_agg fa ON ca.customer_id = fa.customer_id
ORDER BY ca.customer_id;

CREATE UNIQUE INDEX idx_mv_customer_flow_customer_id 
ON analytics.mv_customer_flow (customer_id);

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_customer_flow;

SELECT 
    customer_id,
    full_name,
    distinct_accounts_count,
    total_recorded_events,
    total_gross_volume,
    total_net_recorded_flow,
    total_stored_balance
FROM analytics.mv_customer_flow
ORDER BY full_name ASC;

SELECT 
    COUNT(customer_id) AS total_clientes,
    SUM(distinct_accounts_count) AS total_cuentas,
    SUM(total_recorded_events) AS total_eventos,
    SUM(total_gross_volume) AS volumen_bruto_acumulado,
    SUM(total_net_recorded_flow) AS flujo_neto_registrado_acumulado,
    SUM(total_stored_balance) AS saldo_almacenado_acumulado
FROM analytics.mv_customer_flow;

SELECT 
    (SELECT COUNT(*) FROM core.customers) AS total_clientes_fuente,
    (SELECT COUNT(*) FROM core.accounts) AS total_cuentas_fuente,
    (SELECT COUNT(*) FROM core.transactions) AS total_eventos_fuente,
    (SELECT SUM(amount) FROM core.transactions) AS volumen_bruto_fuente,
    (SELECT SUM(balance) FROM core.accounts) AS saldo_almacenado_fuente;