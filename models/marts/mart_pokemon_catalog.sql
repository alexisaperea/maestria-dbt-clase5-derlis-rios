-- Catálogo independiente: no existe una clave de negocio común con GitHub.
select
    pokemon_name,
    pokemon_url,
    count(*) as source_record_count
from {{ ref('stg_pokemon') }}
where pokemon_name is not null and pokemon_url is not null
group by 1, 2
