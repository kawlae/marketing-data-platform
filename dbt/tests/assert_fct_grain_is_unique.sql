-- Garante o grain: 1 linha por campanha por dia.
-- O teste falha se esta query retornar alguma linha.
select date_id, campaign_id, count(*) as n
from {{ ref('fct_ads_performance') }}
group by 1, 2
having count(*) > 1
