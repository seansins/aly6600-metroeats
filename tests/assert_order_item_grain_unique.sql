-- Business rule: fct_order_items has one row per (order_id, item_id).
-- The raw export had 23 repeated pairs. If the merge in int_order_lines broke,
-- those items would be counted twice and units sold and revenue would be
-- overstated for the affected restaurants.
-- The test fails if this query returns any rows.

select
    order_id,
    item_id,
    count(*) as line_count
from {{ ref('fct_order_items') }}
group by order_id, item_id
having count(*) > 1
