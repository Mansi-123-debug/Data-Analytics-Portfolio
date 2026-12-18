/*
========================================================================
  Stored Procedure_Silver Layer
========================================================================
*/

USE OlistDB;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
  DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
  BEGIN TRY
     SET @batch_start_time = GETDATE();
     PRINT '==================================================================';
     PRINT 'Loading Silver Layer';
     PRINT '==================================================================';

     --Loading silver.order_items table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.order_items';
     TRUNCATE TABLE silver.order_items;
     PRINT '>>Inserting Data Into : silver.order_items';
     INSERT INTO silver.order_items (
            order_id,
            order_item_id,
            product_id,
            seller_id,
            shipping_limit_date,
            flag_invalid_shipping_date,
            price,
            freight_value)

     SELECT 
            TRIM(order_id)        AS order_id,
            order_item_id,
            TRIM(product_id)      AS product_id,
            TRIM(seller_id)       AS seller_id,
            shipping_limit_date,
            CASE
               WHEN shipping_limit_date > '2018-12-31' THEN 1 ELSE 0
            END AS flag_invalid_shipping_date,
            price,
            freight_value
     FROM bronze.order_items;

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

      --Loading silver.orders table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.orders';
     TRUNCATE TABLE silver.orders;
     PRINT '>>Inserting Data Into : silver.orders';
     INSERT INTO silver.orders (
            order_id,
            customer_id,
            order_status,
            order_purchase_timestamp,
            order_approved_at,
            order_delivered_carrier_date,
            order_delivered_customer_date,
            order_estimated_delivery_date,
            flag_invalid_date)
     SELECT 
            TRIM(order_id)                 AS order_id,
            TRIM(customer_id)              AS customer_id,
            TRIM(order_status)             AS order_status,
            order_purchase_timestamp,
            order_approved_at,
            order_delivered_carrier_date,
            order_delivered_customer_date,
            order_estimated_delivery_date,
            CASE 
               WHEN order_approved_at > order_delivered_carrier_date OR order_delivered_carrier_date > order_delivered_customer_date
               THEN 1 ELSE 0
            END AS flag_invalid_date
     FROM bronze.orders;

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

      --Loading silver.order_payments table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.order_payments ';
     TRUNCATE TABLE silver.order_payments ;
     PRINT '>>Inserting Data Into : silver.order_payments ';
     INSERT INTO silver.order_payments(
            order_id,
            payment_sequential,
            payment_type,
            payment_installments,
            payment_value
            )   
     SELECT 
            TRIM(order_id)         AS order_id,
            payment_sequential,
            TRIM(payment_type)     AS payment_type,
            CASE 
               WHEN payment_installments = 0 THEN 1 ELSE payment_installments
            END AS payment_installments,
            payment_value
     FROM bronze.order_payments;

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

      --Loading silver.order_reviews table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.order_reviews';
     TRUNCATE TABLE silver.order_reviews;
     PRINT '>>Inserting Data Into : silver.order_reviews';
     INSERT INTO silver.order_reviews (
            review_id,
            order_id,
            review_score,
            review_creation_date,
            review_answer_timestamp ) 
     SELECT 
            TRIM(review_id)       AS review_id,
            TRIM(order_id)        AS order_id,
            review_score,
            review_creation_date,
            review_answer_timestamp
     FROM( 
         SELECT *,
         ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY review_creation_date DESC, review_answer_timestamp DESC) AS flag_last
         FROM bronze.order_reviews) d
     WHERE flag_last = 1;
 
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';


       --Loading silver.customers table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.customers';
     TRUNCATE TABLE silver.customers;
     PRINT '>>Inserting Data Into : silver.customers';

      WITH geo AS (
            SELECT geolocation_zip_code_prefix,
                  TRIM(geolocation_state) AS geolocation_state,
                  COUNT(*) AS record_count,
                  ROW_NUMBER() OVER (PARTITION BY geolocation_zip_code_prefix 
                                       ORDER BY COUNT(*) DESC,
                                                TRIM(geolocation_state)) AS rn
            FROM bronze.geolocation 
            GROUP BY geolocation_zip_code_prefix,
                    TRIM(geolocation_state)
     )           
                
    
     INSERT INTO silver.customers (
            customer_id,
            customer_unique_id,
            customer_zip_code_prefix,
            customer_city,
            customer_state )
     SELECT 
            TRIM(c.customer_id),
            TRIM(c.customer_unique_id),
            RIGHT(CONCAT('0',c.customer_zip_code_prefix),5),
            TRIM(c.customer_city),
            COALESCE(g.geolocation_state,TRIM(c.customer_state)) 
     FROM bronze.customers c
     LEFT JOIN geo g   
       ON g.geolocation_zip_code_prefix = c.customer_zip_code_prefix
     AND g.rn = 1; 

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

   --Loading silver.products table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.products';
     TRUNCATE TABLE silver.products;
     PRINT '>>Inserting Data Into : silver.products';
     INSERT INTO silver.products(
            product_id,
            product_category_name,
            product_weight_g,                      
            product_length_cm,                     
            product_height_cm ,                    
            product_width_cm   )                
     SELECT            
            TRIM(product_id),
            COALESCE (NULLIF(TRIM(product_category_name),''),'Unknown') AS product_category_name,
            CASE
              WHEN product_weight_g = 0 THEN NULL ELSE product_weight_g
            END AS product_weight_g,                      
            product_length_cm,                     
            product_height_cm ,                    
            product_width_cm  
     FROM bronze.products;

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

   --Loading silver.product_category_name_translation table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.product_category_name_translation';
     TRUNCATE TABLE silver.product_category_name_translation;
     PRINT '>>Inserting Data Into : silver.product_category_name_translation';
     INSERT INTO silver.product_category_name_translation (
            product_category_name,
            product_category_name_english)                
     SELECT 
            TRIM(product_category_name),
            TRIM(product_category_name_english)   
     FROM bronze.product_category_name_translation
     UNION ALL
     SELECT product_category_name,
            product_category_name_english
     FROM (VALUES('pc_gamer','gaming PC'),
                 ('portateis_cozinha_e_preparadores_de_alimentos','kitchen portables and food processors'),
                 ('unknown','unknown')
          )AS missing(product_category_name,product_category_name_english);

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';


   --Loading silver.sellers table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.sellers';
     TRUNCATE TABLE silver.sellers;
     PRINT '>>Inserting Data Into : silver.sellers';

     WITH geo AS (
            SELECT geolocation_zip_code_prefix,
                  TRIM(geolocation_state) AS geolocation_state,
                  COUNT(*) AS record_count,
                  ROW_NUMBER() OVER (PARTITION BY geolocation_zip_code_prefix 
                                       ORDER BY COUNT(*) DESC,
                                                TRIM(geolocation_state)) AS rn
            FROM bronze.geolocation 
            GROUP BY geolocation_zip_code_prefix,
                    TRIM(geolocation_state)
     )

     INSERT INTO silver.sellers (
            seller_id,
            seller_zip_code_prefix,
            seller_city,	              
            seller_state    )                
                
     SELECT 
            TRIM(s.seller_id),
            RIGHT(CONCAT('0',s.seller_zip_code_prefix),5),
            TRIM(s.seller_city),	              
            COALESCE (g.geolocation_state,TRIM(s.seller_state))
     FROM bronze.sellers s
     LEFT JOIN geo g    
     ON g.geolocation_zip_code_prefix = s.seller_zip_code_prefix
     AND g.rn = 1; 

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';


    --Loading silver.geolocation table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : silver.geolocation';
     TRUNCATE TABLE silver.geolocation;
     PRINT '>>Inserting Data Into : silver.geolocation';

     WITH geo AS (
           SELECT geolocation_zip_code_prefix,
                  TRIM(geolocation_city) AS geolocation_city,
                  TRIM(geolocation_state) AS geolocation_state,
                  COUNT(*) AS record_count,
                  ROW_NUMBER() OVER (PARTITION BY geolocation_zip_code_prefix 
                                       ORDER BY COUNT(*) DESC,
                                                TRIM(geolocation_city),
                                                TRIM(geolocation_state)) AS rn
           FROM bronze.geolocation 
           GROUP BY geolocation_zip_code_prefix,
                    TRIM(geolocation_city),
                    TRIM(geolocation_state)
     )

     INSERT INTO silver.geolocation (
            geolocation_zip_code_prefix,
            geolocation_lat,                
            geolocation_lng,                 
            geolocation_city,                
            geolocation_state  )

     SELECT DISTINCT 
            RIGHT(CONCAT('0',g.geolocation_zip_code_prefix),5),
            g.geolocation_lat,                
            g.geolocation_lng,                 
            l.geolocation_city,                
            l.geolocation_state  
     FROM bronze.geolocation g
     INNER JOIN geo l
     ON g.geolocation_zip_code_prefix = l.geolocation_zip_code_prefix
     WHERE l.rn = 1;

     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     SET @batch_end_time = GETDATE();
     PRINT '==================================================================';
     PRINT 'Loading Silver Layer is completed.';
     PRINT '>>Total Load Duration: '+ CAST(DATEDIFF(second,@batch_start_time,@batch_end_time) AS NVARCHAR)+' seconds';
     PRINT '==================================================================';
  END TRY

  BEGIN CATCH
     PRINT '==================================================================';
     PRINT 'ERROR OCCURED DURING LOADING SILVER LAYER';
     PRINT 'Error Message :' + ERROR_MESSAGE();
     PRINT 'Error Number :' + CAST(ERROR_NUMBER() AS NVARCHAR);
     PRINT 'Error State :' + CAST(ERROR_STATE() AS NVARCHAR);
     PRINT '==================================================================';
  END CATCH

END 


EXEC silver.load_silver;
GO