-- models/marts/fct_customer_revenue.sql
-- Fact table: total revenue, order count, and AOV per customer

{{ config(materialized='table') }}

with orders as (
      select * from {{ ref('stg_orders') }}
      where order_status not in ('cancelled', 'returned')
  ),

customer_revenue as (
      select
          customer_id,
          region,
          count(distinct order_id)            as total_orders,
          sum(order_amount)                   as total_revenue,
          avg(order_amount)                   as avg_order_value,
          min(order_date)                     as first_order_date,
          max(order_date)                     as last_order_date,
          datediff('day',
              min(order_date),
              max(order_date))                as customer_tenure_days,
          case
              when sum(order_amount) >= 10000 then 'platinum'
              when sum(order_amount) >= 5000  then 'gold'
              when sum(order_amount) >= 1000  then 'silver'
              else 'bronze'
          end                                 as customer_tier
      from orders
      group by 1, 2
  )

select
    customer_id,
    region,
    total_orders,
    round(total_revenue, 2)    as total_revenue,
    round(avg_order_value, 2)  as avg_order_value,
    first_order_date,
    last_order_date,
    customer_tenure_days,
    customer_tier,
    current_timestamp()        as dbt_updated_at
from customer_revenue
