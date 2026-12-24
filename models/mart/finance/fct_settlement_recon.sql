WITH base AS (
    SELECT *
    FROM {{ ref('int_settlements__reconciled') }}
)

SELECT * FROM base