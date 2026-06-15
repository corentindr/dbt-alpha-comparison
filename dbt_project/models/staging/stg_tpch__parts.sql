with source as (
    select * from {{ ref('tpch_part') }}
),

renamed as (
    select
        p_partkey       as part_key,
        p_name          as part_name,
        p_mfgr          as manufacturer,
        p_brand         as brand,
        p_type          as part_type,
        p_size          as size,
        p_container     as container_type,
        p_retailprice   as retail_price,
        p_comment       as comment
    from source
)

select * from renamed
