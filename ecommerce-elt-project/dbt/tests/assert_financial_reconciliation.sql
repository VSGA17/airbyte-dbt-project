WITH metrics AS (

    SELECT
        'source_orders' AS model_name,
        COUNT(*) AS total_orders,
        SUM(price_usd) AS revenue_usd,
        SUM(cogs_usd) AS costs_usd,
        SUM(price_usd - cogs_usd) AS margin_usd
    FROM {{ source('ecommerce', 'orders') }}

    UNION ALL

    SELECT
        'stg_orders',
        COUNT(*),
        SUM(price_usd),
        SUM(cogs_usd),
        SUM(margin_usd)
    FROM {{ ref('stg_orders') }}

    UNION ALL

    SELECT
        'fct_daily_sales',
        SUM(total_orders),
        SUM(revenue_usd),
        SUM(costs_usd),
        SUM(margin_usd)
    FROM {{ ref('fct_daily_sales') }}

    UNION ALL

    SELECT
        'fct_channel_performance',
        SUM(total_orders),
        SUM(revenue_usd),
        SUM(costs_usd),
        SUM(margin_usd)
    FROM {{ ref('fct_channel_performance') }}

    UNION ALL

    SELECT
        'obt_orders_enriched',
        COUNT(*),
        SUM(price_usd),
        SUM(cogs_usd),
        SUM(margin_usd)
    FROM {{ ref('obt_orders_enriched') }}

),

baseline AS (

    SELECT *
    FROM metrics
    WHERE model_name = 'source_orders'

)

SELECT m.*
FROM metrics AS m
CROSS JOIN baseline AS b
WHERE
    m.total_orders IS DISTINCT FROM b.total_orders
    OR ROUND(m.revenue_usd, 2)
        IS DISTINCT FROM ROUND(b.revenue_usd, 2)
    OR ROUND(m.costs_usd, 2)
        IS DISTINCT FROM ROUND(b.costs_usd, 2)
    OR ROUND(m.margin_usd, 2)
        IS DISTINCT FROM ROUND(b.margin_usd, 2)
