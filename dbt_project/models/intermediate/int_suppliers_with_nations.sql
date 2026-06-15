with suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),

nations as (
    select * from {{ ref('stg_tpch__nations') }}
),

regions as (
    select * from {{ ref('stg_tpch__regions') }}
),

final as (
    select
        suppliers.supplier_key,
        suppliers.supplier_name,
        suppliers.address,
        suppliers.phone,
        suppliers.account_balance,
        nations.nation_key,
        nations.nation_name,
        regions.region_key,
        regions.region_name
    from suppliers
    inner join nations using (nation_key)
    inner join regions using (region_key)
)

select * from final
