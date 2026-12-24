
WITH base as (
    SELECT *,
        coalesce(txns.txn_id, bank.ledger_txn_id) AS recon_txn_id,
        EXTRACT(EPOCH FROM (settled_at_wat - created_at_wat)) / 3600.0 AS settlement_lag_hours
    FROM {{ ref('stg_palmpay__ledger_txns') }} txns FULL OUTER JOIN {{ ref('stg_palmpay__bank_settlements') }} bank
    ON txns.txn_id = bank.ledger_txn_id
),

amount_calc AS (
    SELECT *,
        CASE
            WHEN txn_id IS NOT NULL AND ledger_txn_id IS NOT NULL
            THEN amount_ngn IS DISTINCT FROM settled_amount_ngn
            ELSE FALSE
        END AS has_amount_mismatch
    FROM base
),

more_amount_calc AS (
    SELECT *,
        CASE 
            WHEN has_amount_mismatch 
            THEN coalesce(settled_amount_ngn, 0) - coalesce(amount_ngn, 0) 
            ELSE 0 
        END AS amount_diff_ngn
    FROM amount_calc
),

recon_calc AS (
    SELECT *,
        CASE
            WHEN status = 'SUCCESS' AND ledger_txn_id IS NOT NULL AND abs(amount_diff_ngn) = 0 THEN 'MATCHED'
            WHEN ledger_txn_id IS NOT NULL AND abs(amount_diff_ngn) > 0 THEN 'AMOUNT_BREAK'
            WHEN status = 'SUCCESS' AND ledger_txn_id IS NULL THEN 'MISSING_SETTLEMENT'
            WHEN ledger_txn_id IS NOT NULL AND status <> 'SUCCESS' THEN 'UNEXPECTED_SETTLEMENT'
            WHEN ledger_txn_id IS NULL AND status IN ('FAILED', 'PENDING') THEN 'NON_SETTLED_STATE'
            WHEN txn_id IS NULL AND ledger_txn_id IS NOT NULL THEN 'ORPHAN_SETTLEMENT'
        END AS recon_status
    FROM more_amount_calc
)



SELECT * FROM recon_calc