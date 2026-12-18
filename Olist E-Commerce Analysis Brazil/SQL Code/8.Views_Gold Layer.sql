/*
========================================================================
  Views_Gold Layer
========================================================================
*/

USE OlistDB;
GO
--------------------------gold.dim_customers----------------------------

IF OBJECT_ID('gold.dim_customers','V') IS NOT NULL
   DROP VIEW gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS
WITH geo AS(
  SELECT geolocation_zip_code_prefix,
       AVG(geolocation_lat) AS lat,
       AVG(geolocation_lng) AS lng
  FROM silver.geolocation 
  GROUP BY geolocation_zip_code_prefix
  )

SELECT
   ROW_NUMBER() OVER (ORDER BY c.customer_id) AS customer_key, --Surrogate Key
   c.customer_id,               
   c.customer_unique_id,        
   c.customer_zip_code_prefix,  
   c.customer_city,             
   c.customer_state,
   g.lat AS customer_lat,
   g.lng AS customer_lng
FROM silver.customers c
LEFT JOIN geo g
ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix;
GO


SELECT * FROM gold.dim_customers;


--------------------------gold.dim_products----------------------------

IF OBJECT_ID('gold.dim_products','V') IS NOT NULL
   DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT
   ROW_NUMBER() OVER (ORDER BY p.product_id) AS product_key, --Surrogate Key
   p.product_id,               
   p.product_category_name,    
   t.product_category_name_english,
   p.product_weight_g ,  
   p.product_length_cm,             
   p.product_height_cm,
   p.product_width_cm  
FROM silver.products p
LEFT JOIN silver.product_category_name_translation t
ON p.product_category_name = t.product_category_name;
GO

SELECT * FROM gold.dim_products;

--------------------------gold.dim_sellers----------------------------

IF OBJECT_ID('gold.dim_sellers','V') IS NOT NULL
   DROP VIEW gold.dim_sellers;
GO
CREATE VIEW gold.dim_sellers AS 
WITH geo AS(
  SELECT geolocation_zip_code_prefix,
       AVG(geolocation_lat) AS lat,
       AVG(geolocation_lng) AS lng
  FROM silver.geolocation 
  GROUP BY geolocation_zip_code_prefix
  )

SELECT 
   ROW_NUMBER() OVER (ORDER BY s.seller_id) AS seller_key, --Surrogate Key
   s.seller_id,
   s.seller_zip_code_prefix,
   s.seller_city,
   s.seller_state,
   g.lat AS seller_lat,
   g.lng AS seller_lng
FROM silver.sellers s
LEFT JOIN geo g
ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix;
GO
  

SELECT * FROM gold.dim_sellers;


--------------------------gold.fact_sales----------------------------
IF OBJECT_ID('gold.fact_sales','V') IS NOT NULL
   DROP VIEW gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS
SELECT
   ROW_NUMBER() OVER (ORDER BY o.order_id,oi.order_item_id) AS sales_key,  --Surrogate Key
   c.customer_key,
   s.seller_key,
   p.product_key,
   o.order_id,
   oi.order_item_id,
   oi.shipping_limit_date,
   oi.flag_invalid_shipping_date,
   oi.price,
   oi.freight_value,
   o.order_status,
   o.order_purchase_timestamp,
   o.order_approved_at,
   o.order_delivered_carrier_date,
   o.order_delivered_customer_date,
   o.order_estimated_delivery_date,
   o.flag_invalid_date,
   r.review_score,
   r.review_creation_date
FROM silver.orders o
LEFT JOIN silver.order_items oi
   ON o.order_id = oi.order_id
LEFT JOIN silver.order_reviews r
   ON o.order_id = r.order_id
LEFT JOIN gold.dim_customers c
   ON o.customer_id = c.customer_id
LEFT JOIN gold.dim_sellers s
   ON oi.seller_id = s.seller_id
LEFT JOIN gold.dim_products p
   ON oi.product_id = p.product_id;
GO


SELECT * FROM gold.fact_sales;


--------------------------gold.fact_payments----------------------------
IF OBJECT_ID('gold.fact_payments','V') IS NOT NULL
   DROP VIEW gold.fact_payments;
GO

CREATE VIEW gold.fact_payments AS 
SELECT 
   ROW_NUMBER() OVER (ORDER BY p.order_id, p.payment_sequential) AS payment_key,
   c.customer_key,
   p.order_id,
   p.payment_sequential,
   p.payment_type,
   p.payment_installments,
   p.payment_value,
   o.order_purchase_timestamp,
   o.order_status
FROM silver.order_payments p
LEFT JOIN silver.orders o
   ON p.order_id = o.order_id
LEFT JOIN gold.dim_customers c
   ON o.customer_id = c.customer_id;
GO



SELECT * FROM gold.fact_payments;

