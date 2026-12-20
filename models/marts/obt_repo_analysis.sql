-- Granularidad: un registro por repositorio de GitHub.
select
    repo_id, repo_name, repo_url, owner_login, language_name,
    is_private, is_archived, is_fork, forks_count, size_reported
from {{ ref('int_repo_current') }}
