-- One row per customer (200 rows).
-- email and phone stay NULL when missing: 20 customers have no email
-- and 41 have no phone (Milestone 1, customers_02).

with source as (
    select * from {{ source('final_project', 'fp_customers') }}
),

renamed as (
    select
        customer_id,
        trim(first_name)                              as first_name,
        trim(last_name)                               as last_name,
        concat(trim(first_name), ' ', trim(last_name)) as customer_name,
        email,
        phone,
        zip,
        trim(city)                                    as city,
        trim(state)                                   as state,
        trim(loyalty_tier)                            as loyalty_tier,
        signup_date
    from source
)

select * from renamed
