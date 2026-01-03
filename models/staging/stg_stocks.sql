with source as (

    select
        store_id,
        product_id,
        quantity
    from {{ source('localbike', 'stocks') }}

),

cleaned_data_stocks as (

    select
        cast(store_id as int64) as store_id,
        cast(product_id as int64) as product_id,
        cast(quantity as int64) as quantity
    from source

)

select * from cleaned_data_stocks
