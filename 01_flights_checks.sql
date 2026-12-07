

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'distant_thunders';

SELECT * FROM public.airports LIMIT 5;

-- A4 · Our 5 airports are in it? Expect 5 rows.
SELECT *
FROM public.airports
WHERE faa IN ('DEN', 'ORD', 'MDW', 'BUF', 'PHX');


SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'distant_thunders'
ORDER BY table_name;

-- Rows, dates and airports
SELECT origin,
       COUNT(*)          AS flights,
       MIN(flight_date)  AS first_day,
       MAX(flight_date)  AS last_day
FROM distant_thunders.flights
GROUP BY origin
ORDER BY flights DESC;


-- Column types
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'distant_thunders'
  AND table_name   = 'flights'
ORDER BY ordinal_position;


-- No airports outside our list
SELECT DISTINCT origin
FROM distant_thunders.flights
WHERE origin NOT IN ('DEN', 'ORD', 'MDW', 'BUF', 'PHX');

-- No dates outside December 2022
SELECT COUNT(*) AS wrong_dates
FROM distant_thunders.flights
WHERE flight_date NOT BETWEEN '2022-12-01' AND '2022-12-31';


-- cancelled and diverted are only 0 or 1
SELECT COUNT(*) AS wrong_flags
FROM distant_thunders.flights
WHERE cancelled NOT IN (0, 1) OR diverted NOT IN (0, 1);

-- Every cancelled flight has a cancellation reason
SELECT COUNT(*) AS cancelled_without_code
FROM distant_thunders.flights
WHERE cancelled = 1 AND cancellation_code IS NULL;

-- Duplicates: the same flight twice on the same day
SELECT flight_date, airline, flight_number, origin, COUNT(*)
FROM distant_thunders.flights
GROUP BY flight_date, airline, flight_number, origin
HAVING COUNT(*) > 1;


-- ---------------------------------------------------------------------
-- FIRST LOOK AT THE STORM
-- ---------------------------------------------------------------------

-- Cancellations per day (all 5 airports)
-- Expect low % until ~20 Dec, a big jump 21–26 Dec, still high until ~29 Dec
SELECT flight_date,
       COUNT(*)                                     AS flights,
       SUM(cancelled)                               AS cancelled,
       ROUND(100.0 * SUM(cancelled) / COUNT(*), 1)  AS cancel_pct
FROM distant_thunders.flights
GROUP BY flight_date
ORDER BY flight_date;

-- Cancellation rate per airport and period
-- normal = 1–20 & 31 Dec · storm = 21–26 Dec · aftermath = 27–30 Dec
-- Expect: storm >> normal at DEN/ORD/MDW/BUF; PHX (control) stays low
SELECT origin,
       CASE
           WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN '2_storm'
           WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN '3_aftermath'
           ELSE '1_normal'
       END                                          AS period,
       COUNT(*)                                     AS flights,
       ROUND(100.0 * SUM(cancelled) / COUNT(*), 1)  AS cancel_pct,
       ROUND(AVG(dep_delay)::numeric, 1)            AS avg_dep_delay_min
FROM distant_thunders.flights
GROUP BY origin, period
ORDER BY origin, period;

-- Why were flights cancelled? (A = airline, B = weather, C = air traffic, D = security)
SELECT cancellation_code,
       CASE cancellation_code
           WHEN 'A' THEN 'Airline'
           WHEN 'B' THEN 'Weather'
           WHEN 'C' THEN 'Air traffic system'
           WHEN 'D' THEN 'Security'
       END        AS reason,
       COUNT(*)   AS cancelled_flights
FROM distant_thunders.flights
WHERE cancelled = 1
GROUP BY cancellation_code
ORDER BY cancelled_flights DESC;
