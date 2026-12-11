# Marketing Performance Dashboard: Facebook Ads vs Google Ads

An end-to-end marketing analytics project: raw ad data in PostgreSQL, a single analytical dataset built with SQL, and an interactive dashboard in Tableau Public.

**[Open the live dashboard on Tableau Public](https://public.tableau.com/views/project2_17958889815250/MarketingPerformanceDashboard_?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**

![Dashboard preview](screenshots/dashboard.png)

## Business goal

Compare the efficiency of paid campaigns across Facebook and Google, and answer a practical question: **does a bigger ad budget bring more leads?**

## Data

Educational dataset from a PostgreSQL database (4 tables, schema `public`):

| Table | Role |
|---|---|
| `facebook_ads_basic_daily` | Facts: daily Facebook metrics (spend, impressions, reach, clicks, leads, value, URL parameters) |
| `google_ads_basic_daily` | Facts: daily Google metrics |
| `facebook_campaign` | Lookup: `campaign_id` to `campaign_name` |
| `facebook_adset` | Lookup: `adset_id` to `adset_name` |

## Workflow

1. **Explore** the tables in DBeaver: facts vs lookups, column types, join keys.
2. **Build one dataset with SQL** (`sql/marketing_dashboard.sql`):
   - join Facebook facts with both lookup tables (`LEFT JOIN`) to replace technical IDs with readable names;
   - add a `source` column and combine Facebook and Google with `UNION ALL`;
   - extract `utm_campaign` from `url_parameters` with a regex, lowercase it, set `'nan'` to `NULL` and decode URL-encoded text with a temporary PostgreSQL function;
   - handle missing values with `COALESCE`;
   - aggregate `total_spend`, `total_clicks`, `total_impressions`, `total_reach`, `total_leads`, `total_value`.
3. **Export** the result to CSV and connect it to Tableau Public.
4. **Calculate marketing metrics in Tableau**: CTR, CPC, CPM, CPL, ROMI, Clicks-to-Leads and Reach-to-Leads conversion, monthly spend and leads with `FIXED` LOD, and the spend-leads correlation.
5. **Design the dashboard**: KPI cards, dual-axis spend vs leads chart, metric trend by platform, campaign ranking, campaign efficiency scatter plot, a metric-switching parameter (default: CPL), global filters and a filter action from the scatter plot to two charts.

## Dashboard features

- 9 KPI cards: Spend, Impressions, Clicks, Leads, CTR, CPC, CPL, CPM, ROMI
- **Spend vs Leads Analysis**: dual axis chart with the correlation value as a floating sheet
- **Metric Trend**: selected metric over time, Facebook vs Google
- **Campaign Ranking**: campaigns sorted by the selected metric
- **Campaign Efficiency Analysis**: scatter plot (spend vs selected metric, colored by platform, sized by leads)
- **Parameter `Select Metric`** to switch between CTR, CPC, CPL, ROMI and the two conversion rates
- **Filter action**: click a campaign in the scatter plot to filter the trend and spend-vs-leads charts
- Filters: date range, source, campaign, ad set, utm_campaign

## Key results

- Total spend: about $29M, impressions: 70.8M, clicks: 636,855, leads: 12,256
- CTR 0.90%, CPC $44.94, CPL $2,335.35, CPM $404.22, ROMI 1.22
- Correlation between monthly spend and leads: 0.78 (strong positive relationship)
- Cost per lead rises sharply in 2022 on both platforms (up to roughly $15K+ per lead), while the number of leads drops, which points to falling efficiency
- Campaign efficiency differs a lot: `Brand` has by far the highest CPL (about $30K), followed by `Expansion` (about $9.7K)

## Tools

PostgreSQL, SQL (CTE, JOIN, UNION ALL, COALESCE, regex, custom function), DBeaver, Tableau Public (calculated fields, LOD, parameters, dashboard actions)

## Repository structure

```
.
├── README.md
├── sql/
│   └── marketing_dashboard.sql
├── data/
│   └── marketing_dataset.csv
└── screenshots/
    └── dashboard.png
```

## Notes

ROMI in this training dataset is calculated as `value / spend`, because `value` is treated as net profit. The data is from a training course and is used for portfolio purposes only.
