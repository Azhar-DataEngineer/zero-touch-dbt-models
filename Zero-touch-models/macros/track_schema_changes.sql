{% macro track_schema_changes(source_table, model_name) %}
  {#
    This macro tracks schema changes for a given source table
    Args:
      source_table: The source table to track
      model_name: The dbt model name for tracking
  #}
  
  {% if var('schema_change_tracking_enabled', true) %}
    {% set tracking_table = var('schema_change_log_table', 'schema_changes_log') %}
    
    {% set relation = adapter.get_relation(
      database=target.database,
      schema=source_table.split('.')[0] if '.' in source_table else target.schema,
      identifier=source_table.split('.')[1] if '.' in source_table else source_table
    ) %}
    
    {% if relation %}
      {% set columns_query %}
        select 
          column_name,
          data_type,
          is_nullable,
          column_default,
          ordinal_position
        from {{ target.database }}.information_schema.columns
        where table_schema = '{{ relation.schema.upper() }}'
          and table_name = '{{ relation.identifier.upper() }}'
        order by ordinal_position
      {% endset %}
      
      {% set results = run_query(columns_query) %}
      
      {% for row in results %}
        {% set insert_sql %}
          insert into {{ target.database }}.{{ target.schema }}.{{ tracking_table }}
          (table_name, model_name, column_name, data_type, is_nullable, column_default, ordinal_position, tracked_at)
          select 
            '{{ source_table }}',
            '{{ model_name }}',
            '{{ row[0] }}',
            '{{ row[1] }}',
            '{{ row[2] }}',
            '{{ row[3] if row[3] else "NULL" }}',
            {{ row[4] }},
            current_timestamp()
          where not exists (
            select 1 from {{ target.database }}.{{ target.schema }}.{{ tracking_table }}
            where table_name = '{{ source_table }}'
              and column_name = '{{ row[0] }}'
              and data_type = '{{ row[1] }}'
              and date(tracked_at) = current_date()
          )
        {% endset %}
        
        {% do run_query(insert_sql) %}
      {% endfor %}
    {% endif %}
  {% endif %}
{% endmacro %}
