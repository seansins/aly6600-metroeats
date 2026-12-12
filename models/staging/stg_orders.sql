-- One row per line in the raw export (5,011 rows).
-- Only order-level and line-level columns are kept. The customer, restaurant
-- and item details copied onto every line are dropped here, because the
-- clean versions come from their own source tables.
-- Duplicate lines are NOT removed here; that happens in int_order_lines.

with source as (
    select * from {{ source('final_project', 'fp_orders') }}
),

renamed as (
    select
        order_id,
        item_id,
        order_datetime,
        date(order_datetime)              as order_date,
        customer_id,
        restaurant_id,
        driver_id,
        unit_price,
        quantity,
        discount,
        tip,
        lower(trim(payment_method))       as payment_method,
        lower(trim(order_status))         as order_status
    from source
)

select * from renamed
