with customers as (
    select * from {{ ref('stg_tpch__customers') }}
),

nations as (
    select * from {{ ref('int_nations_with_regions') }}
),

final as (
    select
        customers.customer_key,
        customers.customer_name,
        customers.address,
        customers.phone,
        customers.account_balance,
        customers.market_segment,
        nations.nation_key,
        nations.nation_name,
        nations.region_key,
        nations.region_name
    from customers
    inner join nations using (nation_key)
)

select * from final
