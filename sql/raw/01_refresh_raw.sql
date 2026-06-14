-- ============================================================
-- 01_refresh_raw.sql
-- Purpose: Truncate raw table before Python loads fresh CSV
-- Run: Every scheduled pipeline execution
-- ============================================================
TRUNCATE TABLE reporting_pipeline.raw.raw_superstore;