-- Grain: one row per menu item (214 rows).
-- Restaurant name and cuisine are flattened into the item row instead of
-- linking item -> restaurant, so the star has no snowflake.

select
    row_number() over (order by m.item_id)  as item_key,
    m.item_id,
    m.item_name,
    m.item_category,
    m.base_price,
    r.restaurant_name,
    r.cuisine
from {{ ref('stg_menu_items') }} as m
left join {{ ref('stg_restaurants') }} as r
    on m.restaurant_id = r.restaurant_id
