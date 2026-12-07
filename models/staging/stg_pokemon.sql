with source_data as (

    select *
    from {{ source('pokeapi', 'pokemon') }}

),

renamed as (

    select
        cast(id as bigint) as pokemon_id,
        name as pokemon_name,
        cast(height as integer) as height_dm,
        cast(weight as integer) as weight_hg,
        cast(base_experience as integer) as base_experience,
        cast(is_default as boolean) as is_default,
        cast("order" as integer) as pokemon_order,
        stats as stats_json,
        types as types_json,
        abilities as abilities_json,
        _airbyte_raw_id as airbyte_raw_id,
        _airbyte_extracted_at as extracted_at

    from source_data

)

select *
from renamed
