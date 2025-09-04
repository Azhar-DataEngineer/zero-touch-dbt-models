{{
  config(
    materialized='view',
    pre_hook="{{ track_schema_changes('raw_data.orders', 'stg_orders') }}"
  )
}}

{#
  Zero-touch staging model for orders
  Automatically handles new columns added to the orders table
#}

{% set source_table = source('raw_data', 'orders') %}

{% set exclude_cols = [] %}
{% set include_cols = [] %}
{% set col_order = var('default_column_order', ['order_id', 'customer_id', 'created_at', 'updated_at']) %}

{% set transformations = {
    'order_date': 'order_date::date',
    'created_at': 'created_at::timestamp_ntz',
    'updated_at': 'updated_at::timestamp_ntz',
    'total_amount': 'total_amount::decimal(10,2)',
    'status': 'upper(trim(status))'
} %}

{{ generate_dynamic_select(
    source_table=source_table,
    exclude_columns=exclude_cols,
    include_columns=include_cols,
    column_order=col_order,
    transformations=transformations
) }}
