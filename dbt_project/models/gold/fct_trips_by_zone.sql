-- models/gold/fct_trips_by_zone.sql
-- Gold layer: pickup zone performance summary.
-- Powers zone-level heatmaps and revenue rankings.

{{ config(materialized='table') }}

SELECT
    pickup_zone,
    pickup_borough,
    pickup_service_zone,

    -- volume
    COUNT(*)                                                        AS total_pickups,
    SUM(passenger_count)                                            AS total_passengers,

    -- revenue
    ROUND(SUM(total_amount),  2)                                    AS total_revenue,
    ROUND(AVG(fare_amount),   2)                                    AS avg_fare,
    ROUND(AVG(tip_amount),    2)                                    AS avg_tip,
    ROUND(
        AVG(tip_amount / NULLIF(fare_amount, 0)) * 100,
        1
    )                                                               AS avg_tip_pct,

    -- trip characteristics
    ROUND(AVG(trip_distance_miles), 2)                              AS avg_distance_miles,
    ROUND(AVG(duration_minutes),    1)                              AS avg_duration_min,

    -- ranking within borough (1 = busiest zone in that borough)
    RANK() OVER (
        PARTITION BY pickup_borough
        ORDER BY COUNT(*) DESC
    )                                                               AS rank_in_borough,

    -- ranking across all zones
    RANK() OVER (
        ORDER BY COUNT(*) DESC
    )                                                               AS rank_overall

FROM {{ ref('int_taxi_trips_clean') }}
WHERE pickup_zone IS NOT NULL

GROUP BY 1, 2, 3
ORDER BY total_pickups DESC
