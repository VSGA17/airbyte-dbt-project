SELECT
    session_month,
    acquisition_channel,
    utm_source,
    utm_campaign,
    device_type,
    COUNT(*) AS duplicates

FROM {{ ref('fct_channel_performance') }}

GROUP BY
    session_month,
    acquisition_channel,
    utm_source,
    utm_campaign,
    device_type

HAVING COUNT(*) > 1
