# ============================================================
# raw.py
# Purpose: Truncate raw table and load fresh CSV data
# Called by pipeline_runner.py as first step in pipeline
# ============================================================
import pandas as pd
from config import RAW_FILE, COLUMN_MAPPING
from db_connection import get_connection

def load_raw():
    # pandas read_csv handles encoding detection automatically
    # Rename columns immediately using COLUMN_MAPPING to match PostgreSQL column names
    df = pd.read_csv(RAW_FILE, encoding_errors="replace", dtype=str)
    df = df.rename(columns=COLUMN_MAPPING)

    # Keep only columns that exist in COLUMN_MAPPING
    df = df[[col for col in COLUMN_MAPPING.values() if col in df.columns]]

    conn = get_connection()
    cur  = conn.cursor()

    # Truncate before loading to ensure raw table always reflects latest file
    # Raw layer is a full snapshot — no history required here
    cur.execute("TRUNCATE TABLE reporting_pipeline.raw.raw_superstore;")

    # Build INSERT statement dynamically from column list
    columns_str  = ", ".join(df.columns)
    placeholders = ", ".join(["%s"] * len(df.columns))
    insert_sql   = f"INSERT INTO reporting_pipeline.raw.raw_superstore ({columns_str}) VALUES ({placeholders})"

    # Convert dataframe to list of tuples for executemany
    # None replaces NaN so PostgreSQL receives proper nulls
    batch = [
        tuple(None if pd.isna(v) else v for v in row)
        for row in df.itertuples(index=False)
    ]

    cur.executemany(insert_sql, batch)
    conn.commit()

    cur.close()
    conn.close()

    print(f"raw.py | Done — {len(df)} rows loaded")