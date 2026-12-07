


-- Q1 · Main comparison: all 5 airports together
--      Compare cancel_pct and avg_dep_delay_min for normal vs storm.
SELECT
    CASE
        WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN '2_storm'
        WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN '3_aftermath'
        ELSE '1_normal'
    END                                                         AS period,
    COUNT(DISTINCT flight_date)                                 AS days,
    COUNT(*)                                                    AS flights,
    SUM(cancelled)                                              AS cancelled,
    ROUND(100.0 * SUM(cancelled) / COUNT(*), 1)                 AS cancel_pct,
    ROUND(100.0 * SUM(CASE WHEN cancelled = 0 AND dep_delay > 15 THEN 1 ELSE 0 END)
          / NULLIF(SUM(1 - cancelled), 0), 1)                   AS delayed_15_pct,
    ROUND(AVG(CASE WHEN cancelled = 0 THEN dep_delay END)::numeric, 1) AS avg_dep_delay_min
FROM distant_thunders.prep_flights
GROUP BY period
ORDER BY period;


-- Q2 · Per airport and period
SELECT
    origin,
    ROUND(100.0 * SUM(CASE WHEN flight_date NOT BETWEEN '2022-12-21' AND '2022-12-30' THEN cancelled END)
          / NULLIF(SUM(CASE WHEN flight_date NOT BETWEEN '2022-12-21' AND '2022-12-30' THEN 1 END), 0), 1) AS normal_pct,
    ROUND(100.0 * SUM(CASE WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN cancelled END)
          / NULLIF(SUM(CASE WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN 1 END), 0), 1)     AS storm_pct,
    ROUND(100.0 * SUM(CASE WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN cancelled END)
          / NULLIF(SUM(CASE WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN 1 END), 0), 1)     AS aftermath_pct
FROM distant_thunders.prep_flights
GROUP BY origin
ORDER BY storm_pct DESC;


-- Q3 · Daily cancellation rate per airport

SELECT
    flight_date,
    origin,
    COUNT(*)                                        AS flights,
    ROUND(100.0 * SUM(cancelled) / COUNT(*), 1)     AS cancel_pct
FROM distant_thunders.prep_flights
GROUP BY flight_date, origin
ORDER BY flight_date, origin;


-- Q4 · Why were flights cancelled, per period?

SELECT
    CASE
        WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN '2_storm'
        WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN '3_aftermath'
        ELSE '1_normal'
    END                                             AS period,
    CASE cancellation_code
        WHEN 'A' THEN 'Airline'
        WHEN 'B' THEN 'Weather'
        WHEN 'C' THEN 'Air traffic system'
        WHEN 'D' THEN 'Security'
    END                                             AS reason,
    COUNT(*)                                        AS cancelled_flights,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY
        CASE
            WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN '2_storm'
            WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN '3_aftermath'
            ELSE '1_normal'
        END), 1)                                    AS pct_of_period
FROM distant_thunders.prep_flights
WHERE cancelled = 1
GROUP BY period, reason
ORDER BY period, cancelled_flights DESC;


-- H4: Southwest (WN) vs all other airlines, per period
SELECT
    CASE WHEN airline = 'WN' THEN 'Southwest' ELSE 'Other airlines' END AS airline_group,
    CASE
        WHEN flight_date BETWEEN '2022-12-21' AND '2022-12-26' THEN '2_storm'
        WHEN flight_date BETWEEN '2022-12-27' AND '2022-12-30' THEN '3_aftermath'
        ELSE '1_normal'
    END                                             AS period,
    COUNT(*)                                        AS flights,
    ROUND(100.0 * SUM(cancelled) / COUNT(*), 1)     AS cancel_pct
FROM distant_thunders.prep_flights
GROUP BY airline_group, period
ORDER BY airline_group, period;
