
-- Verifica la consistencia de las temperaturas
-- reportadas por OpenWeather.
-- La consulta debe devolver cero registros.

select
    city_id,
    city_name,
    observation_timestamp,
    min_temperature_c,
    temperature_c,
    max_temperature_c

from {{ ref('mart_weather') }}

where
    min_temperature_c > max_temperature_c

    or temperature_c < min_temperature_c

    or temperature_c > max_temperature_c
