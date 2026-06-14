# ============================================================
# pipeline_runner.py
# Purpose: Orchestrate full pipeline execution in correct sequence
# This is the only file you run directly
# Schedule this file via Windows Task Scheduler
# ============================================================

# Import one function from each module
# Each module handles exactly one layer of the pipeline
from raw     import load_raw
from staging import load_staging
from kpi     import load_kpi

print("Pipeline starting...")

# Step 1: Truncate raw table and load fresh CSV
# Python handles ingestion — SQL handles everything else
load_raw()

# Step 2: Truncate staging and reload with cleaned typed data from raw
load_staging()

# Step 3: Truncate and reload all dimensions and fact table from staging
load_kpi()

print("Pipeline complete.")