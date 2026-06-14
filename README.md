# Automated Sales Reporting Pipeline

**Built by [Reporting Systems Lab](https://github.com/reporting-systems-lab)**

---

## Business Problem

A mid-size retail business runs weekly sales performance reports manually. A staff member exports data from the source system, pastes it into Excel, applies manual formulas, and emails a PDF to management. This process takes 3–4 hours every week, produces inconsistent results, and breaks entirely when the responsible person is unavailable.

---

## Why This Matters

Manual reporting creates three compounding problems:

- **Delay** - decisions are made on data that is days old
- **Inconsistency** - results change depending on who ran the report and how
- **Fragility** - one person leaving or being absent stops reporting entirely

These are not Excel problems. They are systems problems. The solution is not a better spreadsheet - it is an automated pipeline that removes human dependency from the reporting process entirely.

---

## Current Manual Process

```
Source system export → Excel paste → Manual formulas → PDF email → Management
```

Time required: 3–4 hours per week
Risk: Single point of failure, inconsistent results, no audit trail

---

## Automated Solution

```
CSV file dropped into OneDrive folder
              ↓
Python pipeline detects and ingests file
              ↓
PostgreSQL raw schema (exact source mirror)
              ↓
PostgreSQL staging schema (cleaned and typed)
              ↓
PostgreSQL KPI schema (dimensional model)
              ↓
Power BI report refreshes automatically
              ↓
Management views live dashboard
```

Time required: zero human effort after initial setup
Scheduled: runs automatically via Windows Task Scheduler

---

## Architecture

```
automated-sales-reporting/
├── data/
│   └── raw/                        # Source CSV landing zone (gitignored)
├── sql/
│   ├── raw/
│   │   ├── 01_setup_raw.sql        # One-time table creation
│   │   └── 01_refresh_raw.sql      # Truncate before each load
│   ├── staging/
│   │   ├── 02_setup_staging.sql    # One-time table creation
│   │   └── 02_refresh_staging.sql  # Truncate and reload with typed data
│   └── kpi/
│       ├── 03_setup_kpi.sql        # One-time dimensional model creation
│       └── 03_refresh_kpi.sql      # Truncate and reload dimensions and fact
├── automation/
│   ├── config.py                   # Assembles config from .env and config.json
│   ├── config.json                 # Non-sensitive settings
│   ├── .env.example                # Required environment variables (no values)
│   ├── db_connection.py            # PostgreSQL connection handler
│   ├── raw.py                      # CSV ingestion into raw schema
│   ├── staging.py                  # Staging SQL execution
│   ├── kpi.py                      # KPI SQL execution
│   └── pipeline_runner.py          # Main orchestrator — entry point
├── dashboard/
│   └── sales_report.pbix           # Power BI report file
├── screenshots/                    # Dashboard screenshots
└── architecture/
    └── ARCHITECTURE.md             # System architecture detail
```

---

## Data Source

**Dataset:** Superstore Sales Dataset  
**Format:** CSV  
**Volume:** 9,994 rows, 21 columns  
**Period:** January 2014 — December 2017  
**Fields:** Orders, customers, products, geography, shipping, financials

---

## Ingestion Flow

Python reads the source CSV from an OneDrive folder using `pandas.read_csv`.

Column names are explicitly mapped from source headers (`Row ID`, `Order ID`) to PostgreSQL snake case equivalents (`row_id`, `order_id`) via a configuration dictionary. This decouples the pipeline from source system naming conventions.

The raw table is truncated before every load. The raw layer stores all data as TEXT with no transformations — data quality issues surface here rather than being masked.

---

## Transformation Logic

**Raw → Staging**

- All TEXT columns cast to correct data types
- Dates parsed using `TO_DATE` with explicit `YYYY-MM-DD` format
- Numeric columns cast to `NUMERIC(12,2)`
- `TRIM` applied to all text fields to remove whitespace
- Rows missing critical fields (`order_id`, `order_date`, `sales`) excluded

**Staging → KPI**

A full dimensional model is built on every refresh:

| Table | Type | Grain |
|---|---|---|
| `dim_customer` | Dimension | One row per unique customer |
| `dim_product` | Dimension | One row per unique product |
| `dim_geography` | Dimension | One row per unique location |
| `dim_ship_mode` | Junk Dimension | One row per shipping method |
| `dim_date` | Date Dimension | One row per calendar date |
| `dim_order_date` | Role-playing view | Order date perspective |
| `dim_ship_date` | Role-playing view | Ship date perspective |
| `fact_sales` | Fact Table | One row per order line item |

Surrogate keys are generated using `ROW_NUMBER() OVER (ORDER BY natural_key)::INT` — deterministic and stable across full reloads without requiring MERGE complexity.

Unknown members (`-1`) are inserted into every dimension before data load to handle unmatched foreign keys gracefully via `COALESCE`.

---

## Automation Logic

The pipeline is orchestrated by `pipeline_runner.py` which imports four modules and calls them in sequence:

```python
load_raw()      # Truncate raw table, ingest CSV
load_staging()  # Execute staging SQL refresh script
load_kpi()      # Execute KPI SQL refresh script
```

Each module handles exactly one layer. SQL handles all transformation logic — Python handles only file ingestion and script execution.

Secrets (database credentials, file paths) are stored in `.env` which is gitignored. Non-sensitive configuration lives in `config.json`. The pipeline is scheduled via Windows Task Scheduler to run automatically on a defined cadence.

---

## Dashboard and Reporting Layer

Power BI Desktop connects to the KPI schema only — never to raw or staging.

The report is a single-page sales performance dashboard telling a top-to-bottom story:

1. **KPI Cards** — Sales, Orders, Profit, Margin, Avg Order Value with YoY comparison
2. **Monthly Trend** — Sales and order volume trend across the selected year
3. **Sales Distribution** — Regional and category breakdown
4. **Performance Analysis** — Profit margin by subcategory with conditional formatting, Top 10 customers
5. **Detail View** — Subcategory level data table

All DAX measures are defined in a disconnected `AllMeasures` table. Time intelligence uses marked date tables. Design follows Stephen Few's dashboard principles — one consistent color, no chartjunk, no redundant labels.

---

## Business Outcome

| Before | After |
|---|---|
| 3–4 hours manual effort weekly | Zero human effort after setup |
| Inconsistent results | Single source of truth |
| Report delayed by human availability | Available on schedule automatically |
| One person dependency | Any stakeholder accesses live dashboard |

---

## Tech Stack

| Component | Technology |
|---|---|
| Database | PostgreSQL (local) |
| Ingestion | Python, pandas |
| Transformation | SQL |
| Scheduling | Windows Task Scheduler |
| Reporting | Power BI Desktop |
| Version Control | Git, GitHub |
| Editor | VS Code |

---

## Data Quality Observations

- Source data contains `product_id` values mapped to multiple product names indicating upstream data quality issues. Dimension join resolved by including `product_name` as a composite key alongside `product_id`.
- CSV encoding varies — handled via `pandas` `encoding_errors="replace"` to prevent pipeline failure on non-UTF-8 characters.
- `postal_code` contains nulls for some records — handled gracefully with nullable column definition and `COALESCE` in geography join.
- All data quality issues are surfaced in the raw layer and resolved in staging — never masked at source.

---

## SCD Implementation

All dimensions implement **SCD Type 1** — attribute changes overwrite existing values. No historical tracking is maintained in this version.

Full truncate and reload is safe because surrogate keys are generated deterministically via `ROW_NUMBER()` — the same natural key always produces the same surrogate key regardless of how many times the pipeline runs.

**Future improvement:** SCD Type 2 implementation for product and customer dimensions where historical attribute changes carry analytical value.

---

## Future Improvements

- SCD Type 2 for customer segment and product subcategory tracking
- Pipeline logging with structured log file and email alerting on failure
- Incremental fact table loading for large dataset support
- Power BI Service publishing for scheduled cloud refresh
- Additional datasets — recruitment, operations, multi-source integration

---

## Setup Instructions

**Prerequisites:**
- PostgreSQL installed locally
- Python 3.x installed
- Power BI Desktop installed
- Git installed

**1. Clone the repository**
```bash
git clone https://github.com/reporting-systems-lab/automated-sales-reporting.git
cd automated-sales-reporting
```

**2. Install Python dependencies**
```bash
pip install -r requirements.txt
```

**3. Configure environment**
```bash
cp automation/.env.example automation/.env
# Edit .env with your PostgreSQL credentials and file path
```

**4. Run setup scripts in DBeaver**
```
sql/raw/01_setup_raw.sql
sql/staging/02_setup_staging.sql
sql/kpi/03_setup_kpi.sql
```

**5. Place source CSV in data/raw/**

**6. Run the pipeline**
```bash
cd automation
python pipeline_runner.py
```

**7. Open dashboard**

Open `dashboard/sales_report.pbix` in Power BI Desktop.

---

*Built by Reporting Systems Lab — Analytics automation consulting.*