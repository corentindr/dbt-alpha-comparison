with fct_orders as (
    select * from {{ ref('fct_orders') }}
),

final as (
    select
        customer_key,
        customer_name,
        market_segment,
        nation_key,
        count(*)                                as total_orders,
        sum(line_item_count)                    as total_line_items,
        sum(total_quantity)                     as total_quantity,
        sum(total_net_price)                    as total_net_revenue,
        sum(total_gross_price)                  as total_gross_revenue,
        avg(total_net_price)                    as avg_order_net_revenue,
        min(order_date)                         as first_order_date,
        max(order_date)                         as last_order_date,
        datediff('day', min(order_date), max(order_date)) as customer_tenure_days,
        countif(status_code = 'F')              as fulfilled_orders,
        countif(status_code = 'O')              as open_orders,
        countif(status_code = 'P')              as in_progress_orders
    from fct_orders
    group by 1, 2, 3, 4
)

select * from final
