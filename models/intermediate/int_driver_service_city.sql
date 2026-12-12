-- Grain: one row per driver who has orders.
-- The region on fp_drivers does not match where drivers actually work
-- (Milestone 1, drv_05; Milestone 2, A4). Here the real service city is
-- taken from the customers each driver delivered to.

with driver_cities as (
    select
        o.driver_id,
        c.city,
        count(*) as orders
    from {{ ref('int_orders') }} as o
    inner join {{ ref('stg_customers') }} as c
        on o.customer_id = c.customer_id
    group by o.driver_id, c.city
),

ranked as (
    select
        driver_id,
        city,
        orders,
        row_number() over (partition by driver_id order by orders desc, city) as city_rank
    from driver_cities
)

select
    driver_id,
    city as service_city
from ranked
where city_rank = 1
