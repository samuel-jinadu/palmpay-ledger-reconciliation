WITH base AS (
    SELECT *
    FROM {{ ref('stg_palmpay__users') }}
)

SELECT * FROM base