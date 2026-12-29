-- Use this one when a check fails. Nothing to fill in.
-- It lists readings that were loaded more than once, and the files they came from.
-- Run:  make sql f=4

select
    reading_id,
    count(*) as times_loaded,
    string_agg(parse_filename(source_file), ' and ') as came_from
from fct_air_quality_hourly
group by reading_id
having count(*) > 1
order by reading_id
limit 5
