-- models/silver/int_taxi_trips_clean.sql
-- Silver layer: validated, enriched, and cleaned taxi trips.
-- Incremental: only processes new rows since the last run.

{{
  config(
    materialized     = 'incremental',
    unique_key       = 'trip_id',
    on_schema_change = 'sync_all_columns'
  )
}}

WITH source AS (

    SELECT * FROM {{ ref('stg_taxi_trips') }}

    {% if is_incremental() %}
      -- Only process rows loaded since the last dbt run
      WHERE _loaded_at > (SELECT MAX(_loaded_at) FROM {{ this }})
    {% endif %}

),

zones AS (

    SELECT
        location_id,
        zone,
        borough,
        service_zone
    FROM {{ ref('taxi_zone_lookup') }}

),

cleaned AS (

    SELECT
        s.trip_id,
        s.vendor_id,

        -- timestamps
        s.pickup_at,
        s.dropoff_at,
        DATEDIFF('minute', s.pickup_at, s.dropoff_at)     AS duration_minutes,

        -- trip details
        s.passenger_count,
        s.trip_distance_miles,
        s.rate_code_id,

        -- pickup location
        s.pickup_location_id,
        pu.zone                                            AS pickup_zone,
        pu.borough                                         AS pickup_borough,
        pu.service_zone                                    AS pickup_service_zone,

        -- dropoff location
        s.dropoff_location_id,
        do.zone                                            AS dropoff_zone,
        do.borough                                         AS dropoff_borough,
        do.service_zone                                    AS dropoff_service_zone,

        -- payment
        s.payment_type,
        CASE s.payment_type
            WHEN 1 THEN 'Credit card'
            WHEN 2 THEN 'Cash'
            WHEN 3 THEN 'No charge'
            WHEN 4 THEN 'Dispute'
            ELSE        'Unknown'
        END                                                AS payment_method,

        -- fares (rounded to cents)
        ROUND(s.fare_amount_raw,            2)             AS fare_amount,
        ROUND(s.extra_raw,                  2)             AS extra,
        ROUND(s.mta_tax_raw,                2)             AS mta_tax,
        ROUND(s.tip_amount_raw,             2)             AS tip_amount,
        ROUND(s.tolls_amount_raw,           2)             AS tolls_amount,
        ROUND(s.improvement_surcharge_raw,  2)             AS improvement_surcharge,
        ROUND(s.congestion_surcharge_raw,   2)             AS congestion_surcharge,
        ROUND(s.total_amount_raw,           2)             AS total_amount,

        -- derived
        ROUND(
            s.tip_amount_raw / NULLIF(s.fare_amount_raw, 0) * 100,
            2
        )                                                  AS tip_pct,

        ROUND(
            s.trip_distance_miles / NULLIF(
                DATEDIFF('minute', s.pickup_at, s.dropoff_at), 0
            ), 2
        )                                                  AS mph_avg,

        s._loaded_at

    FROM source s
    LEFT JOIN zones pu ON s.pickup_location_id  = pu.location_id
    LEFT JOIN zones do ON s.dropoff_location_id = do.location_id

    -- Data quality filters
    WHERE
        s.trip_id              IS NOT NULL
        AND s.pickup_at        IS NOT NULL
        AND s.dropoff_at       IS NOT NULL
        AND s.dropoff_at       >  s.pickup_at
        AND s.trip_distance_miles BETWEEN 0.1  AND 200
        AND s.total_amount_raw    BETWEEN 0.01 AND 1000
        AND s.passenger_count     BETWEEN 1    AND 8
        AND s.fare_amount_raw     >= 0
        -- exclude future timestamps
        AND s.pickup_at        < CURRENT_TIMESTAMP()

)

SELECT * FROM cleaned
