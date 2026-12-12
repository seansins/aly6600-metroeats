-- Grain: one row per order (2,600 rows).
-- This second fact table exists because tip belongs to the order, not the
-- item. Putting it on fct_order_items would repeat it on every line.
-- tip stays NULL when it was not recorded: 785 orders have a real tip of 0,
-- so NULL is treated as unknown, not as zero (Milestone 2 feedback on A3).

with orders as (
    select * from {{ ref('int_orders') }}
)

select
    o.order_id,
    dc.customer_key,
    dr.restaurant_key,
    dd.driver_key,
    cast(format_date('%Y%m%d', o.order_date) as int64)   as date_key,
    extract(hour from o.order_datetime)                  as order_hour,
    o.payment_method,
    o.order_status,
    o.item_lines,
    o.gross_amount,
    o.net_amount,
    o.tip                                                as tip_amount,
    o.has_suspect_line
from orders as o
left join {{ ref('dim_customer') }} as dc
    on o.customer_id = dc.customer_id
    and o.order_date >= dc.effective_date
    and o.order_date < dc.expiration_date
left join {{ ref('dim_restaurant') }} as dr
    on o.restaurant_id = dr.restaurant_id
left join {{ ref('dim_driver') }} as dd
    on o.driver_id = dd.driver_id
