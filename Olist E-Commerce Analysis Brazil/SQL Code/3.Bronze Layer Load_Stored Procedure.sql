/*
========================================================================
  Stored Procedure_Bronze Layer
========================================================================
*/ 

USE OlistDB;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
  DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
  BEGIN TRY
     SET @batch_start_time = GETDATE();
     PRINT '==================================================================';
     PRINT 'Loading Bronze Layer';
     PRINT '==================================================================';

     --Loading bronze.order_items table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.order_items';
     TRUNCATE TABLE bronze.order_items;
     PRINT '>>Inserting Data Into : bronze.order_items';
     BULK INSERT bronze.order_items
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_order_items_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.orders table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.orders';
     TRUNCATE TABLE bronze.orders;
     PRINT '>>Inserting Data Into : bronze.orders';
     BULK INSERT bronze.orders
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_orders_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';
     --Loading bronze.order_payments table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.order_payments';
     TRUNCATE TABLE bronze.order_payments;
     PRINT '>>Inserting Data Into : bronze.order_payments';
     BULK INSERT bronze.order_payments
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_order_payments_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';
    
     --Loading bronze.order_reviews table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.order_reviews';
     TRUNCATE TABLE bronze.order_reviews;
     PRINT '>>Inserting Data Into : bronze.order_reviews';
     BULK INSERT bronze.order_reviews
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_order_reviews_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0d0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.customers table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.customers';
     TRUNCATE TABLE bronze.customers;
     PRINT '>>Inserting Data Into : bronze.customers';
     BULK INSERT bronze.customers
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_customers_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.products table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.products';
     TRUNCATE TABLE bronze.products;
     PRINT '>>Inserting Data Into : bronze.products';
     BULK INSERT bronze.products
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_products_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.product_category_name_translation table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.product_category_name_translation';
     TRUNCATE TABLE bronze.product_category_name_translation;
     PRINT '>>Inserting Data Into : bronze.product_category_name_translation';
     BULK INSERT bronze.product_category_name_translation
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\product_category_name_translation.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0d0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.sellers table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.sellers';
     TRUNCATE TABLE bronze.sellers;
     PRINT '>>Inserting Data Into : bronze.sellers';
     BULK INSERT bronze.sellers
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_sellers_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     --Loading bronze.geolocation table
     SET @start_time = GETDATE();
     PRINT '>>Truncating Table : bronze.geolocation';
     TRUNCATE TABLE bronze.geolocation;
     PRINT '>>Inserting Data Into : bronze.geolocation';
     BULK INSERT bronze.geolocation
     FROM 'C:\Users\Mansi\OneDrive\Desktop\Olist\olist_geolocation_dataset.csv'
     WITH (
        FIRSTROW = 2,
        FORMAT = 'CSV',
        ROWTERMINATOR = '0x0a',
        CODEPAGE = '65001',
        TABLOCK
     );
     SET @end_time = GETDATE();
     PRINT '>>Load Duration: '+ CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+' seconds';
     PRINT '>>-----------------------------------------------------------';

     SET @batch_end_time = GETDATE();
     PRINT '==================================================================';
     PRINT 'Loading Bronze Layer is completed.';
     PRINT '>>Total Load Duration: '+ CAST(DATEDIFF(second,@batch_start_time,@batch_end_time) AS NVARCHAR)+' seconds';
     PRINT '==================================================================';
  END TRY

  BEGIN CATCH
     PRINT '==================================================================';
     PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER';
     PRINT 'Error Message :' + ERROR_MESSAGE();
     PRINT 'Error Number :' + CAST(ERROR_NUMBER() AS NVARCHAR);
     PRINT 'Error State :' + CAST(ERROR_STATE() AS NVARCHAR);
     PRINT '==================================================================';
  END CATCH

END 





EXEC bronze.load_bronze;
GO
