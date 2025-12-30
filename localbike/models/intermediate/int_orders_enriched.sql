with orders as (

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

customers as (

    select
        customer_id,
        first_name,
        last_name,
        email,
        city as customer_city,
        state as customer_state
    from {{ ref('stg_customers') }}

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
        o.order_id,
        o.customer_id,
        o.store_id,
        o.staff_id,

        o.order_status,
        o.order_date,
        o.required_date,
        o.shipped_date,

        c.first_name as customer_first_name,
        c.last_name as customer_last_name,
        c.email as customer_email,
        c.customer_city,
        c.customer_state,

        s.store_name,
        s.store_city,
        s.store_state,

        case
            when o.shipped_date is null then false
            else true
        end as is_shipped,

        case
            when o.shipped_date is null then null
            when o.required_date is null then null
            when o.shipped_date <= o.required_date then true
            else false
        end as shipped_on_time,

        case
            when o.shipped_date is null then null
            when o.order_date is null then null
            else date_diff(o.shipped_date, o.order_date, day)
        end as shipping_delay_days,

        case
            when o.required_date is null or o.order_date is null then null
            else date_diff(o.required_date, o.order_date, day)
        end as promised_lead_time_days,

        case
            when o.shipped_date is null then 'not_shipped'
            when o.required_date is null then 'shipped_unknown_sla'
            when o.shipped_date <= o.required_date then 'shipped_on_time'
            else 'shipped_late'
        end as shipping_status

    from orders o
    left join customers c
        on o.customer_id = c.customer_id
    left join stores s
        on o.store_id = s.store_id

)

select * from final