-- Question: at what hour of the day is the air worst in your city?
-- Replace each ____ and save. Then run:  make sql f=2
-- Tip: hours run from 0 (midnight) to 23. Text goes in single quotes, like 'mumbai'.

select
    reading_hour,
    round(avg(pm2_5), 1) as average_pm2_5
from fct_air_quality_hourly
where city_id = '____'
group by ____
order by average_pm2_5 desc
