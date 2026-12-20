-- Pregunta analítica de la clase 4: repositorios públicos no archivados.
select
    coalesce(owner_login, 'Sin propietario informado') as owner_login,
    coalesce(language_name, 'Sin lenguaje informado') as language_name,
    count(*) as repository_count,
    sum(forks_count) as total_forks
from {{ ref('obt_repo_analysis') }}
where is_private = false and is_archived = false
group by 1, 2
