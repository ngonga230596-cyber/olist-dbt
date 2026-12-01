with order_reviews as (

    select *
    from {{ ref('stg_olist__order_reviews') }}

),

ranked as (

    -- one row per (review, order); rank reviews within each order, latest answer first
    select
        order_id,
        review_score,
        row_number() over (
            partition by order_id
            order by review_answered_at desc nulls last, review_id desc   -- tie-breaker keeps the result deterministic
        ) as recency_rank
    from order_reviews

),

latest_review as (

    -- the score of the most recent review of each order (1 row per order)
    select
        order_id,
        review_score
    from ranked
    where recency_rank = 1

),

aggregated as (

    -- aggregate first, join later: 1 row per order
    select
        order_id,
        count(*) as review_count
    from order_reviews
    group by order_id

)

select
    aggregated.order_id,
    aggregated.review_count,
    latest_review.review_score
from aggregated
left join latest_review
    on aggregated.order_id = latest_review.order_id