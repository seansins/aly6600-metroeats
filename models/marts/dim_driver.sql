-- Grain: one row per driver (30 rows).
-- service_city is the city the driver actually works in. region is kept
-- because it is on the source, but it should not be used for location
-- analysis (Milestone 1, drv_05).

select
    row_number() over (order by d.driver_id)  as driver_key,
    d.driver_id,
    d.driver_name,
    d.vehicle_type,
    d.region,
    sc.service_city,
    d.hire_date,
    d.driver_status
from {{ ref('stg_drivers') }} as d
left join {{ ref('int_driver_service_city') }} as sc
    on d.driver_id = sc.driver_id
