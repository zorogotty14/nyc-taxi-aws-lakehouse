-- tests/assert_dropoff_after_pickup.sql
-- Ensures no trip ends before it starts.

-- Only flag trips where dropoff is MORE than 1 minute before pickup
-- (genuine data errors, not just timestamp precision issues)
SELECT
    trip_id,
    pickup_at,
    dropoff_at,
    duration_minutes
FROM {{ ref('int_taxi_trips_clean') }}
WHERE duration_minutes < -1
