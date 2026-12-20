-- Reconciliacion: la cantidad y suma de forks deben coincidir con la OBT.
with expected as (
    select
        coalesce(owner_login, 'Sin propietario informado') as owner_login,
        coalesce(language_name, 'Sin lenguaje informado') as language_name,
        count(*) as repository_count,
        sum(forks_count) as total_forks
    from {{ ref('obt_repo_analysis') }}
    where is_private = false and is_archived = false
    group by 1, 2
), actual as (
    select owner_login, language_name, repository_count, total_forks
    from {{ ref('mart_repo_owner_language') }}
)
select
    coalesce(e.owner_login, a.owner_login) as owner_login,
    coalesce(e.language_name, a.language_name) as language_name,
    e.repository_count as expected_count,
    a.repository_count as actual_count,
    e.total_forks as expected_forks,
    a.total_forks as actual_forks
from expected e
full outer join actual a
    on e.owner_login = a.owner_login
   and e.language_name = a.language_name
where e.repository_count is distinct from a.repository_count
   or e.total_forks is distinct from a.total_forks
