with source as (
    select * from {{ source('raw_palmpay', 'users') }}
),

renamed as (
    select
        user_id::text as user_id,
        full_name::text as full_name,
        kyc_tier::text as kyc_tier,
        account_status::text as account_status,
        (updated_at::timestamp at time zone 'Africa/Lagos') as updated_at_wat
    from source
)

select * from renamed