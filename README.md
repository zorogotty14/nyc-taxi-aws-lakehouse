# NYC Taxi Data Lakehouse

A production-grade cloud data lakehouse processing **6 million NYC taxi trips** using a modern data engineering stack. Built with dbt, Snowflake, AWS S3, and Terraform.

---

## Architecture

```
NYC TLC Public Dataset (Parquet)
        │
        ▼
  AWS S3 Bucket                    ← date-partitioned raw landing zone
  nyctrips-raw-dev/                   encrypted, versioned, Glacier lifecycle
  raw/taxi/year=2024/month=01/
        │
        │  Snowflake External Stage
        ▼
  BRONZE Schema                    ← raw VARIANT → typed columns (dbt view)
  stg_taxi_trips
        │
        │  dbt incremental model
        ▼
  SILVER Schema                    ← cleaned, validated, enriched (5.9M rows)
  int_taxi_trips_clean                zone lookup join, duration, tip %, speed
        │
        │  dbt table models
        ▼
  GOLD Schema                      ← analytics-ready aggregates
  ├── fct_trips_daily              ← revenue & trips by day + borough
  ├── fct_trips_by_zone            ← zone rankings + avg fare
  ├── fct_hourly_patterns          ← peak hour analysis
  ├── fct_payment_analysis         ← payment method trends
  └── fct_data_quality_summary     ← data quality monitoring
        │
        ▼
  Streamlit in Snowflake           ← interactive analytics dashboard
```
## Architecture

![Terraform](images/terraform.png)
![dbt Lineage](images/dbtmodellineage.png)
![Snowflake Schema](images/snowflake.png)
---



## Stack

| Layer | Tool | Purpose |
|-------|------|---------|
| Infrastructure | Terraform | S3 bucket + Snowflake DB/schemas as code |
| Cloud storage | AWS S3 | Raw parquet landing zone |
| Data warehouse | Snowflake | Compute + storage |
| Transformation | dbt Core | Bronze → Silver → Gold pipeline |
| Ingestion | Python | Download + upload raw parquet files |
| Dashboard | Streamlit in Snowflake | Interactive analytics |

---

## What it demonstrates

- **Medallion architecture** — bronze/silver/gold separation of concerns
- **Infrastructure as code** — all cloud resources provisioned by Terraform
- **Incremental loading** — silver model only processes new data on each run
- **Data quality** — 32 tests across all layers including custom singular tests
- **Real data issues** — handled invalid timestamps, duplicate surrogate keys, out-of-range values found in real NYC taxi data
- **Analytics engineering** — 5 gold models answering different business questions

---

## Project structure

```
lakehouse-project/
├── terraform/                   # Infrastructure as code
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars         # gitignored — add your own
│   └── modules/
│       ├── storage/             # AWS S3 bucket
│       └── warehouse/           # Snowflake DB + schemas
├── ingestion/
│   ├── upload_raw.py            # Download TLC parquet → upload to S3
│   ├── create_stage.sql         # Snowflake external stage setup
│   └── requirements.txt
├── dbt_project/
│   ├── models/
│   │   ├── bronze/              # stg_taxi_trips (view)
│   │   ├── silver/              # int_taxi_trips_clean (incremental)
│   │   └── gold/                # 5 analytics tables
│   ├── tests/                   # Custom singular tests
│   ├── macros/                  # generate_schema_name, safe_divide
│   ├── seeds/                   # taxi_zone_lookup.csv (265 NYC zones)
│   └── dbt_project.yml
├── streamlit/
│   └── app.py                   # Snowflake Streamlit dashboard
├── .env.example
├── Makefile
└── README.md
```

---

## Quick start

### Prerequisites

- Terraform ≥ 1.5
- Python 3.11+
- AWS CLI configured (`aws configure`)
- Snowflake account (free trial works)
- dbt-snowflake (`pip install dbt-snowflake`)

### 1. Configure credentials

```bash
cp .env.example .env
# Fill in AWS and Snowflake credentials
```

Create `terraform/terraform.tfvars`:
```hcl
aws_region          = "us-east-1"
project_name        = "nyctrips"
environment         = "dev"
snowflake_account   = "your_account"
snowflake_org       = "your_org"
snowflake_user      = "your_user"
snowflake_password  = "your_password"
snowflake_warehouse = "COMPUTE_WH"
```

Create `~/.dbt/profiles.yml`:
```yaml
lakehouse:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: your_org-your_account
      user: your_user
      password: your_password
      role: ACCOUNTADMIN
      database: NYCTRIPS_DEV
      warehouse: COMPUTE_WH
      schema: PUBLIC
      threads: 4
```

### 2. Provision infrastructure

```bash
cd terraform
terraform init
terraform apply
```

This creates:
- S3 bucket with encryption, versioning, Glacier lifecycle
- Snowflake database with BRONZE, SILVER, GOLD schemas
- Snowflake virtual warehouse (auto-suspend 60s)

### 3. Upload raw data

```bash
pip install -r ingestion/requirements.txt
python ingestion/upload_raw.py --year 2024 --month 1 --bucket nyctrips-raw-dev
python ingestion/upload_raw.py --year 2024 --month 2 --bucket nyctrips-raw-dev
```

### 4. Create Snowflake external stage

Run `ingestion/create_stage.sql` in a Snowflake worksheet with your AWS credentials.

### 5. Run dbt pipeline

```bash
cd dbt_project
dbt deps          # install dbt-utils
dbt seed          # load taxi zone lookup (265 NYC zones)
dbt run           # bronze → silver → gold
dbt test          # run all 32 tests
dbt docs generate # build documentation
```

### 6. Deploy dashboard

1. Go to Snowflake → Streamlit → + Streamlit App
2. Set Database: `NYCTRIPS_DEV`, Schema: `GOLD`
3. Paste contents of `streamlit/app.py`
4. Click Run

## Dashboard

Built with Streamlit in Snowflake on top of the gold layer.

### Summary metrics
![Summary metrics](images/summary-metrics.png)

### Daily revenue by borough
![Daily revenue by borough](images/daily-revenue.png)

### Top pickup zones
![Top pickup zones](images/top-pickup-zones.png)

### Peak hours by borough
![Peak hours by borough](images/peak-hours.png)

### Payment method trends
![Payment method trends](images/payment-trends.png)


---

## dbt models

| Layer | Model | Materialization | Rows | Description |
|-------|-------|----------------|------|-------------|
| Bronze | `stg_taxi_trips` | View | 5.9M | Raw VARIANT → typed columns |
| Silver | `int_taxi_trips_clean` | Incremental | ~5.5M | Validated, enriched, zone-joined |
| Gold | `fct_trips_daily` | Table | ~120 | Daily revenue by borough |
| Gold | `fct_trips_by_zone` | Table | ~260 | Zone rankings + avg fare |
| Gold | `fct_hourly_patterns` | Table | ~120 | Peak hour analysis |
| Gold | `fct_payment_analysis` | Table | ~240 | Payment method trends |
| Gold | `fct_data_quality_summary` | Table | ~60 | Data quality monitoring |

---

## Data quality

32 tests across all layers:
- `not_null` on all key columns
- `accepted_values` on payment type, vendor ID
- `accepted_range` on fares, distances, passenger count
- Custom test: no negative fares
- Custom test: dropoff after pickup

Run tests: `dbt test`

---

## Key findings from the data

- **Manhattan dominates** — accounts for ~70% of all trips and revenue
- **Credit card is king** — ~65% of trips paid by card vs cash
- **Peak hours** — 6-9pm weekday evenings are highest volume
- **Data quality** — ~2,500 trips had invalid timestamps in raw data (caught and filtered in silver)