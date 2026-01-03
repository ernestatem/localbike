with base as (
  select
    order_date,
    store_name,
    order_id,
    net_revenue,
    discount_amount
  from {{ ref('fct_sales') }}
),

agg as (
  select
    order_date,
    store_name,

    count(distinct order_id) as orders_count,
    round(sum(net_revenue),2) as net_revenue_sales,
    round(sum(discount_amount),2) as discount_amount_sales,

    round(safe_divide(sum(net_revenue), count(distinct order_id)),2) as avg_order_value
  from base
  group by 1, 2
)

select * from agg
