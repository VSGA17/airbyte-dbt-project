
USE maven_fuzzy_factory;

-- 1. Validacion de cantidades

WITH counts AS (
    SELECT 'products' AS tabla,
           COUNT(*) AS actual, 4 AS esperado
    FROM products

    UNION ALL
    SELECT 'website_sessions', COUNT(*), 472871
    FROM website_sessions

    UNION ALL
    SELECT 'website_pageviews', COUNT(*), 1188124
    FROM website_pageviews

    UNION ALL
    SELECT 'orders', COUNT(*), 32313
    FROM orders

    UNION ALL
    SELECT 'order_items', COUNT(*), 40025
    FROM order_items

    UNION ALL
    SELECT 'order_item_refunds', COUNT(*), 1731
    FROM order_item_refunds
)
SELECT
    tabla,
    actual,
    esperado,
    actual - esperado AS diferencia,
    CASE
        WHEN actual = esperado THEN 'OK'
        ELSE 'ERROR'
    END AS estado
FROM counts;


-- 2. Validacion de valores nulos

SELECT
    COUNT(*) AS total_sessions,
    SUM(utm_source IS NULL) AS null_utm_source,
    SUM(utm_campaign IS NULL) AS null_utm_campaign,
    SUM(utm_content IS NULL) AS null_utm_content,
    SUM(http_referer IS NULL) AS null_http_referer
FROM website_sessions;


-- 3. Validacion de integridad referencial

SELECT
    'pageviews -> sessions' AS relacion,
    COUNT(*) AS huerfanos
FROM website_pageviews p
LEFT JOIN website_sessions s
    ON p.website_session_id = s.website_session_id
WHERE s.website_session_id IS NULL

UNION ALL

SELECT 'orders -> sessions', COUNT(*)
FROM orders o
LEFT JOIN website_sessions s
    ON o.website_session_id = s.website_session_id
WHERE s.website_session_id IS NULL

UNION ALL

SELECT 'orders -> products', COUNT(*)
FROM orders o
LEFT JOIN products p
    ON o.primary_product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 'items -> orders', COUNT(*)
FROM order_items i
LEFT JOIN orders o
    ON i.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'items -> products', COUNT(*)
FROM order_items i
LEFT JOIN products p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 'refunds -> items', COUNT(*)
FROM order_item_refunds r
LEFT JOIN order_items i
    ON r.order_item_id = i.order_item_id
WHERE i.order_item_id IS NULL

UNION ALL

SELECT 'refunds -> orders', COUNT(*)
FROM order_item_refunds r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 'refunds -> item/order consistency', COUNT(*)
FROM order_item_refunds r
JOIN order_items i
    ON r.order_item_id = i.order_item_id
WHERE r.order_id <> i.order_id;


-- 4. Periodo de los datos

SELECT
    'website_sessions' AS tabla,
    MIN(created_at) AS fecha_inicio,
    MAX(created_at) AS fecha_fin
FROM website_sessions

UNION ALL

SELECT 'orders', MIN(created_at), MAX(created_at)
FROM orders;


-- 5. Indicadores financieros de referencia

SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(price_usd), 2) AS revenue_usd,
    ROUND(SUM(cogs_usd), 2) AS costs_usd,
    ROUND(SUM(price_usd - cogs_usd), 2) AS margin_usd,
    ROUND(AVG(price_usd), 2) AS avg_order_value
FROM orders;

SELECT
    COUNT(*) AS total_refunds,
    ROUND(SUM(refund_amount_usd), 2) AS refunds_usd
FROM order_item_refunds;
