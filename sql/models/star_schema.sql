-- Star schema: dimensões + fato a partir da camada raw
CREATE SCHEMA IF NOT EXISTS analytics;

-- Apaga na ordem inversa (fato primeiro, por causa das chaves)
DROP TABLE IF EXISTS analytics.fct_ads_performance;
DROP TABLE IF EXISTS analytics.dim_campaign;
DROP TABLE IF EXISTS analytics.dim_platform;
DROP TABLE IF EXISTS analytics.dim_date;

-- dim_platform
CREATE TABLE analytics.dim_platform (
  platform_id   SERIAL PRIMARY KEY,
  platform_name TEXT NOT NULL UNIQUE
);
INSERT INTO analytics.dim_platform (platform_name)
SELECT DISTINCT platform FROM raw.ads_performance ORDER BY platform;

-- dim_campaign
CREATE TABLE analytics.dim_campaign (
  campaign_id   SERIAL PRIMARY KEY,
  campaign_name TEXT NOT NULL,
  platform_id   INT NOT NULL REFERENCES analytics.dim_platform(platform_id),
  UNIQUE (campaign_name, platform_id)
);
INSERT INTO analytics.dim_campaign (campaign_name, platform_id)
SELECT DISTINCT r.campaign, p.platform_id
FROM raw.ads_performance r
JOIN analytics.dim_platform p ON p.platform_name = r.platform;

-- dim_date (um registro por dia do período)
CREATE TABLE analytics.dim_date (
  date_id      INT PRIMARY KEY,   -- formato AAAAMMDD
  full_date    DATE NOT NULL UNIQUE,
  year         INT,
  quarter      INT,
  month        INT,
  month_name   TEXT,
  week_of_year INT,
  day_name     TEXT,
  is_weekend   BOOLEAN
);
INSERT INTO analytics.dim_date
SELECT TO_CHAR(d, 'YYYYMMDD')::INT,
       d::date,
       EXTRACT(YEAR FROM d)::INT,
       EXTRACT(QUARTER FROM d)::INT,
       EXTRACT(MONTH FROM d)::INT,
       TO_CHAR(d, 'FMMonth'),
       EXTRACT(WEEK FROM d)::INT,
       TO_CHAR(d, 'FMDay'),
       EXTRACT(ISODOW FROM d) IN (6, 7)
FROM generate_series(
  (SELECT MIN(date) FROM raw.ads_performance)::date,
  (SELECT MAX(date) FROM raw.ads_performance)::date,
  INTERVAL '1 day'
) AS d;

-- fct_ads_performance (grain: 1 linha por campanha por dia)
CREATE TABLE analytics.fct_ads_performance (
  date_id     INT NOT NULL REFERENCES analytics.dim_date(date_id),
  campaign_id INT NOT NULL REFERENCES analytics.dim_campaign(campaign_id),
  platform_id INT NOT NULL REFERENCES analytics.dim_platform(platform_id),
  impressions INT,
  clicks      INT,
  spend       NUMERIC(12,2),
  conversions INT,
  revenue     NUMERIC(12,2),
  PRIMARY KEY (date_id, campaign_id)
);
INSERT INTO analytics.fct_ads_performance
SELECT TO_CHAR(r.date, 'YYYYMMDD')::INT,
       c.campaign_id,
       p.platform_id,
       r.impressions,
       r.clicks,
       ROUND(r.spend::numeric, 2),
       r.conversions,
       ROUND(r.revenue::numeric, 2)
FROM raw.ads_performance r
JOIN analytics.dim_platform p ON p.platform_name = r.platform
JOIN analytics.dim_campaign c ON c.campaign_name = r.campaign
                             AND c.platform_id = p.platform_id;