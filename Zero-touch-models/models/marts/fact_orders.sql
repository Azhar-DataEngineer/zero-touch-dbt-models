{{
  config(
    materialized='table',
    pre_hook=[
      "{{ track_schema_changes('staging.stg_orders', 'fact_orders') }}",
      "{{ track_schema_changes('staging.stg_customers', 'fact_orders') }}",
      "{{ track_schema_changes('staging.stg_products', 'fact_orders') }}"
    ]
  )
}}

{#
  Order fact table with zero-touch capabilities
  Automatically includes new columns from any related staging model
#}

with orders_base as (
  select * from {{ ref('stg_orders') }}
),

customer_data as (
  select 
    customer_id,
    first_name,
    last_name,
    email
  from {{ ref('stg_customers') }}
),

order_details as (
  select 
    ob.*,
    cd.first_name as customer_first_name,
    cd.last_name as customer_last_name,
    cd.email as customer_email,
    
    -- Dynamic date calculations
    date_part('year', ob.order_date) as order_year,
    date_part('month', ob.order_date) as order_month,
    date_part('day', ob.order_date) as order_day,
    dayname(ob.order_date) as order_day_name,
    
    -- Order categorization
    case 
      when ob.total_amount >= 1000 then 'HIGH_VALUE'
      when ob.total_amount >= 500 then 'MEDIUM_VALUE'
      when ob.total_amount >= 100 then 'LOW_VALUE'
      else 'MINIMAL_VALUE'
    end as order_value_tier,
    
    -- Days since order
    datediff('day', ob.order_date, current_date()) as days_since_order
    
  from orders_base ob
  left join customer_data cd
    on ob.customer_id = cd.customer_id
)

select * from order_details
