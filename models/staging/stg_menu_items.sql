-- One row per menu item (214 rows).
-- item_category here is the clean source; the copy in fp_orders has
-- 998 casing mismatches (Milestone 1, menu_05).

with source as (
    select * from {{ source('final_project', 'fp_menu_items') }}
),

renamed as (
    select
        item_id,
        restaurant_id,
        item_name,
        lower(trim(item_category))  as item_category,
        base_price
    from source
)

select * from renamed
