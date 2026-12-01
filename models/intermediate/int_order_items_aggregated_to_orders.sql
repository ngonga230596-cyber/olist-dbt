with order_items as (
    select *
    from {{ ref('stg_olist__order_items') }}
),
aggregated as (
    select 
        order_id,
        count(*) as item_count,
        count(distinct seller_id) as seller_count,
        case when count(distinct seller_id) > 1 then true else false end as is_multi_seller,
        sum(price) as items_amount,
        sum(shipping_fee) as shipping_fee_amount,
        min(shipping_limit_at) as earliest_shipping_limit_at
    from order_items
    group by order_id
)
select *
from aggregated
