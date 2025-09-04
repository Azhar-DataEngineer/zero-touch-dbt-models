{% macro generate_dynamic_select(source_table, exclude_columns=[], include_columns=[], column_order=[], transformations={}) %}
  {#
    This macro generates a dynamic SELECT statement with column transformations
    Args:
      source_table: The source table to select from
      exclude_columns: List of columns to exclude
      include_columns: List of specific columns to include
      column_order: List of columns that should appear first
      transformations: Dict of column transformations {'column_name': 'transformation_sql'}
  #}
  
  {% set columns = get_dynamic_columns(
    source_table=source_table,
    exclude_columns=exclude_columns,
    include_columns=include_columns,
    column_order=column_order
  ) %}
  
  {% set select_list = [] %}
  
  {% for column in columns %}
    {% if column in transformations %}
      {% set column_sql = transformations[column] ~ " as " ~ column %}
    {% else %}
      {% set column_sql = column %}
    {% endif %}
    
    {% do select_list.append("    " ~ column_sql) %}
  {% endfor %}
  
  {% set select_statement %}
select
{{ select_list | join(',\n') }}
from {{ source_table }}
  {% endset %}
  
  {{ return(select_statement) }}
{% endmacro %}
