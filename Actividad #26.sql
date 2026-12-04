SELECT 
    event_id,
    source_table,
    event_type,
    record_id,
    payload,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';

CREATE TABLE IF NOT EXISTS audit.review_windows (
  window_id BIGSERIAL PRIMARY KEY,
  review_period TSTZRANGE NOT NULL
);

INSERT INTO audit.review_windows (review_period)
SELECT tstzrange('2026-09-01 00:00+00', '2026-10-01 00:00+00', '[)')
WHERE NOT EXISTS (SELECT 1 FROM audit.review_windows);

CREATE INDEX IF NOT EXISTS idx_cdc_ledger_payload_gin 
ON audit.universal_cdc_ledger USING GIN (payload);

CREATE INDEX IF NOT EXISTS idx_transactions_description_fts_gin 
ON core.transactions USING GIN (to_tsvector('spanish', COALESCE(description, '')));

CREATE INDEX IF NOT EXISTS idx_cdc_ledger_recorded_at_brin 
ON audit.universal_cdc_ledger USING BRIN (recorded_at);

CREATE INDEX IF NOT EXISTS idx_review_windows_period_gist 
ON audit.review_windows USING GIST (review_period);

SELECT 
    event_id,
    source_table,
    event_type,
    payload
FROM audit.universal_cdc_ledger
WHERE payload @> '{"new_balance": 1.00}'::jsonb;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    event_id,
    source_table,
    event_type,
    payload
FROM audit.universal_cdc_ledger
WHERE payload @> '{"new_balance": 1.00}'::jsonb;

SELECT 
    event_id,
    event_type,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at >= '2026-01-01 00:00:00+00'
  AND recorded_at <= CURRENT_TIMESTAMP;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    event_id,
    event_type,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE recorded_at >= '2026-01-01 00:00:00+00'
  AND recorded_at <= CURRENT_TIMESTAMP;

SELECT 
    transaction_id,
    account_id,
    description,
    amount
FROM core.transactions
WHERE to_tsvector('spanish', COALESCE(description, '')) @@ to_tsquery('spanish', 'deposito | apertura | transferencia | nomina');

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    transaction_id,
    account_id,
    description,
    amount
FROM core.transactions
WHERE to_tsvector('spanish', COALESCE(description, '')) @@ to_tsquery('spanish', 'deposito | apertura | transferencia | nomina');

SELECT 
    window_id,
    review_period,
    '2026-09-15 00:00:00+00'::TIMESTAMPTZ @> review_period AS fecha_en_rango
FROM audit.review_windows
WHERE review_period @> '2026-09-15 00:00:00+00'::TIMESTAMPTZ;

SELECT 
    window_id,
    review_period
FROM audit.review_windows
WHERE review_period @> '2026-10-01 00:00:00+00'::TIMESTAMPTZ;

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    window_id,
    review_period
FROM audit.review_windows
WHERE review_period @> '2026-09-15 00:00:00+00'::TIMESTAMPTZ;

REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;

SELECT 
    SUM(total_events) AS total_eventos_mv,
    SUM(gross_volume) AS volumen_bruto_mv
FROM analytics.mv_monthly_account_volume;

SELECT 
    COUNT(transaction_id) AS total_eventos_fuente,
    SUM(amount) AS volumen_bruto_fuente
FROM core.transactions;