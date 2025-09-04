{{
  config(
    materialized='view',
    pre_hook="{{ track_schema_changes('raw_data.products', 'stg_products') }}"
  )
}}

{#
  Zero-touch staging model for products
  Dynamically includes all columns from the products source
#}

{% set source_table = source('raw_data', 'products') %}

{% set exclude_cols = [] %}
{% set include_cols = [] %}
{% set col_order = var('default_column_order', ['product_id', 'created_at', 'updated_at']) %}

{% set transformations = {
    'created_at': 'created_at::timestamp_ntz',
    'updated_at': 'updated_at::timestamp_ntz',
    'price': 'price::decimal(10,2)',
    'product_name': 'trim(product_name)',
    'category': 'upper(trim(category))'
} %}

{{ generate_dynamic_select(
    source_table=source_table,
    exclude_columns=exclude_cols,
    include_columns=include_cols,
    column_order=col_order,
    transformations=transformations
) }}
