{{ config(materialized='view') }}

SELECT
    md5(
        coalesce(data:VendorID::string, '') ||
        coalesce(data:tpep_pickup_datetime::string, '') ||
        coalesce(data:tpep_dropoff_datetime::string, '') ||
        coalesce(data:trip_distance::string, '') ||
        coalesce(data:PULocationID::string, '') ||
        coalesce(data:DOLocationID::string, '')
    )                                               AS trip_id,

    data:VendorID::integer                          AS vendor_id,
    TRY_CAST(data:tpep_pickup_datetime::string AS TIMESTAMP_NTZ)    AS pickup_at,
    TRY_CAST(data:tpep_dropoff_datetime::string AS TIMESTAMP_NTZ)   AS dropoff_at,
    data:passenger_count::integer                   AS passenger_count,
    data:trip_distance::float                       AS trip_distance_miles,
    data:PULocationID::integer                      AS pickup_location_id,
    data:DOLocationID::integer                      AS dropoff_location_id,
    data:RatecodeID::integer                        AS rate_code_id,
    data:store_and_fwd_flag::string                 AS store_and_fwd_flag,
    data:payment_type::integer                      AS payment_type,
    data:fare_amount::float                         AS fare_amount_raw,
    data:extra::float                               AS extra_raw,
    data:mta_tax::float                             AS mta_tax_raw,
    data:tip_amount::float                          AS tip_amount_raw,
    data:tolls_amount::float                        AS tolls_amount_raw,
    data:improvement_surcharge::float               AS improvement_surcharge_raw,
    data:total_amount::float                        AS total_amount_raw,
    data:congestion_surcharge::float                AS congestion_surcharge_raw,
    current_timestamp()                             AS _loaded_at

FROM {{ source('bronze', 'raw_taxi_trips_ext') }}
WHERE data IS NOT NULL