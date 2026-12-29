-- Question: what was each city's average PM2.5 on each day?
-- Replace each ____ and save. Then run:  make sql f=1
-- Columns you can use: city_id, reading_date, reading_hour, pm2_5, pm10, nitrogen_dioxide

select
    city_id,
    reading_date,
    round(avg(____), 1) as average_pm2_5
from fct_air_quality_hourly
group by city_id, ____
order by reading_date desc, city_id
