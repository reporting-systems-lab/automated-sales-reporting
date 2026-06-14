# System Architecture

## Pipeline Flow

```
OneDrive Folder (CSV drop zone)
          ↓
pipeline_runner.py (entry point)
          ↓
raw.py → PostgreSQL raw schema
          ↓
staging.py → PostgreSQL staging schema
          ↓
kpi.py → PostgreSQL kpi schema
          ↓
Power BI Desktop (connects to kpi schema only)
          ↓
Sales Performance Dashboard
```

## Layer Responsibilities

| Layer | Purpose | Refresh Pattern |
|---|---|---|
| Raw | Exact source mirror, all TEXT, no transformation | Truncate + reload |
| Staging | Typed, cleaned, standardized | Truncate + reload |
| KPI | Dimensional model, reporting-ready | Truncate + reload |


## Dimensional Model

![Dimensional Model](../screenshots/dimensional_model.png)

| Table | Type | Description |
|---|---|---|
| `dim_customer` | Dimension | Unique customers with segment |
| `dim_product` | Dimension | Unique products with category hierarchy |
| `dim_geography` | Dimension | Unique locations — city, state, region, country |
| `dim_ship_mode` | Junk Dimension | Low cardinality shipping method flags |
| `dim_date` | Date Dimension | Full date spine with calendar attributes |
| `dim_order_date` | Role-playing View | Order date perspective on dim_date |
| `dim_ship_date` | Role-playing View | Ship date perspective on dim_date |
| `fact_sales` | Fact Table | One row per order line — grain is order line item |


## Scheduling

Windows Task Scheduler → triggers `pipeline_runner.py` → full pipeline runs unattended


## Security

- Database credentials stored in `.env` — gitignored
- OneDrive file path stored in `.env` — gitignored
- No sensitive data committed to repository
- Source data files gitignored