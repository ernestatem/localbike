with stock as (

    select
        store_id,
        store_name,
        product_id,
        product_name,
        brand_id,
        category_id,
        stock_quantity,
        stock_status,
        is_out_of_stock,
        is_low_stock
    from {{ ref('int_stock_enriched') }}

),

anchor as (
    select
        max(order_date) as anchor_date
    from {{ ref('fct_sales') }}
),

sales_window as (

    select
        fs.store_id,
        fs.product_id,
        sum(fs.quantity) as quantity_sold_window
    from {{ ref('fct_sales') }} fs
    cross join anchor a
    where fs.quantity > 0
      and fs.order_date between date_sub(a.anchor_date, interval 30 day) and a.anchor_date
    group by
        fs.store_id,
        fs.product_id

),

final as (

    select
        s.store_name,
        s.product_name,
        s.brand_id,
        s.category_id,

        s.stock_quantity,
        coalesce(sw.quantity_sold_window, 0) as quantity_sold_last_30d,

        case
            when coalesce(sw.quantity_sold_window, 0) = 0 then null
            else safe_divide(s.stock_quantity, safe_divide(sw.quantity_sold_window, 30))
        end as days_of_cover,

        s.stock_status,
        s.is_out_of_stock,
        s.is_low_stock,

        case
            when s.stock_quantity <= 0 then 'critical'
            when s.stock_quantity <= 5 then 'high'
            when coalesce(sw.quantity_sold_window, 0) > 0
                 and safe_divide(s.stock_quantity, safe_divide(sw.quantity_sold_window, 30)) < 7
                 then 'medium'
            else 'low'
        end as stock_risk_level

    from stock s
    left join sales_window sw
        on s.store_id = sw.store_id
       and s.product_id = sw.product_id

)

select * from final