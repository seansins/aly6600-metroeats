-- Business rule: every customer has exactly one current version in dim_customer.
-- If a customer had two rows with is_current = 'Y', a report on "where do our
-- customers live today" would count that person in two cities.
-- The test fails if this query returns any rows.

select
    customer_id,
    countif(is_current = 'Y') as current_versions
from {{ ref('dim_customer') }}
group by customer_id
having countif(is_current = 'Y') != 1
