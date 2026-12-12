-- Grain: one row per calendar date that has at least one order.
-- Replaces the EXTRACT and CASE that Milestone 2 (A5) needed for day names.

with dates as (
    select distinct order_date as full_date
    from {{ ref('int_orders') }}
)

select
    cast(format_date('%Y%m%d', full_date) as int64)        as date_key,
    full_date,
    extract(year from full_date)                           as year,
    extract(quarter from full_date)                        as quarter,
    extract(month from full_date)                          as month_number,
    format_date('%B', full_date)                           as month_name,
    format_date('%Y-%m', full_date)                        as year_month,
    extract(dayofweek from full_date)                      as day_of_week_number,
    format_date('%A', full_date)                           as day_name,
    extract(dayofweek from full_date) in (1, 7)            as is_weekend
from dates
