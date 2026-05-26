-- create_stage.sql
-- Run this once in Snowflake after Terraform provisions the database.
-- Replace the credential values with your actual AWS keys,
-- or use Snowflake Storage Integration for production.

USE DATABASE LAKEHOUSE_DEV;
USE SCHEMA BRONZE;

CREATE OR REPLACE FILE FORMAT parquet_format
  TYPE = PARQUET
  SNAPPY_COMPRESSION = TRUE;

CREATE OR REPLACE STAGE raw_taxi_stage
  URL            = 's3://lakehouse-raw-dev/raw/taxi/'
  CREDENTIALS    = (
    AWS_KEY_ID     = '<YOUR_AWS_ACCESS_KEY_ID>'
    AWS_SECRET_KEY = '<YOUR_AWS_SECRET_ACCESS_KEY>'
  )
  FILE_FORMAT    = parquet_format;

-- Verify files are visible through the stage
LIST @raw_taxi_stage;

-- Create the raw external table that dbt will read from
CREATE OR REPLACE TABLE raw_taxi_trips_ext (
  data VARIANT
) AS
SELECT $1
FROM @raw_taxi_stage
(FILE_FORMAT => parquet_format);

-- Quick sanity check
SELECT COUNT(*) FROM raw_taxi_trips_ext;
SELECT data:VendorID, data:tpep_pickup_datetime, data:total_amount
FROM raw_taxi_trips_ext
LIMIT 5;
