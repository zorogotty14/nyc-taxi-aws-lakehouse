-- tests/assert_no_negative_fares.sql
-- Singular test: returns rows that violate the assertion.
-- dbt expects 0 rows returned = test passes.

SELECT
    trip_id,
    fare_amount,
    tip_amount,
    total_amount,
    pickup_at
FROM {{ ref('int_taxi_trips_clean') }}
WHERE
    fare_amount  < 0
    OR tip_amount  < 0
    OR total_amount < 0
