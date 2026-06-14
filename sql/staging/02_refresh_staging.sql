-- ============================================================
-- 02_refresh_staging.sql
-- Purpose: Truncate and reload staging from raw
-- Run: Every scheduled pipeline execution
-- ============================================================
TRUNCATE TABLE reporting_pipeline.staging.superstore;
INSERT INTO reporting_pipeline.staging.superstore (
     row_id
    ,order_id
    ,customer_id
    ,product_id
    ,order_date
    ,ship_date
    ,customer_name
    ,segment
    ,country
    ,city
    ,state
    ,postal_code
    ,region
    ,ship_mode
    ,category
    ,sub_category
    ,product_name
    ,sales
    ,quantity
    ,discount
    ,profit
)
SELECT
     TRIM(row_id)
    ,TRIM(order_id)
    ,TRIM(customer_id)
    ,TRIM(product_id)
    ,TO_DATE(TRIM(order_date), 'MM/DD/YYYY')
    ,TO_DATE(TRIM(ship_date),  'MM/DD/YYYY')
    ,TRIM(customer_name)
    ,TRIM(segment)
    ,TRIM(country)
    ,TRIM(city)
    ,TRIM(state)
    ,TRIM(postal_code)
    ,TRIM(region)
    ,TRIM(ship_mode)
    ,TRIM(category)
    ,TRIM(sub_category)
    ,TRIM(product_name)
    ,CAST(REPLACE(TRIM(sales),    ',', '') AS NUMERIC(12,2))
    ,CAST(REPLACE(TRIM(quantity), ',', '') AS INTEGER)
    ,CAST(REPLACE(TRIM(discount), ',', '') AS NUMERIC(5,4))
    ,CAST(REPLACE(TRIM(profit),   ',', '') AS NUMERIC(12,2))
FROM reporting_pipeline.raw.raw_superstore
WHERE TRIM(order_id)   IS NOT NULL
AND   TRIM(order_date) IS NOT NULL
AND   TRIM(sales)      IS NOT NULL;