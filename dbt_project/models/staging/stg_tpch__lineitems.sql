with source as (
    select * from {{ ref('tpch_lineitem') }}
),

renamed as (
    select
        l_orderkey                                      as order_key,
        l_partkey                                       as part_key,
        l_suppkey                                       as supplier_key,
        l_linenumber                                    as line_number,
        l_quantity                                      as quantity,
        l_extendedprice                                 as extended_price,
        l_discount                                      as discount_rate,
        l_tax                                           as tax_rate,
        l_extendedprice * (1 - l_discount)             as net_price,
        l_extendedprice * (1 - l_discount) * (1 + l_tax) as gross_price,
        l_returnflag                                    as return_flag,
        l_linestatus                                    as line_status,
        l_shipdate                                      as ship_date,
        l_commitdate                                    as commit_date,
        l_receiptdate                                   as receipt_date,
        l_shipinstruct                                  as ship_instructions,
        l_shipmode                                      as ship_mode,
        l_comment                                       as comment
    from source
)

select * from renamed
