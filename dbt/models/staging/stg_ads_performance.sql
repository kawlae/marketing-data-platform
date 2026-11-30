with source as (
    select * from {{ source('raw', 'ads_performance') }}
),

deduplicated as (
    select *,
           row_number() over (
               partition by date, platform, campaign
               order by date
           ) as rn
    from source
)

select
    date::date                 as date_day,
    platform                   as platform_name,
    campaign                   as campaign_name,
    impressions::int           as impressions,
    clicks::int                as clicks,
    round(spend::numeric, 2)   as spend,
    conversions::int           as conversions,
    round(revenue::numeric, 2) as revenue
from deduplicated
where rn = 1
