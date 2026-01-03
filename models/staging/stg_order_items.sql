WITH source as (
    select
        order_id,
        item_id,
        product_id,
        quantity,
        list_price,
        discount
    from 
        {{source('localbike', 'order_items')}}
),

cleaned_data_order_items as (

    select
        cast(order_id as int64) as order_id,
        cast(item_id as int64) as item_id,
        cast(product_id as int64) as product_id,
        cast(quantity as int64) as quantity,
        cast(list_price as numeric) as list_price,
        cast(nullif(cast(discount as string), '') as numeric) as discount

    from source

)

select * from cleaned_data_order_items