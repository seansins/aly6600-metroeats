-- Grain: one row per menu item per order (4,988 rows).
-- order_id, payment_method and order_status are degenerate dimensions.
-- The customer is matched to the version that was valid on the order date,
-- so an order keeps the city the customer lived in when it was placed.

with lines as (
    select * from {{ ref('int_order_lines') }}
),

orders as (
    select * from {{ ref('int_orders') }}
)

select
    l.order_id,
    l.item_id,
    mi.item_key,
    dc.customer_key,
    dr.restaurant_key,
    dd.driver_key,
    cast(format_date('%Y%m%d', o.order_date) as int64)       as date_key,
    o.payment_method,
    o.order_status,
    l.quantity,
    l.unit_price,
    l.quantity * l.unit_price                                as gross_amount,
    coalesce(l.discount, 0)                                  as discount_amount,
    l.quantity * l.unit_price - coalesce(l.discount, 0)      as net_amount,
    l.was_merged,
    l.quantity_suspect
from lines as l
inner join orders as o
    on l.order_id = o.order_id
left join {{ ref('dim_menu_item') }} as mi
    on l.item_id = mi.item_id
left join {{ ref('dim_customer') }} as dc
    on o.customer_id = dc.customer_id
    and o.order_date >= dc.effective_date
    and o.order_date < dc.expiration_date
left join {{ ref('dim_restaurant') }} as dr
    on o.restaurant_id = dr.restaurant_id
left join {{ ref('dim_driver') }} as dd
    on o.driver_id = dd.driver_id
