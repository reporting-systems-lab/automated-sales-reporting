-- ============================================================
-- 02_setup_staging.sql
-- Purpose: One-time setup of staging table
-- Run: Manually once on initial deployment
-- ============================================================
CREATE TABLE IF NOT EXISTS reporting_pipeline.staging.superstore (
     row_id          TEXT            NOT NULL
    ,order_id        TEXT            NOT NULL
    ,customer_id     TEXT            NOT NULL
    ,product_id      TEXT            NOT NULL
    ,order_date      DATE
    ,ship_date       DATE
    ,customer_name   TEXT
    ,segment         TEXT
    ,country         TEXT
    ,city            TEXT
    ,state           TEXT
    ,postal_code     TEXT
    ,region          TEXT
    ,ship_mode       TEXT
    ,category        TEXT
    ,sub_category    TEXT
    ,product_name    TEXT
    ,sales           NUMERIC(12,2)
    ,quantity        INTEGER
    ,discount        NUMERIC(12,2)
    ,profit          NUMERIC(12,2)
);