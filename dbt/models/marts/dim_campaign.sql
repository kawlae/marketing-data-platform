with campaigns as (
    select distinct campaign_name, platform_name
    from {{ ref('stg_ads_performance') }}
)

select
    row_number() over (order by c.platform_name, c.campaign_name) as campaign_id,
    c.campaign_name,
    p.platform_id
from campaigns c
join {{ ref('dim_platform') }} p
  on p.platform_name = c.platform_name
