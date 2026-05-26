-- models/gold/fct_trips_daily.sql
-- Gold layer: daily trip summary by borough.
-- Powers time-series dashboards and trend analysis.

{{ config(materialized='table') }}

SELECT
    DATE(pickup_at)                                         AS trip_date,
    pickup_borough,

    -- volume
    COUNT(*)                                                AS total_trips,
    SUM(passenger_count)                                    AS total_passengers,

    -- distance & time
    ROUND(SUM(trip_distance_miles), 2)                      AS total_distance_miles,
    ROUND(AVG(trip_distance_miles), 2)                      AS avg_distance_miles,
    ROUND(AVG(duration_minutes),    1)                      AS avg_duration_min,

    -- revenue
    ROUND(SUM(total_amount),  2)                            AS total_revenue,
    ROUND(AVG(fare_amount),   2)                            AS avg_fare,
    ROUND(AVG(tip_amount),    2)                            AS avg_tip,
    ROUND(
        SUM(tip_amount) / NULLIF(SUM(fare_amount), 0) * 100,
        1
    )                                                       AS overall_tip_pct,

    -- payment mix
    ROUND(
        COUNT_IF(payment_method = 'Credit card') / COUNT(*) * 100,
        1
    )                                                       AS credit_card_pct,

    -- speed proxy
    ROUND(AVG(mph_avg), 1)                                  AS avg_speed_mph

FROM {{ ref('int_taxi_trips_clean') }}
WHERE pickup_borough IS NOT NULL

GROUP BY 1, 2
ORDER BY 1 DESC, total_trips DESC
