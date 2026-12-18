/*
==============================================================================
 Data Profiling_Bronze Layer
==============================================================================
*/

USE OlistDB;
GO


EXEC bronze.load_bronze;
GO


/*-------------------------bronze.order_items table-------------------------*/
SELECT * FROM bronze.order_items; 

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.order_items;

--Checking for NULL values
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS order_id_Nulls,
    SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END) AS order_item_id_Nulls,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS product_id_Nulls,
    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS seller_id_Nulls,
    SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END) AS shipping_limit_date_Nulls,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS price_Nulls,
    SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS freight_value_Nulls
FROM bronze.order_items; 

--Checking for duplicate values
SELECT order_id,
       order_item_id,
       COUNT(*) AS duplicates
FROM bronze.order_items
GROUP BY order_id,order_item_id
HAVING COUNT(*) >1;

--Referential integrity Check for order_id
SELECT oi.order_id
FROM bronze.order_items oi
LEFT JOIN bronze.orders o
ON oi.order_id = o.order_id
WHERE oi.order_id IS NOT NULL
AND o.order_id IS NULL;

--Referential integrity Check for seller_id
SELECT oi.seller_id
FROM bronze.order_items oi
LEFT JOIN bronze.sellers s
ON oi.seller_id = s.seller_id
WHERE oi.seller_id  IS NOT NULL
AND s.seller_id IS NULL;

--Referential integrity Check for product_id
SELECT oi.product_id
FROM bronze.order_items oi
LEFT JOIN bronze.products p
ON oi.product_id = p.product_id
WHERE oi.product_id IS NOT NULL
AND p.product_id IS NULL;


--Checking for invalid entries
SELECT MIN(shipping_limit_date) AS min_year, MAX(shipping_limit_date) AS max_year,
       MIN(price) AS min_price, MAX(price) AS max_price,
       MIN(freight_value) AS min_freight_value, MAX(freight_value) AS max_freight_value
FROM bronze.order_items;

SELECT shipping_limit_date 
FROM bronze.order_items
WHERE YEAR(shipping_limit_date) IN (2019,2020); 


/*-------------------------bronze.orders table-------------------------*/
SELECT * FROM bronze.orders;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.orders;

--Checking for NULL values
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS order_id_Nulls,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS customer_id_Nulls,
    SUM(CASE WHEN order_status IS NULL THEN 1 ELSE 0 END) AS order_status_Nulls,
    SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END) AS order_purchase_timestamp_Nulls,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS order_approved_at_Nulls,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS order_delivered_carrier_date_Nulls,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS order_delivered_customer_date_Nulls,
    SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END) AS order_estimated_delivery_date_Nulls
FROM bronze.orders; 

--Checking for duplicate values
SELECT order_id,
       COUNT(*) AS duplicates
FROM bronze.orders
GROUP BY order_id
HAVING COUNT(*) >1;

--Referential integrity Check for customer_id
SELECT o.customer_id
FROM bronze.orders o
LEFT JOIN bronze.customers c
ON c.customer_id = o.customer_id
WHERE o.customer_id IS NOT NULL
AND c.customer_id IS NULL;

--Checking for invalid entries
SELECT MIN(order_purchase_timestamp) AS min_order_purchase_timestamp, MAX(order_purchase_timestamp) AS max_order_purchase_timestamp,
       MIN(order_approved_at) AS min_order_approved_at, MAX(order_approved_at) AS max_order_approved_at,
       MIN(order_delivered_carrier_date) AS min_order_delivered_carrier_date, MAX(order_delivered_carrier_date) AS max_order_delivered_carrier_date,
       MIN(order_delivered_customer_date) AS min_order_delivered_customer_date, MAX(order_delivered_customer_date) AS max_order_delivered_customer_date,
       MIN(order_estimated_delivery_date) AS min_order_estimated_delivery_date, MAX(order_estimated_delivery_date) AS max_order_estimated_delivery_date
FROM bronze.orders;


SELECT *
FROM bronze.orders
WHERE order_purchase_timestamp > order_approved_at;

SELECT *
FROM bronze.orders
WHERE order_approved_at > order_delivered_carrier_date ;

SELECT *
FROM bronze.orders
WHERE order_delivered_carrier_date > order_delivered_customer_date;


SELECT order_status,
       COUNT(*) AS cnt
FROM bronze.orders
GROUP BY order_status
ORDER BY cnt DESC;
     

/*-------------------------bronze.order_payments table-------------------------*/
SELECT * FROM bronze.order_payments ORDER BY order_id;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.order_payments;

--Checking for NULL values
SELECT
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS order_id_Nulls,
    SUM(CASE WHEN payment_sequential IS NULL THEN 1 ELSE 0 END) AS payment_sequential_Nulls,
    SUM(CASE WHEN payment_type IS NULL THEN 1 ELSE 0 END) AS payment_type_Nulls,
    SUM(CASE WHEN payment_installments IS NULL THEN 1 ELSE 0 END) AS payment_installments_Nulls,
    SUM(CASE WHEN payment_value IS NULL THEN 1 ELSE 0 END) AS payment_value_Nulls
FROM bronze.order_payments; 

--Checking for duplicate values
SELECT order_id,payment_sequential,
       COUNT(*) AS duplicates
FROM bronze.order_payments
GROUP BY order_id,payment_sequential
HAVING COUNT(*) >1;

--Referential integrity Check
SELECT p.order_id
FROM bronze.order_payments p
LEFT JOIN bronze.orders o
ON p.order_id = o.order_id
WHERE p.order_id IS NOT NULL
AND o.order_id IS NULL;

--Checking for invalid entries
SELECT MIN(payment_sequential) AS min_payment_sequential, MAX(payment_sequential) AS max_payment_sequential,
       MIN(payment_installments) AS min_payment_installments, MAX(payment_installments) AS max_payment_installments,
       MIN(payment_value) AS min_payment_value, MAX(payment_value) AS max_payment_value
FROM bronze.order_payments;

SELECT DISTINCT payment_type FROM bronze.order_payments;

--Installments range by payment type
SELECT payment_type,
       COUNT(*) AS total_payments,
       MIN(payment_installments) AS min_installment,
       MAX(payment_installments) AS max_installment
FROM bronze.order_payments
GROUP BY payment_type;

SELECT * FROM bronze.order_payments WHERE payment_installments = 0;


/*-------------------------bronze.order_reviews table-------------------------*/
SELECT * FROM bronze.order_reviews;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.order_reviews;

--Checking for NULL values
SELECT
    SUM(CASE WHEN review_id IS NULL THEN 1 ELSE 0 END) AS review_id_Nulls,
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS order_id_Nulls,
    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS review_score_Nulls,
    SUM(CASE WHEN review_creation_date IS NULL THEN 1 ELSE 0 END) AS review_creation_date_Nulls,
    SUM(CASE WHEN review_answer_timestamp IS NULL THEN 1 ELSE 0 END) AS review_answer_timestamp_Nulls
FROM bronze.order_reviews; 

--Checking for duplicate values
SELECT review_id,order_id,
       COUNT(*) AS duplicates 
FROM bronze.order_reviews
GROUP BY review_id,order_id
HAVING COUNT(*) > 1;                    

SELECT review_id,
       COUNT(*) AS duplicates 
FROM bronze.order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1;    

SELECT order_id,
       COUNT(*) AS duplicates
FROM bronze.order_reviews
GROUP BY order_id
HAVING COUNT(*) > 1;

--Referential integrity Check
SELECT r.order_id
FROM bronze.order_reviews r 
LEFT JOIN bronze.orders o
ON r.order_id = o.order_id
WHERE r.order_id IS NOT NULL
AND o.order_id IS NULL;


--Checking for invalid entries
SELECT
    MIN(review_score) AS min_review_score, MAX(review_score) AS max_review_score,
    MIN(review_creation_date) AS min_review_creation_date, MAX(review_creation_date) AS max_review_creation_date,
    MIN(review_answer_timestamp) AS min_review_answer_timestamp, MAX(review_answer_timestamp) AS max_review_answer_timestamp   
FROM bronze.order_reviews;

SELECT DISTINCT review_score FROM bronze.order_reviews;


/*-------------------------bronze.customers table-------------------------*/
SELECT * FROM bronze.customers;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.customers;

--Checking for NULL values
SELECT
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS customer_id_Nulls,
    SUM(CASE WHEN customer_unique_id IS NULL THEN 1 ELSE 0 END) AS customer_unique_id_Nulls,
    SUM(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS customer_zip_code_prefix_Nulls,
    SUM(CASE WHEN customer_city IS NULL THEN 1 ELSE 0 END) AS customer_city_Nulls,
    SUM(CASE WHEN customer_state IS NULL THEN 1 ELSE 0 END) AS customer_state_Nulls
FROM bronze.customers; 

--Checking for duplicate values
SELECT customer_id,
       COUNT(*) AS duplicates
FROM bronze.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

--Referential integrity check for customer_zip_code_prefix
SELECT DISTINCT c.customer_zip_code_prefix
FROM bronze.customers c
LEFT JOIN bronze.geolocation g
ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE c.customer_zip_code_prefix  IS NOT NULL
AND g.geolocation_zip_code_prefix IS NULL;

--Checking for invalid entries
SELECT DISTINCT customer_state
FROM bronze.customers
ORDER BY customer_state;

SELECT 
   MIN(customer_zip_code_prefix) AS min_zip_code_prefix, 
   MAX(customer_zip_code_prefix) AS max_zip_code_prefix
FROM bronze.customers;

--Checking for zip code and state inconsistencies
SELECT DISTINCT *
FROM bronze.customers c
INNER JOIN bronze.geolocation g
  ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE c.customer_state <> g.geolocation_state;


/*-------------------------bronze.products table-------------------------*/
SELECT * FROM bronze.products;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.products;

--Checking for NULL values
SELECT
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS product_id_Nulls,
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS product_category_name_Nulls,  
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS product_weight_g_Nulls,           
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS product_length_cm_Nulls,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS product_height_cm_Null,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS product_width_cm_Nulls
FROM bronze.products;

--Checking for duplicate values
SELECT product_id,
       COUNT(*) AS duplicates
FROM bronze.products
GROUP BY product_id
HAVING COUNT(*) > 1;

--Referential integrity Check
SELECT DISTINCT p.product_category_name
FROM bronze.products p
LEFT JOIN bronze.product_category_name_translation t
ON p.product_category_name =t.product_category_name
WHERE p.product_category_name IS NOT NULL
AND t.product_category_name IS NULL;

--Checking for invalid entries
SELECT
   MIN(product_weight_g) AS min_weight_g, MAX(product_weight_g) AS max_product_weight_g,
   MIN(product_length_cm) AS min_product_length_cm, MAX(product_length_cm) AS max_product_length_cm,
   MIN(product_height_cm) AS min_product_height_cm, MAX(product_height_cm) AS max_product_height_cm,
   MIN(product_width_cm) AS min_product_width_cm, MAX(product_width_cm) AS max_product_width_cm
FROM bronze.products;

SELECT p.product_category_name, t.product_category_name_english,
       p.product_weight_g, p.product_length_cm, p.product_height_cm, p.product_width_cm
FROM bronze.products p
LEFT JOIN bronze.product_category_name_translation t
       ON p.product_category_name = t.product_category_name
WHERE product_weight_g = 0 or product_weight_g =40425;


SELECT DISTINCT product_category_name FROM bronze.products;

/*-------------------------bronze.product_category_name_translation table-------------------------*/
SELECT * FROM bronze.product_category_name_translation;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.product_category_name_translation;


--Checking for NULL values
SELECT
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS product_category_name_Nulls,
    SUM(CASE WHEN product_category_name_english IS NULL THEN 1 ELSE 0 END) AS product_category_name_english
FROM bronze.product_category_name_translation; 

--Checking for duplicate values
SELECT product_category_name,            
       COUNT(*) AS duplicates
FROM bronze.product_category_name_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;

--Checking for invalid entries
SELECT DISTINCT product_category_name FROM bronze.product_category_name_translation;



/*-------------------------bronze.sellers table-------------------------*/
SELECT * FROM bronze.sellers;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.sellers;

--Checking for NULL values
SELECT
    SUM(CASE WHEN seller_id IS NULL THEN 1 ELSE 0 END) AS seller_id_Nulls,
    SUM(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS seller_zip_code_prefix_Nulls,
    SUM(CASE WHEN seller_city IS NULL THEN 1 ELSE 0 END) AS seller_city_Nulls,
    SUM(CASE WHEN seller_state IS NULL THEN 1 ELSE 0 END) AS seller_state_Nulls
FROM bronze.sellers; 

--Checking for duplicate values
SELECT seller_id,
       COUNT(*) AS duplicates
FROM bronze.sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;


--Referential integrity Check
SELECT DISTINCT s.seller_zip_code_prefix
FROM bronze.sellers s
LEFT JOIN bronze.geolocation g
ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE s.seller_zip_code_prefix  IS NOT NULL
AND g.geolocation_zip_code_prefix IS NULL;


--Checking for invalid entries
SELECT DISTINCT seller_state
FROM bronze.sellers
ORDER BY seller_state;

SELECT 
   MIN(seller_zip_code_prefix) AS min_zip_code_prefix, 
   MAX(seller_zip_code_prefix) AS max_zip_code_prefix
FROM bronze.sellers;

--Checking for zip code and state inconsistencies
SELECT DISTINCT *
FROM bronze.sellers s
INNER JOIN bronze.geolocation g
  ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE s.seller_state <> g.geolocation_state;



/*-------------------------bronze.geolocation table-------------------------*/
SELECT * FROM bronze.geolocation;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM bronze.geolocation;

--Checking for NULL values
SELECT
    SUM(CASE WHEN geolocation_zip_code_prefix IS NULL THEN 1 ELSE 0 END) AS geolocation_zip_code_prefix_Nulls,
    SUM(CASE WHEN geolocation_lat IS NULL THEN 1 ELSE 0 END) AS geolocation_lat_Nulls,
    SUM(CASE WHEN geolocation_lng IS NULL THEN 1 ELSE 0 END) AS geolocation_lng_Nulls,
    SUM(CASE WHEN geolocation_city IS NULL THEN 1 ELSE 0 END) AS geolocation_city_Nulls,
    SUM(CASE WHEN geolocation_state IS NULL THEN 1 ELSE 0 END) AS geolocation_state_Nulls
FROM bronze.geolocation; 

--Checking for duplicates
SELECT  *,
        COUNT(*) AS duplicates
FROM bronze.geolocation
GROUP BY geolocation_zip_code_prefix,
         geolocation_lat,                
         geolocation_lng,                 
         geolocation_city,                
         geolocation_state
HAVING COUNT(*) > 1
ORDER BY duplicates DESC;

--Checking for invalid entries
SELECT 
   MIN(geolocation_zip_code_prefix) AS min_zip_code_prefix, 
   MAX(geolocation_zip_code_prefix) AS max_zip_code_prefix
FROM bronze.geolocation;

SELECT DISTINCT geolocation_city FROM bronze.geolocation;

SELECT DISTINCT geolocation_state FROM bronze.geolocation;

--Checking for conflicting state and city values
SELECT *,
       COUNT(*) AS conflicts               
FROM bronze.geolocation
WHERE geolocation_zip_code_prefix IN (
         SELECT geolocation_zip_code_prefix 
         FROM bronze.geolocation 
         GROUP BY geolocation_zip_code_prefix
         HAVING COUNT(DISTINCT geolocation_city) > 1 OR COUNT(DISTINCT geolocation_state) > 1)
GROUP BY geolocation_zip_code_prefix,
         geolocation_state,
         geolocation_city,
         geolocation_lat,                
         geolocation_lng                
ORDER BY geolocation_zip_code_prefix ASC, conflicts DESC;


/*--------------------------Data Profiling Findings---------------------------*/
--1)bronze.order_items table
--Total records : 112650
--No null values or duplicates found
--No orphan records found in order_id, seller_id, product_id columns 
--4 records have shipping_limit_date in 2020 (outside the dataset's 2016-2018 date range)

--2)bronze.orders table
--Total records : 99441
--Null values found in order_approved_at, order_delivered_carrier_date, order_delivered_customer_date; these may represent incomplete or unfulfilled order stages
--No duplicates found
--No orphan records found in customer_id column
--Data sequence inconsistencies identified : order_delivered_carrier_date precedes order_approved_at in some records and exceeds order_delivered_customer_date in others.

--3)bronze.order_payments
--Total records : 103886
--No null values or duplicates found
--No orphan records found in order_id column
--payment_installments contains 0 in 2 records

--4)bronze.order_reviews table
--Total records : 99224
--No null values found
--duplicate values found combination of review_id and order_id, while duplicate review_id and order_id values exist individually
--No orphan records found
--No invalid entries found

--5)bronze.customers table
--Total records : 99441
--No null values or duplicates found
--orphan records found in customer_zip_code_prefix
--No invalid entries found
--Identified customer_zip_code_prefix with state inconsistencies compared with geolocation data

--6)bronze.products table
--Total records : 32951
--610 null values found in product_category_name column, 2 in each product_length_cm, product_width_cm, product_height_cm and product_weight_g columns
--No duplicates found
--2 unmapped product categories identified : pc_gamer and portateis_cozinha_e_preparadores_de_alimentos
--product_weight_g contains 0 in 4 records and 40425 gm in 1 record

--7)bronze.product_category_name_translation table
--Total records : 71
--No null values, duplicates or invalid entries found

--8)bronze.sellers table
--Total records : 3095
--No null values or duplicates found
--7 orphan records found in seller_zip_code_prefix column
--No invalid entries found
--Identified seller_zip_code_prefix with state inconsistencies compared with geolocation data

--9)bronze.geolocation table
--Total records : 1000163
--No null values found
--Duplicate records identified
--Identified zip prefixes associated with multiple city-state combinations