WITH base AS (
    SELECT *,
    {{ dbt_utils.generate_surrogate_key(['txn_id']) }} AS _key
    FROM {{ ref('int_ledger__txns_enriched') }}
)

SELECT * FROM base