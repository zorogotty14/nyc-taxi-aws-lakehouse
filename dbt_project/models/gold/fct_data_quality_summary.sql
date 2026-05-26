-- models/gold/fct_data_quality_summary.sql
SELECT
    DATE(_loaded_at)           AS check_date,
    COUNT(*)                   AS total_records,
    COUNT(pickup_at)           AS valid_pickups,
    COUNT(dropoff_at)          AS valid_dropoffs,
    ROUND(COUNT(pickup_zone) / COUNT(*) * 100, 1) AS zone_match_pct,
    ROUND(AVG(fare_amount), 2) AS avg_fare,
    SUM(CASE WHEN fare_amount < 0 THEN 1 ELSE 0 END) AS negative_fares,
    SUM(CASE WHEN duration_minutes < 1 THEN 1 ELSE 0 END) AS suspicious_trips
FROM {{ ref('int_taxi_trips_clean') }}
GROUP BY 1
ORDER BY 1 DESC