select
    row_number() over (order by platform_name) as platform_id,
    platform_name
from (
    select distinct platform_name
    from {{ ref('stg_ads_performance') }}
) p
