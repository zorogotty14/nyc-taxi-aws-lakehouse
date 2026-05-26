import streamlit as st
import pandas as pd
from snowflake.snowpark.context import get_active_session

session = get_active_session()

st.title("🚕 NYC Taxi Analytics Dashboard")

# ── Date filter ───────────────────────────────────────────────
st.sidebar.header("Filters")

months = session.sql("""
    SELECT DISTINCT DATE_TRUNC('month', trip_date) AS month
    FROM NYCTRIPS_DEV.GOLD.fct_trips_daily
    ORDER BY month
""").to_pandas()

month_options = months['MONTH'].tolist()
selected_months = st.sidebar.multiselect(
    "Select months",
    options=month_options,
    default=month_options,
    format_func=lambda x: x.strftime('%B %Y')
)

if not selected_months:
    st.warning("Please select at least one month.")
    st.stop()

min_date = min(selected_months)
max_date = max(selected_months)

# ── Summary metrics ───────────────────────────────────────────
metrics = session.sql(f"""
    SELECT
        SUM(total_trips)                    AS total_trips,
        ROUND(SUM(total_revenue), 2)        AS total_revenue,
        ROUND(AVG(avg_fare), 2)             AS avg_fare,
        ROUND(AVG(overall_tip_pct), 1)      AS avg_tip_pct
    FROM NYCTRIPS_DEV.GOLD.fct_trips_daily
    WHERE trip_date BETWEEN '{min_date}' AND '{max_date}'
""").to_pandas()

col1, col2, col3, col4 = st.columns(4)
col1.metric("Total Trips",   f"{int(metrics['TOTAL_TRIPS'][0]):,}")
col2.metric("Total Revenue", f"${metrics['TOTAL_REVENUE'][0]:,}")
col3.metric("Avg Fare",      f"${metrics['AVG_FARE'][0]}")
col4.metric("Avg Tip %",     f"{metrics['AVG_TIP_PCT'][0]}%")

st.divider()

# ── Daily revenue ─────────────────────────────────────────────
st.subheader("Daily Revenue by Borough")
daily = session.sql(f"""
    SELECT trip_date, pickup_borough, total_revenue, total_trips
    FROM NYCTRIPS_DEV.GOLD.fct_trips_daily
    WHERE trip_date >= '2024-01-01'
    AND trip_date < '2025-01-01'
    AND trip_date BETWEEN '{min_date}' AND '{max_date}'
    ORDER BY trip_date
""").to_pandas()

boroughs = daily['PICKUP_BOROUGH'].unique().tolist()
selected_boroughs = st.multiselect("Filter borough", boroughs, default=boroughs)
filtered = daily[daily['PICKUP_BOROUGH'].isin(selected_boroughs)]
st.line_chart(filtered, x='TRIP_DATE', y='TOTAL_REVENUE', color='PICKUP_BOROUGH')

st.divider()

# ── Top zones ─────────────────────────────────────────────────
st.subheader("Top 20 Pickup Zones")
zones = session.sql("""
    SELECT pickup_zone, pickup_borough, total_pickups, avg_fare, avg_tip_pct, rank_overall
    FROM NYCTRIPS_DEV.GOLD.fct_trips_by_zone
    ORDER BY total_pickups DESC
    LIMIT 20
""").to_pandas()
st.dataframe(zones, use_container_width=True)

st.divider()

# ── Peak hours ────────────────────────────────────────────────
st.subheader("Peak Hours by Borough")
hourly = session.sql("""
    SELECT pickup_hour, pickup_borough, total_trips
    FROM NYCTRIPS_DEV.GOLD.fct_hourly_patterns
    ORDER BY pickup_hour
""").to_pandas()
st.bar_chart(hourly, x='PICKUP_HOUR', y='TOTAL_TRIPS', color='PICKUP_BOROUGH')

st.divider()

# ── Payment trends ────────────────────────────────────────────
st.subheader("Payment Method Trends")
payments = session.sql(f"""
    SELECT trip_date, payment_method, total_trips
    FROM NYCTRIPS_DEV.GOLD.fct_payment_analysis
    WHERE trip_date >= '2024-01-01'
    AND trip_date < '2025-01-01'
    AND trip_date BETWEEN '{min_date}' AND '{max_date}'
    ORDER BY trip_date
""").to_pandas()
st.line_chart(payments, x='TRIP_DATE', y='TOTAL_TRIPS', color='PAYMENT_METHOD')

st.divider()
