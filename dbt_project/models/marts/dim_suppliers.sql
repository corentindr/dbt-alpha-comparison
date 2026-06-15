with suppliers_enriched as (
    select * from {{ ref('int_suppliers_with_nations') }}
),

final as (
    select
        supplier_key,
        supplier_name,
        address,
        phone,
        account_balance,
        nation_key,
        nation_name,
        region_key,
        region_name
    from suppliers_enriched
)

select * from final
