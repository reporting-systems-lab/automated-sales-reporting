-- ============================================================
-- 03_refresh_kpi.sql
-- Purpose: Truncate and reload all dimensions and fact table
-- Run: Every scheduled pipeline execution
-- ============================================================
-- TRUNCATE ORDER: fact first then dimensions
TRUNCATE TABLE reporting_pipeline.kpi.fact_sales;
TRUNCATE TABLE reporting_pipeline.kpi.dim_customer;
TRUNCATE TABLE reporting_pipeline.kpi.dim_product;
TRUNCATE TABLE reporting_pipeline.kpi.dim_geography;
TRUNCATE TABLE reporting_pipeline.kpi.dim_ship_mode;
TRUNCATE TABLE reporting_pipeline.kpi.dim_date;
-- ============================================================
-- DIM_CUSTOMER
-- ============================================================
INSERT INTO reporting_pipeline.kpi.dim_customer (
     customer_key
    ,customer_id
    ,customer_name
    ,segment
)
VALUES (
     -1
    ,'UNKNOWN'
    ,'Unknown Customer'
    ,'Unknown'
);
INSERT INTO reporting_pipeline.kpi.dim_customer (
     customer_key
    ,customer_id
    ,customer_name
    ,segment
)
SELECT
     ROW_NUMBER() OVER (ORDER BY customer_id)::INT
    ,customer_id
    ,customer_name
    ,segment
FROM
(
    SELECT DISTINCT
         customer_id
        ,customer_name
        ,segment
    FROM reporting_pipeline.staging.superstore
    WHERE customer_id IS NOT NULL
) sub;
-- ============================================================
-- DIM_PRODUCT
-- ============================================================
INSERT INTO reporting_pipeline.kpi.dim_product (
     product_key
    ,product_id
    ,product_name
    ,category
    ,sub_category
)
VALUES (
     -1
    ,'UNKNOWN'
    ,'Unknown Product'
    ,'Unknown'
    ,'Unknown'
);
INSERT INTO reporting_pipeline.kpi.dim_product (
     product_key
    ,product_id
    ,product_name
    ,category
    ,sub_category
)
SELECT
     ROW_NUMBER() OVER (ORDER BY product_id, product_name)::INT
    ,product_id
    ,product_name
    ,category
    ,sub_category
FROM
(
    SELECT DISTINCT
         product_id
        ,product_name
        ,category
        ,sub_category
    FROM reporting_pipeline.staging.superstore
    WHERE product_id IS NOT NULL
) sub;
-- ============================================================
-- DIM_GEOGRAPHY
-- ============================================================
INSERT INTO reporting_pipeline.kpi.dim_geography (
     geography_key
    ,postal_code
    ,city
    ,state
    ,region
    ,country
)
VALUES (
     -1
    ,'UNKNOWN'
    ,'Unknown City'
    ,'Unknown State'
    ,'Unknown Region'
    ,'Unknown Country'
);
INSERT INTO reporting_pipeline.kpi.dim_geography (
     geography_key
    ,postal_code
    ,city
    ,state
    ,region
    ,country
)
SELECT
     ROW_NUMBER() OVER (ORDER BY country, state, city, region)::INT
    ,postal_code
    ,city
    ,state
    ,region
    ,country
FROM
(
    SELECT DISTINCT
         postal_code
        ,city
        ,state
        ,region
        ,country
    FROM reporting_pipeline.staging.superstore
) sub;
-- ============================================================
-- DIM_SHIP_MODE
-- ============================================================
INSERT INTO reporting_pipeline.kpi.dim_ship_mode (
     ship_mode_key
    ,ship_mode
)
VALUES (
     -1
    ,'Unknown'
);
INSERT INTO reporting_pipeline.kpi.dim_ship_mode (
     ship_mode_key
    ,ship_mode
)
SELECT
     ROW_NUMBER() OVER (ORDER BY ship_mode)::INT
    ,ship_mode
FROM
(
    SELECT DISTINCT
        ship_mode
    FROM reporting_pipeline.staging.superstore
    WHERE ship_mode IS NOT NULL
) sub;
-- ============================================================
-- DIM_DATE
-- ============================================================
INSERT INTO reporting_pipeline.kpi.dim_date (
     date_key
    ,date_actual
    ,day_of_week
    ,day_name
    ,day_of_month
    ,day_of_year
    ,week_of_year
    ,month_actual
    ,month_name
    ,month_name_short
    ,quarter_actual
    ,quarter_name
    ,year_actual
    ,first_day_of_month
    ,last_day_of_month
    ,is_weekend
)
SELECT
     TO_CHAR(d, 'YYYYMMDD')::INT
    ,d::DATE
    ,EXTRACT(DOW FROM d)::INT
    ,TRIM(TO_CHAR(d, 'Day'))
    ,EXTRACT(DAY FROM d)::INT
    ,EXTRACT(DOY FROM d)::INT
    ,EXTRACT(WEEK FROM d)::INT
    ,EXTRACT(MONTH FROM d)::INT
    ,TRIM(TO_CHAR(d, 'Month'))
    ,TRIM(TO_CHAR(d, 'Mon'))
    ,EXTRACT(QUARTER FROM d)::INT
    ,'Q' || EXTRACT(QUARTER FROM d)::INT
    ,EXTRACT(YEAR FROM d)::INT
    ,DATE_TRUNC('month', d)::DATE
    ,(DATE_TRUNC('month', d) + INTERVAL '1 month' - INTERVAL '1 day')::DATE
    ,EXTRACT(DOW FROM d) IN (0, 6)
FROM GENERATE_SERIES(
    (SELECT MIN(order_date) FROM reporting_pipeline.staging.superstore)
    ,(SELECT MAX(order_date) FROM reporting_pipeline.staging.superstore)
    ,'1 day'::INTERVAL
) AS t(d);
-- ============================================================
-- FACT_SALES
-- ============================================================
INSERT INTO reporting_pipeline.kpi.fact_sales (
     row_id
    ,order_id
    ,order_date_key
    ,ship_date_key
    ,customer_key
    ,product_key
    ,geography_key
    ,ship_mode_key
    ,sales
    ,quantity
    ,discount
    ,profit
    ,days_to_ship
    ,profit_margin
)
SELECT
     s.row_id
    ,s.order_id
    ,TO_CHAR(s.order_date, 'YYYYMMDD')::INT
    ,TO_CHAR(s.ship_date,  'YYYYMMDD')::INT
    ,COALESCE(dc.customer_key,   -1)
    ,COALESCE(dp.product_key,    -1)
    ,COALESCE(dg.geography_key,  -1)
    ,COALESCE(dsm.ship_mode_key, -1)
    ,s.sales
    ,s.quantity
    ,s.discount
    ,s.profit
    ,(s.ship_date - s.order_date)::INT
    ,CASE
        WHEN s.sales = 0 THEN NULL
        ELSE ROUND((s.profit / s.sales)::NUMERIC, 4)
    END
FROM reporting_pipeline.staging.superstore s
LEFT JOIN reporting_pipeline.kpi.dim_customer dc
    ON  s.customer_id   = dc.customer_id
LEFT JOIN reporting_pipeline.kpi.dim_product dp
    ON  s.product_id    = dp.product_id
    AND s.product_name  = dp.product_name
LEFT JOIN reporting_pipeline.kpi.dim_geography dg
    ON  s.city          = dg.city
    AND s.state         = dg.state
    AND s.country       = dg.country
    AND s.region        = dg.region
    AND COALESCE(s.postal_code, '') = COALESCE(dg.postal_code, '')
LEFT JOIN reporting_pipeline.kpi.dim_ship_mode dsm
    ON  s.ship_mode     = dsm.ship_mode;