-- ============================================================
-- 03_setup_kpi.sql
-- Purpose: One-time setup of dimensional model
-- Run: Manually once on initial deployment
-- ============================================================
-- DIM_CUSTOMER
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.dim_customer (
     customer_key        INT         NOT NULL
    ,customer_id         TEXT        NOT NULL
    ,customer_name       TEXT
    ,segment             TEXT
);
-- DIM_PRODUCT
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.dim_product (
     product_key         INT         NOT NULL
    ,product_id          TEXT        NOT NULL
    ,product_name        TEXT        NOT NULL
    ,category            TEXT
    ,sub_category        TEXT
);
-- DIM_GEOGRAPHY
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.dim_geography (
     geography_key       INT         NOT NULL
    ,postal_code         TEXT
    ,city                TEXT        NOT NULL
    ,state               TEXT        NOT NULL
    ,region              TEXT        NOT NULL
    ,country             TEXT        NOT NULL
);
-- DIM_SHIP_MODE
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.dim_ship_mode (
     ship_mode_key       INT         NOT NULL
    ,ship_mode           TEXT        NOT NULL
);
-- DIM_DATE
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.dim_date (
     date_key            INT         NOT NULL
    ,date_actual         DATE
    ,day_of_week         INT
    ,day_name            TEXT
    ,day_of_month        INT
    ,day_of_year         INT
    ,week_of_year        INT
    ,month_actual        INT
    ,month_name          TEXT
    ,month_name_short    TEXT
    ,quarter_actual      INT
    ,quarter_name        TEXT
    ,year_actual         INT
    ,first_day_of_month  DATE
    ,last_day_of_month   DATE
    ,is_weekend          BOOLEAN
);
-- FACT_SALES
CREATE TABLE IF NOT EXISTS reporting_pipeline.kpi.fact_sales (
     row_id              TEXT            NOT NULL
    ,order_id            TEXT            NOT NULL
    ,order_date_key      INT
    ,ship_date_key       INT
    ,customer_key        INT
    ,product_key         INT
    ,geography_key       INT
    ,ship_mode_key       INT
    ,sales               NUMERIC(12,2)
    ,quantity            INT
    ,discount            NUMERIC(12,2)
    ,profit              NUMERIC(12,2)
    ,days_to_ship        INT
    ,profit_margin       NUMERIC(12,2)
);
-- ROLE PLAYING VIEWS
CREATE OR REPLACE VIEW reporting_pipeline.kpi.dim_order_date AS
SELECT
     date_key            AS order_date_key
    ,date_actual         AS order_date_actual
    ,day_of_week         AS order_day_of_week
    ,day_name            AS order_day_name
    ,day_of_month        AS order_day_of_month
    ,day_of_year         AS order_day_of_year
    ,week_of_year        AS order_week_of_year
    ,month_actual        AS order_month_actual
    ,month_name          AS order_month_name
    ,month_name_short    AS order_month_name_short
    ,quarter_actual      AS order_quarter_actual
    ,quarter_name        AS order_quarter_name
    ,year_actual         AS order_year_actual
    ,first_day_of_month  AS order_first_day_of_month
    ,last_day_of_month   AS order_last_day_of_month
    ,is_weekend          AS order_is_weekend
FROM reporting_pipeline.kpi.dim_date;
CREATE OR REPLACE VIEW reporting_pipeline.kpi.dim_ship_date AS
SELECT
     date_key            AS ship_date_key
    ,date_actual         AS ship_date_actual
    ,day_of_week         AS ship_day_of_week
    ,day_name            AS ship_day_name
    ,day_of_month        AS ship_day_of_month
    ,day_of_year         AS ship_day_of_year
    ,week_of_year        AS ship_week_of_year
    ,month_actual        AS ship_month_actual
    ,month_name          AS ship_month_name
    ,month_name_short    AS ship_month_name_short
    ,quarter_actual      AS ship_quarter_actual
    ,quarter_name        AS ship_quarter_name
    ,year_actual         AS ship_year_actual
    ,first_day_of_month  AS ship_first_day_of_month
    ,last_day_of_month   AS ship_last_day_of_month
    ,is_weekend          AS ship_is_weekend
FROM reporting_pipeline.kpi.dim_date;