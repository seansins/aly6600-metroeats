-- Grain: one row per order (2,600 rows).
-- Every column here depends on order_id only (Milestone 1, FD 1), so MAX
-- just picks the single value that is repeated on every line of the order.
-- tip lives here, once per order, so it is never summed line by line
-- (the 11,233 vs 5,831.50 problem from Observation 2).

with orders as (
    select
        order_id,
        max(order_datetime)    as order_datetime,
        max(order_date)        as order_date,
        max(customer_id)       as customer_id,
        max(restaurant_id)     as restaurant_id,
        max(driver_id)         as driver_id,
        max(tip)               as tip,
        max(payment_method)    as payment_method,
        max(order_status)      as order_status
    from {{ ref('stg_orders') }}
    group by order_id
),

line_totals as (
    select
        order_id,
        count(*)                                                   as item_lines,
        sum(quantity * unit_price)                                 as gross_amount,
        sum(quantity * unit_price - coalesce(discount, 0))         as net_amount,
        countif(quantity_suspect) > 0                              as has_suspect_line
    from {{ ref('int_order_lines') }}
    group by order_id
)

select
    o.order_id,
    o.order_datetime,
    o.order_date,
    o.customer_id,
    o.restaurant_id,
    o.driver_id,
    o.tip,
    o.payment_method,
    o.order_status,
    lt.item_lines,
    lt.gross_amount,
    lt.net_amount,
    lt.has_suspect_line
from orders as o
inner join line_totals as lt
    on o.order_id = lt.order_id
