{% macro optional_source_column(relation, column_name, sql_type) -%}
  {%- if execute -%}
    {%- set names = adapter.get_columns_in_relation(relation) | map(attribute='name') | map('lower') | list -%}
    {%- if column_name | lower in names -%}
      try_cast({{ adapter.quote(column_name) }} as {{ sql_type }})
    {%- else -%}
      cast(null as {{ sql_type }})
    {%- endif -%}
  {%- else -%}
    cast(null as {{ sql_type }})
  {%- endif -%}
{%- endmacro %}
