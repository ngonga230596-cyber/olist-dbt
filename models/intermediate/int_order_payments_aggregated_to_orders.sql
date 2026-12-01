with order_payments as (
    select *
    from {{ ref('stg_olist__order_payments') }}
),
ranked as (
    -- one row per payment (no grouping); rank payments within each order by amount
    select
        order_id,
        payment_type,
        payment_amount,
        row_number() over (
            partition by order_id
            order by payment_amount desc, payment_number asc   -- tie-breaker keeps the result deterministic
        ) as amount_rank
    from order_payments
),
main_type as (
    -- the payment type that covered the largest amount of each order (1 row per order)
    select
        order_id,
        payment_type as main_payment_type
    from ranked
    where amount_rank = 1
),
aggregated as (
    -- aggregate first, join later: 1 row per order
    select
        order_id,
        sum(payment_amount)     as paid_amount,
        count(*)                as payment_count,
        max(installment_count)  as max_installment_count
    from order_payments
    group by order_id
)
select
    aggregated.order_id,
    aggregated.paid_amount,
    aggregated.payment_count,
    aggregated.max_installment_count,
    main_type.main_payment_type
from aggregated
left join main_type
    on aggregated.order_id = main_type.order_id

