-- models/gold/fct_hourly_patterns.sql
-- Shows peak hours by borough — classic business question
SELECT
    HOUR(pickup_at)        AS pickup_hour,
    pickup_borough,
    COUNT(*)               AS total_trips,
    ROUND(AVG(fare_amount), 2) AS avg_fare,
    ROUND(AVG(tip_pct), 1) AS avg_tip_pct
FROM {{ ref('int_taxi_trips_clean') }}
GROUP BY 1, 2
ORDER BY 1, total_trips DESC