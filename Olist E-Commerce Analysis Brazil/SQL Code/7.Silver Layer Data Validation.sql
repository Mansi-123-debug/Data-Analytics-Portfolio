/*
==============================================================================
 Data Validation_Silver Layer
==============================================================================
*/

USE OlistDB;

EXEC silver.load_silver;
GO


/*-------------------------silver.order_items table-------------------------*/
SELECT * FROM silver.order_items;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.order_items;

--Checking if invalid dates are flagged
SELECT shipping_limit_date,
       flag_invalid_shipping_date
FROM silver.order_items
WHERE YEAR(shipping_limit_date) IN (2019,2020); 


/*-------------------------silver.orders table-------------------------*/
SELECT * FROM silver.orders;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.orders;

--Checking if invalid dates are flagged
SELECT order_approved_at,
       order_delivered_carrier_date,
       flag_invalid_date
FROM silver.orders
WHERE order_approved_at > order_delivered_carrier_date ;

SELECT order_delivered_carrier_date,
       order_delivered_customer_date,
       flag_invalid_date
FROM silver.orders
WHERE order_delivered_carrier_date > order_delivered_customer_date;


/*-------------------------silver.order_payments table-------------------------*/
SELECT * FROM silver.order_payments ORDER BY order_id;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.order_payments;

--Checking for invalid entries
SELECT MIN(payment_sequential) AS min_payment_sequential, MAX(payment_sequential) AS max_payment_sequential,
       MIN(payment_installments) AS min_payment_installments, MAX(payment_installments) AS max_payment_installments,
       MIN(payment_value) AS min_payment_value, MAX(payment_value) AS max_payment_value
FROM silver.order_payments;

SELECT * FROM silver.order_payments WHERE payment_installments = 0;

/*-------------------------silver.order_reviews table-------------------------*/
SELECT * FROM silver.order_reviews;

--Checking if only rows with latest reviews are kept
SELECT COUNT(*) AS Total_Rows FROM bronze.order_reviews;
SELECT COUNT(*) AS Total_Rows FROM silver.order_reviews;

--Checking if only latest review is taken
SELECT order_id,
       COUNT(*) AS duplicates
FROM silver.order_reviews
GROUP BY order_id
HAVING COUNT(*) > 1;


/*-------------------------silver.customers table-------------------------*/
SELECT * FROM silver.customers;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.customers;

--Checking if zip_code is padded
SELECT 
   MIN(customer_zip_code_prefix) AS min_zip_code_prefix, 
   MAX(customer_zip_code_prefix) AS max_zip_code_prefix
FROM silver.customers;

--Checking for zip code and state inconsistencies
SELECT DISTINCT *
FROM silver.customers c
INNER JOIN silver.geolocation g
  ON c.customer_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE c.customer_state <> g.geolocation_state;


/*-------------------------silver.products table-------------------------*/
SELECT * FROM silver.products;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.products;

--Checking if values are replaced
SELECT
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS product_id_Nulls,
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS product_category_name_Nulls,  
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS product_weight_g_Nulls,           
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS product_length_cm_Nulls,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS product_height_cm_Null,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS product_width_cm_Nulls
FROM silver.products;

--Referential Integrity Check
SELECT DISTINCT p.product_category_name
FROM silver.products p
LEFT JOIN silver.product_category_name_translation t
ON p.product_category_name =t.product_category_name
WHERE p.product_category_name IS NOT NULL
AND t.product_category_name IS NULL;

--Checking for invalid entries
SELECT
   MIN(product_weight_g) AS min_weight_g, MAX(product_weight_g) AS max_product_weight_g,
   MIN(product_length_cm) AS min_product_length_cm, MAX(product_length_cm) AS max_product_length_cm,
   MIN(product_height_cm) AS min_product_height_cm, MAX(product_height_cm) AS max_product_height_cm,
   MIN(product_width_cm) AS min_product_width_cm, MAX(product_width_cm) AS max_product_width_cm
FROM silver.products;


SELECT p.product_category_name, t.product_category_name_english,
       p.product_weight_g, p.product_length_cm, p.product_height_cm, p.product_width_cm
FROM silver.products p
LEFT JOIN silver.product_category_name_translation t
       ON p.product_category_name = t.product_category_name
WHERE product_weight_g = 0 or product_weight_g =40425;


/*-------------------------silver.product_category_name_translation table-------------------------*/
SELECT * FROM silver.product_category_name_translation;

--Checking if product category unknown is added
SELECT COUNT(*) AS Total_Rows FROM bronze.product_category_name_translation;
SELECT COUNT(*) AS Total_Rows FROM silver.product_category_name_translation;

SELECT DISTINCT product_category_name FROM silver.product_category_name_translation;


/*-------------------------silver.sellers table-------------------------*/
SELECT * FROM silver.sellers;

--Total number of rows
SELECT COUNT(*) AS Total_Rows FROM silver.sellers;

--Checking if zip_code is padded
SELECT 
   MIN(seller_zip_code_prefix) AS min_zip_code_prefix, 
   MAX(seller_zip_code_prefix) AS max_zip_code_prefix
FROM silver.sellers;

--Checking for zip code and state inconsistencies
SELECT DISTINCT *
FROM silver.sellers s
INNER JOIN silver.geolocation g
  ON s.seller_zip_code_prefix = g.geolocation_zip_code_prefix
WHERE s.seller_state <> g.geolocation_state;


/*-------------------------silver.geolocation table-------------------------*/
SELECT * FROM silver.geolocation;

--Checking if duplicate values are removed
SELECT COUNT(*) AS Total_Rows FROM bronze.geolocation;
SELECT COUNT(*) AS Total_Rows FROM silver.geolocation;

SELECT geolocation_zip_code_prefix,
       COUNT(*) AS duplicates
FROM silver.geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1
ORDER BY duplicates DESC;

/*------------------------Data Cleaning and Transformation-------------------------*/

--1)silver.order_items table
--Total records : 112650
--4 records with shipping_limit_date values outside the primary dataset date range were flagged and retained

--2)silver.orders table
--Total records : 99441
--Data sequence inconsistencies were flagged and retained

--3)silver.order_payments
--Total records : 103886
--Corrected payment_installments from 0 to 1 for 2 records.

--4)silver.order_reviews table
--Total records : 98673
--Retained only the latest review for each order

--5)silver.customers table
--Total records : 99441
--Standardized customer_zip_code_prefix by padding leading 0 to maintain a consistent 5-digit format
--Standardized customer states using the most frequent geolocation state for each zip code prefix; retained original states where no match was available

--6)silver.products table
--Total records : 32951
--Replaced 610 null or blank values found in product_category_name column with 'unknown'
--product_weight_g changed from 0 to NULL for 4 records as 0 is not a valid product weight

--7)silver.product_category_name_translation table
--Total records : 74
--Added mapping for 2 previously unmapped product categories (pc_gamer -> gaming PC and portateis_cozinha_e_preparadores_de_alimentos -> kitchen portables and food processors), along with unknown -> unknown mapping           

--8)silver.sellers table
--Total records : 3095
--Standardized seller_zip_code_prefix by padding leading 0 to maintain a consistent 5-digit format
--Standardized seller states using the most frequent geolocation state for each zip code prefix; retained original states where no match was available

--9)silver.geolocation table
--Total records : 720148
--Removed duplicate records
--Standardized city and state using the most frequent city-state combination per zip code prefix


