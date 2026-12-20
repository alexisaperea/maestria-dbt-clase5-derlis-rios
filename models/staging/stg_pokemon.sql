select
    lower(nullif(trim(cast(name as varchar)), '')) as pokemon_name,
    nullif(trim(cast(url as varchar)), '') as pokemon_url,
    cast(_airbyte_raw_id as varchar) as record_id
from {{ source('pokemon_airbyte', 'pokemon_raw') }}
