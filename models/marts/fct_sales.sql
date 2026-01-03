select
  order_id,
  item_id,
  order_date,
  store_id,
  store_name,
  customer_id,
  product_id,

  quantity,
  list_price,
  discount,
  unit_price,

  gross_revenue,
  discount_amount,
  net_revenue
from {{ ref('int_order_items_enriched') }}