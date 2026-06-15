with parts as (
    select * from {{ ref('stg_tpch__parts') }}
),

part_suppliers as (
    select * from {{ ref('stg_tpch__part_suppliers') }}
),

suppliers as (
    select * from {{ ref('stg_tpch__suppliers') }}
),

final as (
    select
        parts.part_key,
        parts.part_name,
        parts.manufacturer,
        parts.brand,
        parts.part_type,
        parts.size,
        parts.container_type,
        parts.retail_price,
        suppliers.supplier_key,
        suppliers.supplier_name,
        suppliers.nation_key as supplier_nation_key,
        part_suppliers.available_quantity,
        part_suppliers.supply_cost
    from parts
    inner join part_suppliers using (part_key)
    inner join suppliers using (supplier_key)
)

select * from final
