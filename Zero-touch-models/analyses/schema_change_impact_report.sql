-- Analysis: Schema Change Impact Report
-- This analysis shows how schema changes are tracked and their impact

{% set tracking_table = var('schema_change_log_table', 'schema_changes_log') %}

with schema_changes as (
  select 
    table_name,
    model_name,
    column_name,
    data_type,
    tracked_at,
    date(tracked_at) as change_date
  from {{ target.database }}.{{ target.schema }}.{{ tracking_table }}
  where column_name != 'SCHEMA_CHANGE'
),

change_summary as (
  select 
    table_name,
    model_name,
    change_date,
    count(*) as total_columns,
    count(distinct column_name) as unique_columns,
    listagg(column_name, ', ') within group (order by column_name) as column_list
  from schema_changes
  group by table_name, model_name, change_date
),

daily_changes as (
  select 
    change_date,
    count(distinct table_name) as tables_tracked,
    count(distinct model_name) as models_affected,
    sum(total_columns) as total_column_tracks
  from change_summary
  group by change_date
)

select 
  'Schema Change Summary' as report_type,
  cs.table_name,
  cs.model_name,
  cs.change_date,
  cs.total_columns,
  cs.unique_columns,
  cs.column_list,
  dc.tables_tracked as daily_tables_tracked,
  dc.models_affected as daily_models_affected
from change_summary cs
join daily_changes dc
  on cs.change_date = dc.change_date
order by cs.change_date desc, cs.table_name
