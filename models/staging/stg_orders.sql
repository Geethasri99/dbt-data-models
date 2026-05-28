-- models/staging/stg_orders.sql
-- Staging model: clean and rename raw orders from source

{{ config(materialized='view') }}

with source as (
      select * from {{ source('raw', 'orders') }}
  ),

renamed as (
      select
          order_id                                    as order_id,
          customer_id                                 as customer_id,
          cast(order_date as date)                    as order_date,
          lower(trim(status))                         as order_status,
          round(cast(amount as numeric), 2)           as order_amount,
          upper(trim(currency))                       as currency,
          lower(trim(region))                         as region,
          cast(created_at as timestamp)               as created_at

      from source
      where order_id is not null
        and customer_id is not null
        and amount > 0
  )

select * from renamed
