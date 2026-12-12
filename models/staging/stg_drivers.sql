-- One row per driver (30 rows).

with source as (
    select * from {{ source('final_project', 'fp_drivers') }}
),

renamed as (
    select
        driver_id,
        trim(driver_name)          as driver_name,
        lower(trim(vehicle_type))  as vehicle_type,
        trim(region)               as region,
        hire_date,
        lower(trim(status))        as driver_status
    from source
)

select * from renamed
