WITH hourly_data AS (
    SELECT * 
    FROM {{ref('staging_weather_hourly')}}
),
airports AS (
    SELECT faa, tz
    FROM {{ref('prep_airports')}}
),
add_local_time AS (
    SELECT h.*
        , h.timestamp + a.tz::FLOAT * INTERVAL '1 hour' AS local_timestamp  -- UTC + airport offset = local time
    FROM hourly_data h
    LEFT JOIN airports a
        ON h.airport_code = a.faa
),
add_features AS (
    SELECT *
        , timestamp::DATE AS date                     -- only date (year-month-day) as DATE
        , timestamp::TIME AS time                     -- only time (hours:minutes:seconds) as TIME
        , TO_CHAR(timestamp, 'HH24:MI') AS hour       -- time (hours:minutes) as TEXT
        , TO_CHAR(timestamp, 'FMmonth') AS month_name -- month name as TEXT
        , TO_CHAR(timestamp, 'FMday') AS weekday      -- weekday name as TEXT
        , DATE_PART('day', timestamp) AS date_day
        , DATE_PART('month', timestamp) AS date_month
        , DATE_PART('year', timestamp) AS date_year
        , DATE_PART('week', timestamp) AS cw
        , local_timestamp::DATE AS local_date               -- local date, to join with flight_date
        , TO_CHAR(local_timestamp, 'HH24:MI') AS local_hour -- local hour as TEXT
    FROM add_local_time
),
add_more_features AS (
    SELECT *
        , (CASE 
            WHEN time BETWEEN '00:00:00' AND '05:59:00' THEN 'night'
            WHEN time BETWEEN '06:00:00' AND '18:00:00' THEN 'day'
            WHEN time BETWEEN '18:00:00' AND '23:59:00' THEN 'evening'
        END) AS day_part
    FROM add_features
)
SELECT *
FROM add_more_features