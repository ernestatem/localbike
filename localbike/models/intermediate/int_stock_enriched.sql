with stocks as (

    select
        store_id,
        product_id,
        quantity as stock_quantity
    from {{ ref('stg_stocks') }}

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

final as (

    select
        s.store_id,
        s.product_id,

        s.stock_quantity,

        p.product_name,
        p.brand_id,
        p.category_id,
        p.model_year,
        p.product_list_price,

        st.store_name,
        st.store_city,
        st.store_state,

        case 
            when coalesce(stock_quantity, 0) <= 0 then true 
            else false 
        end as is_out_of_stock,

        case 
            when coalesce(stock_quantity, 0) > 0 and coalesce(stock_quantity, 0) <= 5 then true 
            else false 
        end as is_low_stock,

        case
            when s.stock_quantity is null then 'unknown'
            when s.stock_quantity <= 0 then 'out_of_stock'
            when s.stock_quantity <= 5 then 'low_stock'
            when s.stock_quantity <= 20 then 'normal_stock'
            else 'over_stock'
        end as stock_status

    from stocks s
    left join products p
        on s.product_id = p.product_id
    left join stores st
        on s.store_id = st.store_id

)

select * from final