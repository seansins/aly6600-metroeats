-- Grain: one row per customer version.
-- Type 2 attributes (city, state, zip, loyalty_tier) come from the snapshot,
-- so a customer who moves gets a new row and old orders keep the old city.
-- Type 1 attributes (name, email, phone) come from stg_customers, so a
-- correction overwrites the value on every version.
-- Type 0: signup_date never changes.
-- The first version starts at 1900-01-01, because the snapshot only began
-- recording in 2026 while orders go back to 2024.

with versions as (
    select
        customer_id,
        city,
        state,
        zip,
        loyalty_tier,
        dbt_valid_from,
        dbt_valid_to,
        row_number() over (partition by customer_id order by dbt_valid_from) as version_number
    from {{ ref('snap_customers') }}
)

select
    row_number() over (order by v.customer_id, v.dbt_valid_from)  as customer_key,
    v.customer_id,
    c.first_name,
    c.last_name,
    c.customer_name,
    c.email,
    c.phone,
    v.city,
    v.state,
    v.zip,
    v.loyalty_tier,
    c.signup_date,
    case
        when v.version_number = 1 then date '1900-01-01'
        else date(v.dbt_valid_from)
    end                                                           as effective_date,
    coalesce(date(v.dbt_valid_to), date '9999-12-31')             as expiration_date,
    case when v.dbt_valid_to is null then 'Y' else 'N' end        as is_current
from versions as v
inner join {{ ref('stg_customers') }} as c
    on v.customer_id = c.customer_id
