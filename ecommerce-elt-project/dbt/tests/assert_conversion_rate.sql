SELECT
    'daily_sales' AS model_name,
    total_sessions,
    converted_sessions,
    conversion_rate
FROM {{ ref('fct_daily_sales') }}
WHERE
    conversion_rate < 0
    OR conversion_rate > 100
    OR converted_sessions > total_sessions
    OR converted_sessions < 0

UNION ALL

SELECT
    'channel_performance',
    total_sessions,
    converted_sessions,
    conversion_rate
FROM {{ ref('fct_channel_performance') }}
WHERE
    conversion_rate < 0
    OR conversion_rate > 100
    OR converted_sessions > total_sessions
    OR converted_sessions < 0
