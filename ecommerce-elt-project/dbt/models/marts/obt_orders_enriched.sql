WITH item_summary AS (

    SELECT
        order_id,
        COUNT(*) AS order_item_count,
        SUM(price_usd) AS item_revenue_usd,
        SUM(cogs_usd) AS item_costs_usd
    FROM {{ ref('stg_order_items') }}
    GROUP BY order_id

)

SELECT
    o.order_id,
    o.created_at,
    o.order_date,
    o.order_month,
    o.website_session_id,
    o.user_id,

    s.session_date,
    s.acquisition_channel,
    s.utm_source,
    s.utm_campaign,
    s.device_type,
    s.is_repeat_session,

    o.primary_product_id,
    p.product_name AS primary_product_name,

    o.items_purchased,
    i.order_item_count,
    o.price_usd,
    o.cogs_usd,
    o.margin_usd,

    i.item_revenue_usd,
    i.item_costs_usd,

    ROUND(
        100.0 * o.margin_usd
        / NULLIF(o.price_usd, 0),
        2
    ) AS margin_pct,

    CASE
        WHEN o.price_usd >= 100 THEN 'high'
        WHEN o.price_usd >= 50 THEN 'medium'
        ELSE 'low'
    END AS order_tier

FROM {{ ref('stg_orders') }} AS o

LEFT JOIN {{ ref('stg_sessions') }} AS s
    ON o.website_session_id = s.website_session_id

LEFT JOIN {{ source('ecommerce', 'products') }} AS p
    ON o.primary_product_id = p.product_id

LEFT JOIN item_summary AS i
    ON o.order_id = i.order_id
