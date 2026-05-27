with orders as (
select 
	order_id,
	customer_id,
	order_status,
	order_purchase_timestamp,
	order_approved_at,
	order_delivered_customer_date,
	order_estimated_delivery_date
from {{ ref('stg_olist__orders') }}
),
customers as (
select 
	customer_id,
	customer_unique_id,
	customer_city,
	customer_state
from {{ ref('stg_olist__customers')}}
),
payments as (
select 
	order_id,
	string_agg(distinct payment_type, ',') as payment_types,
	sum(payment_value) as payment_value
from {{ ref('stg_olist__order_payments')}}
group by order_id
)
select 
orders.order_id,
customers.customer_id,
customers.customer_unique_id,
customers.customer_city,
customers.customer_state,
orders.order_status,
orders.order_purchase_timestamp,
orders.order_approved_at,
orders.order_delivered_customer_date,
orders.order_estimated_delivery_date,
payments.payment_types,
payments.payment_value as total_payment_value,
extract(epoch from (orders.order_approved_at - orders.order_purchase_timestamp)) / 86400 as days_to_approval,
extract(epoch from (orders.order_delivered_customer_date - orders.order_purchase_timestamp)) / 86400 as days_to_delivery,
case when order_delivered_customer_date::date <= order_estimated_delivery_date::date then 0 
else extract(epoch from (orders.order_delivered_customer_date - order_estimated_delivery_date)) / 86400 end as delivery_delay_days,
case when order_delivered_customer_date is not null and order_delivered_customer_date::date > order_estimated_delivery_date::date then True 
when order_delivered_customer_date is null and current_date > order_estimated_delivery_date::date then True else False end as is_late_delivery
from orders
left join customers
on orders.customer_id = customers.customer_id 
left join payments
on orders.order_id = payments.order_id 