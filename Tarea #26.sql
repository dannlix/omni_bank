SELECT 
    l.event_id,
    l.source_table,
    l.event_type,
    l.record_id,
    l.payload->>'old_balance' AS old_balance,
    l.payload->>'new_balance' AS new_balance,
    l.payload,
    l.recorded_at
FROM audit.universal_cdc_ledger l
WHERE l.event_type = 'BALANCE_UPDATED';

SELECT 
    l.event_id,
    l.record_id,
    l.payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger l
WHERE l.payload ? 'new_balance';

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    l.event_id,
    l.record_id,
    l.payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger l
WHERE l.payload ? 'new_balance';

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT 
    SUM(total_events) AS total_eventos_mv,
    SUM(gross_volume) AS volumen_bruto_mv
FROM analytics.mv_monthly_account_volume;

SELECT 
    COUNT(transaction_id) AS total_eventos_fuente,
    SUM(amount) AS volumen_bruto_fuente
FROM core.transactions;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    event_id,
    record_id,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at >= '2026-01-01 00:00:00+00';

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    window_id,
    review_period
FROM audit.review_windows
WHERE review_period @> '2026-09-15 00:00:00+00'::TIMESTAMPTZ;