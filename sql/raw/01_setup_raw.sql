-- ============================================================
-- 01_setup_raw.sql
-- Purpose: One-time setup of schemas and raw table
-- Run: Manually once on initial deployment
-- ============================================================
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS kpi;
CREATE TABLE IF NOT EXISTS reporting_pipeline.raw.raw_superstore (
     row_id          TEXT  
    ,order_id        TEXT        
    ,order_date      TEXT
    ,ship_date       TEXT
    ,ship_mode       TEXT
    ,customer_id     TEXT      
    ,customer_name   TEXT
    ,segment         TEXT
    ,country         TEXT
    ,city            TEXT
    ,state           TEXT
    ,postal_code     TEXT
    ,region          TEXT
    ,product_id      TEXT       
    ,category        TEXT
    ,sub_category    TEXT
    ,product_name    TEXT
    ,sales           TEXT
    ,quantity        TEXT
    ,discount        TEXT
    ,profit          TEXT
);