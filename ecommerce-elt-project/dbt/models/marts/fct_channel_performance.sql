SELECT
    s.session_month,
    s.acquisition_channel,
    s.utm_source,
    s.utm_campaign,
    s.device_type,

    COUNT(DISTINCT s.website_session_id)
        AS total_sessions,

    COUNT(DISTINCT o.order_id)
        AS total_orders,

    COUNT(DISTINCT CASE
        WHEN o.order_id IS NOT NULL
        THEN s.website_session_id
    END) AS converted_sessions,

    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN o.order_id IS NOT NULL
            THEN s.website_session_id
        END)
        / NULLIF(
            COUNT(DISTINCT s.website_session_id), 0
        ),
        2
    ) AS conversion_rate,

    COALESCE(SUM(o.price_usd), 0) AS revenue_usd,
    COALESCE(SUM(o.cogs_usd), 0) AS costs_usd,
    COALESCE(SUM(o.margin_usd), 0) AS margin_usd,

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS avg_order_value

FROM {{ ref('stg_sessions') }} AS s

LEFT JOIN {{ ref('stg_orders') }} AS o
    ON s.website_session_id = o.website_session_id

GROUP BY
    s.session_month,
    s.acquisition_channel,
    s.utm_source,
    s.utm_campaign,
    s.device_type
