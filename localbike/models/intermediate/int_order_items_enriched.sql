with order_items as (

    select
        order_id,
        item_id,
        product_id,
        quantity,
        list_price as item_list_price,
        coalesce(discount, 0) as discount_rate
    from {{ ref('stg_order_items') }}

),

orders as (

    select
        order_id,
        customer_id,
        store_id,
        staff_id,
        order_status,
        order_date,
        required_date,
        shipped_date
    from {{ ref('stg_orders') }}

),

products as (

    select
        product_id,
        product_name,
        brand_id,
        category_id,
        model_year,
        list_price as product_list_price
    from {{ ref('stg_products') }}

),

stores as (

    select
        store_id,
        store_name,
        city as store_city,
        state as store_state
    from {{ ref('stg_stores') }}

),

joined as (

    select
        oi.order_id,
        oi.item_id,
        oi.product_id,
        o.customer_id,
        o.store_id,
        o.staff_id,

        o.order_status,
        o.order_date,
        o.required_date,
        o.shipped_date,

        p.product_name,
        p.brand_id,
        p.category_id,
        p.model_year,

        s.store_name,
        s.store_city,
        s.store_state,

        oi.quantity,
        oi.item_list_price as list_price,
        oi.discount_rate as discount

    from order_items oi
    left join orders o
        on oi.order_id = o.order_id
    left join products p
        on oi.product_id = p.product_id
    left join stores s
        on o.store_id = s.store_id

),

final as (

    select
        *,
        round((list_price * (1 - discount)),2) as unit_price,
        round((quantity * list_price),2) as gross_revenue,
        round((quantity * list_price * discount),2) as discount_amount,
        round((quantity * list_price * (1 - discount)),2) as net_revenue

    from joined

)

select * from final