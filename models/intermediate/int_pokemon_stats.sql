with pokemon as (

    select *
    from {{ ref('stg_pokemon') }}

),

expanded_stats as (

    select
        p.pokemon_id,
        p.pokemon_name,
        p.height_dm / 10.0 as height_m,
        p.weight_hg / 10.0 as weight_kg,
        p.base_experience,

        json_extract_string(s.value, '$.stat.name')
            as stat_name,

        cast(json_extract(s.value, '$.base_stat') as integer)
            as base_stat,

        cast(json_extract(s.value, '$.effort') as integer)
            as effort,

        p.extracted_at

    from pokemon as p
    cross join lateral json_each(p.stats_json) as s

)

select *
from expanded_stats
