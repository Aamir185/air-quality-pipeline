-- Question: which city has the worst air overall?
-- Replace each ____ and save. Then run:  make sql f=3
-- The columns are called label and value so the dashboard can draw them later.

select
    ____ as label,
    round(____(pm2_5), 1) as value
from fct_air_quality_hourly
group by ____
order by value desc
