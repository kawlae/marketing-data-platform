# Data Model (Star Schema)

**Grain:** one row per campaign per day.

```mermaid
erDiagram
    fct_ads_performance }o--|| dim_date : date_id
    fct_ads_performance }o--|| dim_campaign : campaign_id
    fct_ads_performance }o--|| dim_platform : platform_id
    dim_campaign }o--|| dim_platform : platform_id

    fct_ads_performance {
        int date_id FK
        int campaign_id FK
        int platform_id FK
        int impressions
        int clicks
        numeric spend
        int conversions
        numeric revenue
    }
    dim_date {
        int date_id PK
        date full_date
        int year
        int quarter
        int month
        text month_name
        int week_of_year
        text day_name
        boolean is_weekend
    }
    dim_campaign {
        int campaign_id PK
        text campaign_name
        int platform_id FK
    }
    dim_platform {
        int platform_id PK
        text platform_name
    }
```