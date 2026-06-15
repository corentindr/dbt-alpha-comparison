with parts as (
    select * from {{ ref('stg_tpch__parts') }}
),

final as (
    select
        part_key,
        part_name,
        manufacturer,
        brand,
        part_type,
        size,
        container_type,
        retail_price
    from parts
)

select * from final
