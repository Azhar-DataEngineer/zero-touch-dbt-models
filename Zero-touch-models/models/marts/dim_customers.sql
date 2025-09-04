{{
  config(
    materialized='table',
    pre_hook=[
      "{{ track_schema_changes('staging.stg_customers', 'dim_customers') }}",
      "{{ track_schema_changes('staging.stg_orders', 'dim_customers') }}"
    ]
  )
}}

{#
  Customer dimension with zero-touch capabilities
  Automatically adapts when staging models change
#}

with customer_base as (
  select * from {{ ref('stg_customers') }}
),

customer_metrics as (
  select 
    customer_id,
    count(*) as total_orders,
    sum(total_amount) as lifetime_value,
    min(order_date) as first_order_date,
    max(order_date) as last_order_date
  from {{ ref('stg_orders') }}
  group by customer_id
),

customer_enhanced as (
  select 
    cb.*,
    coalesce(cm.total_orders, 0) as total_orders,
    coalesce(cm.lifetime_value, 0) as lifetime_value,
    cm.first_order_date,
    cm.last_order_date,
    case 
      when cm.total_orders >= 10 then 'VIP'
      when cm.total_orders >= 5 then 'FREQUENT'
      when cm.total_orders >= 1 then 'REGULAR'
      else 'NEW'
    end as customer_tier
  from customer_base cb
  left join customer_metrics cm
    on cb.customer_id = cm.customer_id
)

select * from customer_enhanced
