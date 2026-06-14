# ============================================================
# config.py
# Purpose: Assemble all configuration from .env and config.json
# All other files import from here — never read .env directly
# ============================================================
import os
import json
from dotenv import load_dotenv

# Load .env file into environment variables
# .env is gitignored — secrets never reach GitHub
load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), ".env"))

# Project root directory — two levels up from this file
# Used to build absolute paths to SQL scripts
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Load non-sensitive settings from config.json
_config_path = os.path.join(os.path.dirname(__file__), "config.json")
with open(_config_path, "r") as f:
    _cfg = json.load(f)

# Database connection settings
# Credentials come from .env — never hardcoded here
DB_CONFIG = {
     "host":     os.getenv("DB_HOST", "localhost")
    ,"port":     int(os.getenv("DB_PORT", 5432))
    ,"database": os.getenv("DB_NAME")
    ,"user":     os.getenv("DB_USER")
    ,"password": os.getenv("DB_PASSWORD")
}

# Full path to source CSV file
# RAW_FOLDER_PATH comes from .env to avoid exposing OneDrive path on GitHub
RAW_FILE = os.path.join(
     os.getenv("RAW_FOLDER_PATH")
    ,_cfg["raw_file_name"]
)

# Absolute paths to SQL refresh scripts
# Built from project root so they work regardless of where Python is called from
SQL_STAGING = os.path.join(BASE_DIR, _cfg["sql_staging_refresh"])
SQL_KPI     = os.path.join(BASE_DIR, _cfg["sql_kpi_refresh"])

# Maps CSV column headers (source) to PostgreSQL column names (target)
# Required because source headers use spaces and mixed case
# e.g. "Row ID" in CSV must map to "row_id" in PostgreSQL
COLUMN_MAPPING = {
     "Row ID":        "row_id"
    ,"Order ID":      "order_id"
    ,"Order Date":    "order_date"
    ,"Ship Date":     "ship_date"
    ,"Ship Mode":     "ship_mode"
    ,"Customer ID":   "customer_id"
    ,"Customer Name": "customer_name"
    ,"Segment":       "segment"
    ,"Country":       "country"
    ,"City":          "city"
    ,"State":         "state"
    ,"Postal Code":   "postal_code"
    ,"Region":        "region"
    ,"Product ID":    "product_id"
    ,"Category":      "category"
    ,"Sub-Category":  "sub_category"
    ,"Product Name":  "product_name"
    ,"Sales":         "sales"
    ,"Quantity":      "quantity"
    ,"Discount":      "discount"
    ,"Profit":        "profit"
}