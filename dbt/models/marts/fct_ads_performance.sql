select
    to_char(s.date_day, 'YYYYMMDD')::int as date_id,
    c.campaign_id,
    c.platform_id,
    s.impressions,
    s.clicks,
    s.spend,
    s.conversions,
    s.revenue
from {{ ref('stg_ads_performance') }} s
join {{ ref('dim_platform') }} p
  on p.platform_name = s.platform_name
join {{ ref('dim_campaign') }} c
  on c.campaign_name = s.campaign_name
 and c.platform_id = p.platform_id
