with order_items as (
select 
	order_id,
	order_item_id,
	product_id,
	seller_id,
	price,
	freight_value
from {{ ref ('stg_olist__order_items') }}
),

orders as (
select
	order_id,
	order_status,
	order_purchase_timestamp 
from {{ ref('stg_olist__orders') }}
),

products as (
select 
	product_id, 
	product_category_name
from {{ ref('stg_olist__products') }}
),

translation as (
select
	category_name,
	category_english_name
from {{ ref('stg_olist__product_category_translation') }}
),

sellers as (
select 
	seller_id,
	seller_city,
	seller_state
from {{ ref('stg_olist__sellers') }}
)

select order_items.order_id,
order_items.order_item_id,
orders.order_status,
orders.order_purchase_timestamp,
order_items.product_id,
coalesce(translation.category_english_name,'not categorised') as product_category_name_english,
order_items.seller_id,
sellers.seller_city, 
sellers.seller_state,
order_items.freight_value,
order_items.price,
order_items.freight_value + order_items.price as total_item_value,
count(order_items.order_id) over (partition by order_items.order_id) as order_item_count,
case when count(order_items.order_id) over (partition by order_items.order_id) > 1 then true else false end as is_multiitem_order,
sum(order_items.price + order_items.freight_value) over (partition by order_items.order_id) as revenue_per_order,
avg(price) over (partition by order_items.order_id) as avg_item_price
from order_items 
left join orders 
on order_items.order_id = orders.order_id 
left join products 
on order_items.product_id = products.product_id 
left join translation 
on products.product_category_name = translation.category_name
left join sellers on order_items.seller_id = sellers.seller_id