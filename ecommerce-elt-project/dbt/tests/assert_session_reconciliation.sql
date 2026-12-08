WITH metrics AS (

    SELECT
        'source_sessions' AS model_name,
        COUNT(*) AS total_sessions
    FROM {{ source('ecommerce', 'website_sessions') }}

    UNION ALL

    SELECT 'stg_sessions', COUNT(*)
    FROM {{ ref('stg_sessions') }}

    UNION ALL

    SELECT 'fct_daily_sales', SUM(total_sessions)
    FROM {{ ref('fct_daily_sales') }}

    UNION ALL

    SELECT 'fct_channel_performance', SUM(total_sessions)
    FROM {{ ref('fct_channel_performance') }}

)

SELECT *
FROM metrics
WHERE total_sessions IS DISTINCT FROM (
    SELECT total_sessions
    FROM metrics
    WHERE model_name = 'source_sessions'
)
