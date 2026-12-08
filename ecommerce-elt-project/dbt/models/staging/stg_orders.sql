SELECT
    order_id,
    CAST(created_at AS TIMESTAMP) AS created_at,
    website_session_id,
    user_id,
    primary_product_id,
    items_purchased,

    CAST(price_usd AS DECIMAL(12,2)) AS price_usd,
    CAST(cogs_usd AS DECIMAL(12,2)) AS cogs_usd,

    CAST(
        price_usd - cogs_usd AS DECIMAL(12,2)
    ) AS margin_usd,

    CAST(created_at AS DATE) AS order_date,

    CAST(DATE_TRUNC('month', created_at) AS DATE)
        AS order_month

FROM {{ source('ecommerce', 'orders') }}
