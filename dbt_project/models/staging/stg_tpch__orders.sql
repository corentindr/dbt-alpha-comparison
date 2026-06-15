with source as (
    select * from {{ ref('tpch_orders') }}
),

renamed as (
    select
        o_orderkey      as order_key,
        o_custkey       as customer_key,
        o_orderstatus   as status_code,
        case o_orderstatus
            when 'O' then 'open'
            when 'F' then 'fulfilled'
            when 'P' then 'in_progress'
            else 'unknown'
        end             as status_description,
        o_totalprice    as total_price,
        o_orderdate     as order_date,
        o_orderpriority as order_priority,
        o_clerk         as clerk,
        o_shippriority  as ship_priority,
        o_comment       as comment
    from source
)

select * from renamed
