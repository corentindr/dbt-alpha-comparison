with orders as (
    select * from {{ ref('int_orders_with_customers') }}
),

final as (
    select
        order_key,
        customer_key,
        customer_name,
        market_segment,
        nation_key,
        status_code,
        status_description,
        order_date,
        date_trunc('month', order_date) as order_month,
        date_trunc('year', order_date)  as order_year,
        order_priority,
        clerk,
        total_price,
        line_item_count,
        total_quantity,
        total_net_price,
        total_gross_price,
        first_ship_date,
        last_ship_date,
        datediff('day', order_date, first_ship_date) as days_to_first_ship
    from orders
)

select * from final
