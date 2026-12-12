-- Business rule: the two fact tables must agree on revenue.
-- fct_orders.net_amount is rolled up from the same lines as fct_order_items.
-- If the totals differ, an order-level report and a line-level report would
-- show different revenue for the same orders.
-- The test fails if this query returns any rows.

with order_level as (
    select round(sum(net_amount), 2) as total_net
    from {{ ref('fct_orders') }}
),

line_level as (
    select round(sum(net_amount), 2) as total_net
    from {{ ref('fct_order_items') }}
)

select
    o.total_net as order_level_total,
    l.total_net as line_level_total
from order_level as o
cross join line_level as l
where o.total_net != l.total_net
