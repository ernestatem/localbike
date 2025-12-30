WITH source as (
    select
        customer_id,
        first_name,
        last_name,
        phone,
        email,
        street,
        city,
        state,
        zip_code
    from 
        {{source('localbike', 'customers')}}
),

cleaned_data_customers as (

    select
        cast(customer_id as int64) as customer_id,
        trim(cast(first_name as string)) as first_name,
        trim(cast(last_name as string)) as last_name,
        nullif(trim(cast(phone as string)), '') as phone,
        lower(nullif(trim(cast(email as string)), '')) as email,
        trim(cast(street as string)) as street,
        trim(cast(city as string)) as city,
        trim(cast(state as string)) as state,
        trim(cast(zip_code as string)) as zip_code

    from source

)

select * from cleaned_data_customers