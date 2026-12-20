with normalized as (
    select
        repo_id,
        repo_name,
        repo_url,
        nullif(trim(json_extract_string(owner_json, '$.login')), '') as owner_login,
        language_name,
        is_private,
        is_archived,
        is_fork,
        forks_count,
        size_reported,
        source_updated_at,
        extracted_at
    from {{ ref('stg_github_repositories') }}
    where repo_id is not null
), ranked as (
    select *,
        row_number() over (
            partition by repo_id
            order by coalesce(extracted_at, source_updated_at) desc nulls last,
                     source_updated_at desc nulls last,
                     repo_name, repo_url, owner_login, language_name,
                     is_private, is_archived, is_fork, forks_count, size_reported
        ) as row_rank
    from normalized
)
select
    repo_id, repo_name, repo_url, owner_login, language_name,
    is_private, is_archived, is_fork, forks_count, size_reported
from ranked
where row_rank = 1
