WITH source as (
    select
        order_id,
        customer_id,
        order_status,
        order_date,
        required_date,
        shipped_date,
        store_id,
        staff_id
    from 
        {{source('localbike', 'orders')}}
),

cleaned_data_orders as (

    select
        cast(order_id as int64) as order_id,
        cast(customer_id as int64) as customer_id,
        trim(cast(order_status as string)) as order_status,
        safe_cast(order_date as date) as order_date,
        safe_cast(required_date as date) as required_date,
        safe_cast(shipped_date as date) as shipped_date,
        cast(store_id as int64) as store_id,
        cast(staff_id as int64) as staff_id

    from source

)

select * from cleaned_data_orders