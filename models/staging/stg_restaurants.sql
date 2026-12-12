-- One row per real restaurant (40 rows).
-- Restaurants 41 and 42 are duplicate entries of 1 and 2 with no orders
-- and no menu items (Milestone 1, rest_04), so they are left out.
-- is_active comes in as 0/1 and is cast to BOOL.

with source as (
    select * from {{ source('final_project', 'fp_restaurants') }}
),

renamed as (
    select
        restaurant_id,
        trim(restaurant_name)     as restaurant_name,
        lower(trim(cuisine))      as cuisine,
        zip,
        city,
        state,
        commission_rate,
        is_active = 1             as is_active
    from source
    where restaurant_id not in (41, 42)
)

select * from renamed
