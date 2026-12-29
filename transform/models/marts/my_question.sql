-- YOUR TURN: change this query so it answers your question.
-- Keep the two column names, label and value: the dashboard draws them as bars.

select
    dayname(reading_date) as label,
    round(avg(pm2_5), 1) as value
from {{ ref('fct_air_quality_hourly') }}
group by dayname(reading_date)
order by value desc
