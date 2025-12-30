with source as (

    select
        product_id,
        product_name,
        brand_id,
        category_id,
        model_year,
        list_price
    from {{ source('localbike', 'products') }}

),

cleaned_data_products as (

    select
        cast(product_id as int64) as product_id,
        nullif(trim(cast(product_name as string)), '') as product_name,
        cast(brand_id as int64) as brand_id,
        cast(category_id as int64) as category_id,
        cast(model_year as int64) as model_year,
        cast(list_price as numeric) as list_price

    from source

)

select * from cleaned_data_products
