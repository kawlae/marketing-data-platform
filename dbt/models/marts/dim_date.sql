with bounds as (
    select min(date_day) as min_d, max(date_day) as max_d
    from {{ ref('stg_ads_performance') }}
),

days as (
    select generate_series(min_d, max_d, interval '1 day')::date as d
    from bounds
)

select
    to_char(d, 'YYYYMMDD')::int      as date_id,
    d                                as full_date,
    extract(year from d)::int        as year,
    extract(quarter from d)::int     as quarter,
    extract(month from d)::int       as month,
    to_char(d, 'FMMonth')            as month_name,
    extract(week from d)::int        as week_of_year,
    to_char(d, 'FMDay')              as day_name,
    extract(isodow from d) in (6, 7) as is_weekend
from days
