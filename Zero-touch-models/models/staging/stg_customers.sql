{{
  config(
    materialized='view',
    pre_hook="{{ track_schema_changes('raw_data.customers', 'stg_customers') }}"
  )
}}

{#
  Zero-touch staging model for customers
  This model automatically adapts to schema changes in the source table
#}

{% set source_table = source('raw_data', 'customers') %}

{% set exclude_cols = [] %}
{% set include_cols = [] %}
{% set col_order = var('default_column_order', ['customer_id', 'created_at', 'updated_at']) %}

{% set transformations = {
    'created_at': 'created_at::timestamp_ntz',
    'updated_at': 'updated_at::timestamp_ntz',
    'email': 'lower(trim(email))',
    'first_name': 'trim(first_name)',
    'last_name': 'trim(last_name)'
} %}

{{ generate_dynamic_select(
    source_table=source_table,
    exclude_columns=exclude_cols,
    include_columns=include_cols,
    column_order=col_order,
    transformations=transformations
) }}
