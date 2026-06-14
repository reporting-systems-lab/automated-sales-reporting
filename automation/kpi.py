# ============================================================
# kpi.py
# Purpose: Execute KPI SQL refresh script
# Truncates and reloads all dimensions and fact table
# Called by pipeline_runner.py as third and final step in pipeline
# ============================================================
from config import SQL_KPI
from db_connection import get_connection

def load_kpi():
    # Read the KPI SQL refresh script from disk
    # Dimensional model rebuild logic lives entirely in SQL
    with open(SQL_KPI, "r", encoding="utf-8") as f:
        sql = f.read()

    conn = get_connection()
    cur  = conn.cursor()

    # Execute the full SQL script in one call
    cur.execute(sql)
    conn.commit()

    cur.close()
    conn.close()

    print("kpi.py | Done")