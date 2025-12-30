with source as (

    select
        store_id,
        store_name,
        phone,
        email,
        street,
        city,
        state,
        zip_code
    from {{ source('localbike', 'stores') }}

),

cleaned_data_stores as (

    select
        cast(store_id as int64) as store_id,
        nullif(trim(cast(store_name as string)), '') as store_name,
        nullif(trim(cast(phone as string)), '') as phone,
        lower(nullif(trim(cast(email as string)), '')) as email,
        trim(cast(street as string)) as street,
        trim(cast(city as string)) as city,
        trim(cast(state as string)) as state,
        trim(cast(zip_code as string)) as zip_code

    from source

)

select * from cleaned_data_stores
