with orders as (
    select * from {{ ref('stg_tpch__orders') }}
),

lineitems as (
    select * from {{ ref('stg_tpch__lineitems') }}
),

order_totals as (
    select
        order_key,
        count(*)                as line_item_count,
        sum(quantity)           as total_quantity,
        sum(extended_price)     as total_extended_price,
        sum(net_price)          as total_net_price,
        sum(gross_price)        as total_gross_price,
        min(ship_date)          as first_ship_date,
        max(ship_date)          as last_ship_date
    from lineitems
    group by 1
),

final as (
    select
        orders.order_key,
        orders.customer_key,
        orders.status_code,
        orders.status_description,
        orders.order_date,
        orders.order_priority,
        orders.clerk,
        orders.total_price,
        order_totals.line_item_count,
        order_totals.total_quantity,
        order_totals.total_extended_price,
        order_totals.total_net_price,
        order_totals.total_gross_price,
        order_totals.first_ship_date,
        order_totals.last_ship_date
    from orders
    left join order_totals using (order_key)
)

select * from final
