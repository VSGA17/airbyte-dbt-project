with source_data as (

    select *
    from {{ source('openweather', 'current_weather') }}

),

renamed as (

    select
        cast(id as bigint) as city_id,
        name as city_name,

        to_timestamp(cast(dt as double))
            as observation_timestamp,

        cast(json_extract(coord, '$.lat') as double)
            as latitude,

        cast(json_extract(coord, '$.lon') as double)
            as longitude,

        cast(json_extract(main, '$.temp') as double)
            as temperature_c,

        cast(json_extract(main, '$.feels_like') as double)
            as feels_like_c,

        cast(json_extract(main, '$.temp_min') as double)
            as min_temperature_c,

        cast(json_extract(main, '$.temp_max') as double)
            as max_temperature_c,

        cast(json_extract(main, '$.humidity') as integer)
            as humidity_pct,

        cast(json_extract(main, '$.pressure') as integer)
            as pressure_hpa,

        cast(json_extract(wind, '$.speed') as double)
            as wind_speed_ms,

        cast(json_extract(clouds, '$.all') as integer)
            as cloudiness_pct,

        json_extract_string(weather, '$[0].description')
            as weather_description,

        json_extract_string(sys, '$.country')
            as country_code,

        cast(visibility as integer) as visibility_m,

        _airbyte_raw_id as airbyte_raw_id,
        _airbyte_extracted_at as extracted_at

    from source_data

)

select *
from renamed
