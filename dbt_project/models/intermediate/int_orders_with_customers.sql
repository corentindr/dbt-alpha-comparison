with orders as (
    select * from {{ ref('int_orders_with_items') }}
),

customers as (
    select * from {{ ref('stg_tpch__customers') }}
),

final as (
    select
        orders.order_key,
        orders.customer_key,
        customers.customer_name,
        customers.market_segment,
        customers.nation_key,
        orders.status_code,
        orders.status_description,
        orders.order_date,
        orders.order_priority,
        orders.clerk,
        orders.total_price,
        orders.line_item_count,
        orders.total_quantity,
        orders.total_net_price,
        orders.total_gross_price,
        orders.first_ship_date,
        orders.last_ship_date
    from orders
    inner join customers using (customer_key)
)

select * from final
