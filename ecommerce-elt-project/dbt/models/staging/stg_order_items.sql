SELECT
    i.order_item_id,
    CAST(i.created_at AS TIMESTAMP) AS created_at,
    i.order_id,
    i.product_id,
    p.product_name,

    CAST(i.is_primary_item AS INTEGER) = 1
        AS is_primary_item,

    CAST(i.price_usd AS DECIMAL(12,2)) AS price_usd,
    CAST(i.cogs_usd AS DECIMAL(12,2)) AS cogs_usd,

    CAST(
        i.price_usd - i.cogs_usd AS DECIMAL(12,2)
    ) AS margin_usd

FROM {{ source('ecommerce', 'order_items') }} AS i

LEFT JOIN {{ source('ecommerce', 'products') }} AS p
    ON i.product_id = p.product_id
