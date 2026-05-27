{% docs olist_customers %}

## Customers Dataset

This dataset contains information about customers and their locations.

It is used to:
- Identify unique customers in the order dataset
- Determine order delivery locations

In this system, each order is assigned a unique `customer_id`.  
This means the same real-world customer may receive different IDs across different orders.

To solve this, we use `customer_unique_id`, which allows us to identify customers who made repeat purchases.

Without it, each order would appear to belong to a different customer.

{% enddocs %}

{% docs olist_geolocation %}

## Geolocation Dataset

This dataset has information about Brazilian zip codes and its lat/lng coordinates. 

It is used to:
- Plot maps
- Find distances between sellers and customers

{% enddocs %}

{% docs olist_order_items %}

## Order Items Dataset

This dataset comes from the Olist order management system and contains item-level records for each order.

Each row represents a single product item within an order.  
An order may contain multiple items, including multiple quantities of the same product.

---

## How the source system works

- Orders are split into individual item records in the source system
- Each item stores its own product price and freight value
- If a customer buys multiple units of the same product, each unit is stored as a separate item row

---

## Example behavior

For order `00143d0f86d6fbd9f9b38ab440ac16f5`:
- The order contains 3 identical item records
- Each item has:
  - product value = 21.33
  - freight value = 15.10

The source system stores values at item level; any order-level totals must be derived by aggregating these records in downstream models.

---

## Important notes

- This is a transactional (item-level) source table
- No order-level aggregation exists in the source system
- Freight is calculated per item record

{% enddocs %}


{% docs olist_order_reviews %}
## Order Reviews
This dataset includes data about the reviews made by the customers.

After a customer purchases the product from Olist Store a seller gets notified to fulfill that order. 
Once the customer receives the product, or the estimated delivery date is due, 
the customer gets a satisfaction survey by email where he can give a note for the purchase experience and write down some comments.

{% enddocs %}