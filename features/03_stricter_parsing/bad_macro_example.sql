-- This model intentionally references a macro that does not exist.
-- It is used to demonstrate the difference in parse-time error detection
-- between dbt v1 and dbt v2.
--
-- v1: dbt parse succeeds, dbt compile fails
-- v2: dbt parse fails immediately

with base as (
    select * from {{ ref('stg_tpch__customers') }}
)

select
    customer_key,
    {{ nonexistent_macro('customer_name') }} as transformed_name
from base
