# Olist E-Commerce (Brazil, Sep 2016 - Oct 2018) Analysis

An end-to-end **Olist E-Commerce Analysis** project built using **SQL Server (SSMS)** and **Power BI** to transform raw e-commerce data into meaningful business insights.

## Tools & Technologies

- **SQL Server** - Relational database engine for database creation, ETL, data transformation, and data modeling
- **SQL Server Management Studio** - IDE for SQL development and database management
- **Power BI** - Data modeling, dashboard development, and visualization
- **DAX** - KPI measures and calculated columns 

## SQL Concepts Used

- Joins
- Aggregations
- Window Functions
- CTEs
- Views
- Stored Procedures
- Data Profiling
- Data Validation
- Surrogate Keys
- Galaxy Schema
- Medallion Architecture

## Power BI Concepts Used

- Data Modeling
- DAX Measures
- Calculated Columns
- Dashboard Development

## Dataset

**Olist E-Commerce Dataset (Brazil) — Kaggle**

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Project Overview

The project follows a **Bronze–Silver–Gold (Medallion Architecture)** approach to transform raw e-commerce data into a structured dataset for Power BI analysis and visualization.

## Bronze Layer

- Created the SQL Server database and Bronze schema.
- Created tables for the raw Olist e-commerce data.
- Loaded the CSV files into the Bronze layer.
- Performed data profiling and validation.
- Checked duplicates, nulls, relationships, invalid entries and date fields.


### Data Profiling Findings

#### 1) bronze.order_items table
- Total records : 112650
- No null values or duplicates found
- No orphan records found in order_id, seller_id, product_id columns 
- 4 records have shipping_limit_date in 2020 (outside the dataset's 2016-2018 date range)

#### 2) bronze.orders table
- Total records : 99441
- Null values found in order_approved_at, order_delivered_carrier_date, order_delivered_customer_date; these may represent incomplete or unfulfilled order stages
- No duplicates found
- No orphan records found in customer_id column
- Data sequence inconsistencies identified : order_delivered_carrier_date precedes order_approved_at in some records and exceeds order_delivered_customer_date in others.

#### 3) bronze.order_payments
- Total records : 103886
- No null values or duplicates found
- No orphan records found in order_id column
- payment_installments contains 0 in 2 records

#### 4) bronze.order_reviews table
- Total records : 99224
- No null values found
- duplicate values found combination of review_id and order_id, while duplicate review_id and order_id values exist individually
- No orphan records found
- No invalid entries found

#### 5) bronze.customers table
- Total records : 99441
- No null values or duplicates found
- orphan records found in customer_zip_code_prefix
- No invalid entries found
- Identified customer_zip_code_prefix with state inconsistencies compared with geolocation data

#### 6) bronze.products table
- Total records : 32951
- 610 null values found in product_category_name column, 2 in each product_length_cm, product_width_cm, product_height_cm and product_weight_g columns
- No duplicates found
- 2 unmapped product categories identified : pc_gamer and portateis_cozinha_e_preparadores_de_alimentos
- product_weight_g contains 0 in 4 records and 40425 gm in 1 record

#### 7) bronze.product_category_name_translation table
- Total records : 71
- No null values, duplicates or invalid entries found

#### 8) bronze.sellers table
- Total records : 3095
- No null values or duplicates found
- 7 orphan records found in seller_zip_code_prefix column
- No invalid entries found
- Identified seller_zip_code_prefix with state inconsistencies compared with geolocation data

#### 9) bronze.geolocation table
- Total records : 1000163
- No null values found
- Duplicate records identified
- Identified zip prefixes associated with multiple city-state combinations

## Silver Layer

Cleaned and standardized the data based on the data profiling findings.

#### 1) silver.order_items table
- Total records : 112650
- 4 records with shipping_limit_date values outside the primary dataset date range were flagged and retained

#### 2) silver.orders table
- Total records : 99441
- Data sequence inconsistencies were flagged and retained

#### 3) silver.order_payments
- Total records : 103886
- Corrected payment_installments from 0 to 1 for 2 records.

#### 4) silver.order_reviews table
- Total records : 98673
- Retained only the latest review for each order

#### 5) silver.customers table
- Total records : 99441
- Standardized customer_zip_code_prefix by padding leading 0 to maintain a consistent 5-digit format
- Standardized customer states using the most frequent geolocation state for each zip code prefix; retained original states where no match was available

#### 6) silver.products table
- Total records : 32951
- Replaced 610 null or blank values found in product_category_name column with 'unknown'
- product_weight_g changed from 0 to NULL for 4 records as 0 is not a valid product weight

#### 7) silver.product_category_name_translation table
- Total records : 74
- Added mapping for 2 previously unmapped product categories (pc_gamer -> gaming PC and portateis_cozinha_e_preparadores_de_alimentos -> kitchen portables and food processors), along with unknown -> unknown mapping

#### 8) silver.sellers table
- Total records : 3095
- Standardized seller_zip_code_prefix by padding leading 0 to maintain a consistent 5-digit format
- Standardized seller states using the most frequent geolocation state for each zip code prefix; retained original states where no match was available

#### 9) silver.geolocation table
- Total records : 720148
- Removed duplicate records
- Standardized city and state using the most frequent city-state combination per zip code prefix


## Gold Layer

Created a **galaxy schema** consisting of:

**2 Fact Tables**
- `gold.fact_sales`
- `gold.fact_payments`

**3 Dimension Tables in SQL and 1 dim_date table in Power BI**
- `gold.dim_customers`
- `gold.dim_sellers`
- `gold.dim_products`
- `dim_date`

Surrogate keys were created to establish relationships between the fact and dimension tables.

## Power BI Dashboard

Developed a **4-page Power BI dashboard** to analyze Olist e-commerce data (Brazil, Sep 2016 - Oct 2018).

- **Overview:** KPIs, orders by status, monthly orders and revenue, top 10 product categories
- **Delivery & Reviews:** delivery performance and customer review scores
- **Payments:** payment types and credit card installments
- **Sellers & Customers:** sellers and customers by state, with revenue

## Business Questions

- How are orders and revenue changing over time?
- Which product category earns the most revenue?
- How does late delivery affect customer reviews?
- Which states have the most late deliveries?
- Which payment types and installment plans do customers prefer?
- Which states have the most sellers, customers and revenue?

## Key KPIs

| KPI | Value |
|---|---:|
| **Total Orders** | **99,441** |
| **Total Revenue** | **R$ 13.22M** |
| **Total Freight** | **R$ 2.20M** |
| **Average Order Value** | **R$ 159.83** |
| **Average Delivery Days** | **12.50** |
| **Average Review Score** | **4.09** |

*Total Revenue, Total Freight and Average Order Value are based on delivered orders only. Average Order Value includes freight.*

## Key Insights

- 96,478 of the 99,441 orders (about 97%) were delivered
- **health_beauty** was the top product category at R$ 1.2M revenue
- On-time deliveries had an average review score of **4.29**, compared to **2.27** for late deliveries
- **57K reviews** gave 5 stars, the most of any score
- **Alagoas (AL)** had the highest late delivery rate at **21.41%**
- **Credit card** was the most used payment type (**73.92%** of payments) and brought in **R$ 12.54M**
- Most credit card payments were made in **1 installment** (25.46K payments)
- **Sao Paulo (SP)** led in both seller revenue (**R$ 8.45M**) and customer revenue (**R$ 5.07M**)


