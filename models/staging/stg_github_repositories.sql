{% set raw = source('github_airbyte', 'repositories_raw') %}
select
    try_cast(id as bigint) as repo_id,
    nullif(trim(cast(name as varchar)), '') as repo_name,
    nullif(trim(cast(url as varchar)), '') as repo_url,
    try_cast(owner as json) as owner_json,
    nullif(trim(cast(language as varchar)), '') as language_name,
    try_cast("private" as boolean) as is_private,
    try_cast("archived" as boolean) as is_archived,
    try_cast("fork" as boolean) as is_fork,
    try_cast(forks_count as bigint) as forks_count,
    try_cast(size as bigint) as size_reported,
    try_cast(updated_at as timestamptz) as source_updated_at,
    {{ optional_source_column(raw, '_airbyte_extracted_at', 'timestamptz') }} as extracted_at
from {{ raw }}
