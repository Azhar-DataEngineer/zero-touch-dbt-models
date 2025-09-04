{% macro get_dynamic_columns(source_table, exclude_columns=[], include_columns=[], column_order=[]) %}
  {# 
    This macro dynamically retrieves columns from a source table
    Args:
      source_table: The table to get columns from (format: 'schema.table' or relation object)
      exclude_columns: List of columns to exclude
      include_columns: List of specific columns to include (if empty, includes all)
      column_order: List of columns that should appear first in order
  #}
  
  {% set relation = adapter.get_relation(
    database=target.database,
    schema=source_table.split('.')[0] if '.' in source_table else target.schema,
    identifier=source_table.split('.')[1] if '.' in source_table else source_table
  ) %}
  
  {% if not relation %}
    {{ exceptions.raise_compiler_error("Table " ~ source_table ~ " does not exist") }}
  {% endif %}
  
  {% set columns_query %}
    select column_name, data_type, ordinal_position
    from {{ target.database }}.information_schema.columns
    where table_schema = '{{ relation.schema.upper() }}'
      and table_name = '{{ relation.identifier.upper() }}'
    order by ordinal_position
  {% endset %}
  
  {% set results = run_query(columns_query) %}
  {% set all_columns = [] %}
  
  {% for row in results %}
    {% set column_name = row[0]|lower %}
    {% set data_type = row[1] %}
    
    {# Apply include/exclude filters #}
    {% if include_columns and column_name not in include_columns %}
      {% continue %}
    {% endif %}
    
    {% if column_name in exclude_columns %}
      {% continue %}
    {% endif %}
    
    {% do all_columns.append(column_name) %}
  {% endfor %}
  
  {# Apply column ordering #}
  {% set ordered_columns = [] %}
  
  {# First add columns in specified order #}
  {% for col in column_order %}
    {% if col in all_columns %}
      {% do ordered_columns.append(col) %}
    {% endif %}
  {% endfor %}
  
  {# Then add remaining columns #}
  {% for col in all_columns %}
    {% if col not in ordered_columns %}
      {% do ordered_columns.append(col) %}
    {% endif %}
  {% endfor %}
  
  {{ return(ordered_columns) }}
{% endmacro %}
