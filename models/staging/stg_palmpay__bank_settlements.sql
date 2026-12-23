with source as (
    select * from {{ source('raw_palmpay', 'bank_settlements') }}
),

renamed as (
    select
        settlement_id::text as settlement_id,
        ledger_txn_id::uuid as ledger_txn_id,
        settled_amount_ngn::numeric(18, 2) as settled_amount_ngn,
        settled_at::timestamp as settled_at
    from source
)

select * from renamed