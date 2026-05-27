with reviews as (
select 
	review_id,
	order_id,
	review_score,
	review_comment_title,
	review_creation_date,
	review_answer_timestamp,
	review_comment_message
from {{ ref('stg_olist__order_reviews') }}
),

orders as (
select 
	order_id,
	order_status,
	order_purchase_timestamp,
	order_delivered_customer_date
from {{ ref('stg_olist__orders') }} 	
),

order_sellers as (
    select
        oi.order_id,
        string_agg(distinct oi.seller_id, ',') as seller_id,
        string_agg(distinct s.seller_city, ',') as seller_city,
        string_agg(distinct s.seller_state, ',') as seller_state
    from {{ ref('stg_olist__order_items') }} oi
    left join {{ ref('stg_olist__sellers') }} s
        on oi.seller_id = s.seller_id
    group by oi.order_id
)

select 
reviews.review_id,
reviews.order_id,
reviews.review_score, 
reviews.review_comment_title,
reviews.review_comment_message,
reviews.review_creation_date,
reviews.review_answer_timestamp,
orders.order_status, 
orders.order_purchase_timestamp,
orders.order_delivered_customer_date,
order_sellers.seller_id,
order_sellers.seller_city,
order_sellers.seller_state,
extract(epoch from (reviews.review_creation_date - orders.order_delivered_customer_date)) / 86400 as days_to_review,
case when review_score >= 4 then true else false end as is_positive_review, 
case when review_score <= 2 then true else false end as is_negative_review,
case when review_comment_message is not null then true else false end as has_comment, 
extract(epoch from (reviews.review_answer_timestamp - reviews.review_creation_date)) / 3600 as review_response_time_hours
from reviews
left join orders 
on reviews.order_id = orders.order_id 
left join order_sellers 
on reviews.order_id = order_sellers.order_id
