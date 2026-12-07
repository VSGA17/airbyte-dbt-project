with pokemon_stats as (

    select *
    from {{ ref('int_pokemon_stats') }}

),

aggregated as (

    select
        pokemon_id,
        pokemon_name,
        height_m,
        weight_kg,
        base_experience,

        max(case when stat_name = 'hp'
            then base_stat end) as hp,

        max(case when stat_name = 'attack'
            then base_stat end) as attack,

        max(case when stat_name = 'defense'
            then base_stat end) as defense,

        max(case when stat_name = 'special-attack'
            then base_stat end) as special_attack,

        max(case when stat_name = 'special-defense'
            then base_stat end) as special_defense,

        max(case when stat_name = 'speed'
            then base_stat end) as speed,

        count(*) as total_stats,
        sum(base_stat) as total_base_stats,
        avg(base_stat) as avg_base_stat,
        sum(effort) as total_effort,
        max(extracted_at) as extracted_at

    from pokemon_stats

    group by
        pokemon_id,
        pokemon_name,
        height_m,
        weight_kg,
        base_experience

)

select *
from aggregated
