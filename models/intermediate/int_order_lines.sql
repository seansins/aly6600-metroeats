-- Grain: one row per item per order (4,988 rows).
-- Same cleaning as Milestone 1 (nf_02) and Milestone 2 (CTAS 6):
--   1. SELECT DISTINCT drops the exact duplicate lines (orders 101459, 102579).
--   2. The remaining repeated (order_id, item_id) pairs are merged by adding
--      quantity and discount.
-- quantity = 99 is kept but flagged, so revenue queries can leave it out.

with lines as (
    select distinct
        order_id,
        item_id,
        unit_price,
        quantity,
        discount
    from {{ ref('stg_orders') }}
),

merged as (
    select
        order_id,
        item_id,
        max(unit_price)       as unit_price,
        sum(quantity)         as quantity,
        sum(discount)         as discount,
        count(*) > 1          as was_merged,
        max(quantity) = 99    as quantity_suspect
    from lines
    group by order_id, item_id
)

select * from merged
