-- Grain: one row per restaurant (40 rows).

select
    row_number() over (order by restaurant_id)  as restaurant_key,
    restaurant_id,
    restaurant_name,
    cuisine,
    city,
    state,
    zip,
    commission_rate,
    is_active
from {{ ref('stg_restaurants') }}
