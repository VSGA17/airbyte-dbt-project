
-- Verifica la consistencia de las estadisticas
-- individuales y agregadas de cada Pokemon.
-- La consulta debe devolver cero registros.

select
    pokemon_id,
    pokemon_name,
    total_stats,
    total_base_stats,
    avg_base_stat,
    hp,
    attack,
    defense,
    special_attack,
    special_defense,
    speed

from {{ ref('mart_pokemon_stats') }}

where
    total_stats is distinct from 6

    or hp is null
    or attack is null
    or defense is null
    or special_attack is null
    or special_defense is null
    or speed is null

    or total_base_stats is distinct from (
        hp + attack + defense
        + special_attack + special_defense + speed
    )

    or avg_base_stat is null

    or abs(
        avg_base_stat -
        (
            hp + attack + defense
            + special_attack + special_defense + speed
        ) / 6.0
    ) > 0.000001
