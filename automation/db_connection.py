# ============================================================
# db_connection.py
# Purpose: Return a live PostgreSQL database connection
# Imported by raw.py, staging.py, and kpi.py
# ============================================================
import psycopg2
from config import DB_CONFIG

def get_connection():
    # Creates and returns a new connection using settings from config.py
    # Each module opens its own connection and closes it after use
    return psycopg2.connect(**DB_CONFIG)