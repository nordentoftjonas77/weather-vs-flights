WITH airports_regions_join AS (
    SELECT * 
    FROM {{source('flights_data', 'airports')}}
    LEFT JOIN {{source('public_data', 'regions')}}
    USING (country)
)
SELECT * FROM airports_regions_join
