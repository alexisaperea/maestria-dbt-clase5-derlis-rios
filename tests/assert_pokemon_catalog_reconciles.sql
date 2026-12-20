-- Reconciliacion del catalogo por nombre y URL con el staging valido.
with expected as (
    select pokemon_name, pokemon_url, count(*) as source_record_count
    from {{ ref('stg_pokemon') }}
    where pokemon_name is not null and pokemon_url is not null
    group by 1, 2
), actual as (
    select pokemon_name, pokemon_url, source_record_count
    from {{ ref('mart_pokemon_catalog') }}
)
select
    coalesce(e.pokemon_name, a.pokemon_name) as pokemon_name,
    coalesce(e.pokemon_url, a.pokemon_url) as pokemon_url,
    e.source_record_count as expected_count,
    a.source_record_count as actual_count
from expected e
full outer join actual a
    on e.pokemon_name = a.pokemon_name
   and e.pokemon_url = a.pokemon_url
where e.source_record_count is distinct from a.source_record_count
