{% snapshot snap_customers %}

-- SCD Type 2 snapshot of customers.
-- check strategy: fp_customers has no updated_at column, so dbt compares
-- the watched columns on every run and opens a new version when one changes.
-- Only the Type 2 attributes are watched. Name, email and phone are Type 1
-- and are read from stg_customers in dim_customer instead.

{{
    config(
        target_schema=target.schema,
        unique_key='customer_id',
        strategy='check',
        check_cols=['city', 'state', 'zip', 'loyalty_tier']
    )
}}

select
    customer_id,
    city,
    state,
    zip,
    loyalty_tier
from {{ ref('stg_customers') }}

{% endsnapshot %}
