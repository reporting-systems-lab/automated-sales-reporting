# ============================================================
# staging.py
# Purpose: Execute staging SQL refresh script
# Truncates staging table and reloads with cleaned typed data from raw
# Called by pipeline_runner.py as second step in pipeline
# ============================================================
from config import SQL_STAGING
from db_connection import get_connection

def load_staging():
    # Read the staging SQL refresh script from disk
    # All transformation logic lives in SQL — Python only executes it
    with open(SQL_STAGING, "r", encoding="utf-8") as f:
        sql = f.read()

    conn = get_connection()
    cur  = conn.cursor()

    # Execute the full SQL script in one call
    cur.execute(sql)
    conn.commit()

    cur.close()
    conn.close()

    print("staging.py | Done")