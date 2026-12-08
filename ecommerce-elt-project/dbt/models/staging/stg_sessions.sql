SELECT
    website_session_id,
    CAST(created_at AS TIMESTAMP) AS created_at,
    user_id,
    CAST(is_repeat_session AS INTEGER) = 1
        AS is_repeat_session,

    COALESCE(utm_source, 'direct') AS utm_source,
    COALESCE(utm_campaign, 'none') AS utm_campaign,
    utm_content,
    device_type,
    http_referer,

    CASE
        WHEN utm_source IS NOT NULL
            THEN utm_source
        WHEN http_referer IS NOT NULL
            THEN 'organic_referral'
        ELSE 'direct'
    END AS acquisition_channel,

    CAST(created_at AS DATE) AS session_date,
    CAST(DATE_TRUNC('month', created_at) AS DATE)
        AS session_month

FROM {{ source('ecommerce', 'website_sessions') }}
