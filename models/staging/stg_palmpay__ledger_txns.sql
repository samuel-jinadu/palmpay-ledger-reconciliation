with source as (
    select * from {{ source('raw_palmpay', 'ledger_txns') }}
),

renamed as (
    select
        txn_id::uuid as txn_id,
        user_id::text as user_id,
        txn_type::text as txn_type,
        amount_ngn::numeric(18, 2) as amount_ngn,
        fee_ngn::numeric(18, 2) as fee_ngn,
        status::text as status,
        (created_at::timestamp at time zone 'Africa/Lagos') as created_at_wat,
        (updated_at::timestamp at time zone 'Africa/Lagos') as updated_at_wat
    from source
)

select * from renamed