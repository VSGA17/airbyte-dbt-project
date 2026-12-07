with weather as (

    select *
    from {{ ref('stg_openweather') }}

),

enriched as (

    select
        city_id,
        city_name,
        country_code,
        observation_timestamp,

        cast(observation_timestamp at time zone 'UTC' as date)
            as observation_date_utc,

        latitude,
        longitude,
        temperature_c,
        feels_like_c,
        min_temperature_c,
        max_temperature_c,

        round(feels_like_c - temperature_c, 2)
            as thermal_difference_c,

        humidity_pct,
        pressure_hpa,
        wind_speed_ms,

        round(wind_speed_ms * 3.6, 2)
            as wind_speed_kmh,

        cloudiness_pct,
        weather_description,

        visibility_m / 1000.0
            as visibility_km,

        case
            when temperature_c is null then null
            when temperature_c < 10 then 'cold'
            when temperature_c < 20 then 'mild'
            when temperature_c < 30 then 'warm'
            else 'hot'
        end as temperature_category,

        case
            when humidity_pct is null then null
            when humidity_pct < 40 then 'low'
            when humidity_pct <= 70 then 'moderate'
            else 'high'
        end as humidity_category,

        extracted_at

    from weather

)

select *
from enriched
