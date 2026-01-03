with sales as (

    select
        product_id,
        order_id,
        order_date,
        quantity,
        net_revenue,
        discount_amount
    from {{ ref('fct_sales') }}

),

products as (

    select
        product_id,
        product_name,
        brand_id,
        category_id,
        model_year
    from {{ ref('stg_products') }}

),

anchor as (
    select
        max(order_date) as anchor_date
    from {{ ref('fct_sales') }}
),

agg_all_time as (

    select
        product_id,

        count(distinct order_id) as orders_count_all_time,

        sum(case when quantity > 0 then quantity else 0 end) as qty_sold_all_time,

        sum(net_revenue) as net_revenue_all_time,
        sum(case when quantity > 0 then discount_amount else 0 end) as discount_amount_all_time

    from sales
    group by product_id

),

agg_last_30d as (

    select
        s.product_id,

        count(distinct s.order_id) as orders_count_last_30d,

        sum(case when s.quantity > 0 then s.quantity else 0 end) as qty_sold_last_30d,

        sum(s.net_revenue) as net_revenue_last_30d,
        sum(case when s.quantity > 0 then s.discount_amount else 0 end) as discount_amount_last_30d

    from sales s
    cross join anchor a
    where s.order_date between date_sub(a.anchor_date, interval 30 day) and a.anchor_date
    group by s.product_id

),

final as (

    select
        p.product_id,
        p.product_name,
        p.brand_id,
        p.category_id,
        p.model_year,

        -- All time
        coalesce(a.orders_count_all_time, 0) as orders_count_all_time,
        coalesce(a.qty_sold_all_time, 0) as qty_sold_all_time,
        coalesce(a.net_revenue_all_time, 0) as net_revenue_all_time,
        coalesce(a.discount_amount_all_time, 0) as discount_amount_all_time,

        -- Last 30 days (anchored)
        coalesce(l.orders_count_last_30d, 0) as orders_count_last_30d,
        coalesce(l.qty_sold_last_30d, 0) as qty_sold_last_30d,
        coalesce(l.net_revenue_last_30d, 0) as net_revenue_last_30d,
        coalesce(l.discount_amount_last_30d, 0) as discount_amount_last_30d

    from products p
    left join agg_all_time a
        on p.product_id = a.product_id
    left join agg_last_30d l
        on p.product_id = l.product_id

)

select * from final