WITH base as (
    SELECT
        txns.*,
        users.kyc_tier, 
        users.account_status
    FROM {{ref('stg_palmpay__ledger_txns')}} txns LEFT JOIN {{ ref('stg_palmpay__users') }} users
    ON users.user_id = txns.user_id
),
expected_fee_calc AS (
    SELECT 
        *,
        CASE
            WHEN amount_ngn > 10000
                THEN 50.00 ELSE 10.00 
        END AS expected_fee_ngn
    FROM base
),
more_calc AS (
    SELECT *,
        fee_ngn IS DISTINCT FROM expected_fee_ngn AS has_fee_mismatch,
        CASE WHEN account_status = 'FROZEN' THEN true ELSE false END AS is_frozen_user_txn
    FROM expected_fee_calc
)
SELECT * FROM more_calc