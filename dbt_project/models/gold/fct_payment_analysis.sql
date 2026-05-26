-- models/gold/fct_payment_analysis.sql
-- Shows payment trends — useful for business decisions
SELECT
    DATE(pickup_at)        AS trip_date,
    payment_method,
    COUNT(*)               AS total_trips,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(tip_pct), 1) AS avg_tip_pct
FROM {{ ref('int_taxi_trips_clean') }}
GROUP BY 1, 2
ORDER BY 1 DESC, total_trips DESC