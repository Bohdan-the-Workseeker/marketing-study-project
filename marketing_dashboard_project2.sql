CREATE OR REPLACE FUNCTION pg_temp.decode_url_part(p varchar)
RETURNS varchar AS $$
SELECT convert_from(
    CAST(E'\\x' || string_agg(
        CASE
            WHEN length(r.m[1]) = 1 THEN encode(convert_to(r.m[1], 'SQL_ASCII'), 'hex')
            ELSE substring(r.m[1] from 2 for 2)
        END, ''
    ) AS bytea),
    'UTF8')
FROM regexp_matches(replace($1, '+', ' '), '%[0-9a-f][0-9a-f]|.', 'gi') AS r(m);
$$ LANGUAGE SQL IMMUTABLE STRICT;


WITH combined_ads AS (
    SELECT
        fabd.ad_date,
        'Facebook'                       AS source,
        fc.campaign_name                 AS campaign_name,
        fa.adset_name                    AS adset_name,
        COALESCE(fabd.spend, 0)          AS spend,
        COALESCE(fabd.impressions, 0)    AS impressions,
        COALESCE(fabd.reach, 0)          AS reach,
        COALESCE(fabd.clicks, 0)         AS clicks,
        COALESCE(fabd.leads, 0)          AS leads,
        COALESCE(fabd.value, 0)          AS value,
        fabd.url_parameters
    FROM public.facebook_ads_basic_daily fabd
    LEFT JOIN public.facebook_campaign fc
           ON fabd.campaign_id = fc.campaign_id
    LEFT JOIN public.facebook_adset fa
           ON fabd.adset_id = fa.adset_id

    UNION ALL

    SELECT
        gabd.ad_date,
        'Google'                         AS source,
        gabd.campaign_name,
        gabd.adset_name,
        COALESCE(gabd.spend, 0),
        COALESCE(gabd.impressions, 0),
        COALESCE(gabd.reach, 0),
        COALESCE(gabd.clicks, 0),
        COALESCE(gabd.leads, 0),
        COALESCE(gabd.value, 0),
        gabd.url_parameters
    FROM public.google_ads_basic_daily gabd
)

SELECT
    ad_date,
    source,
    campaign_name,
    adset_name,
    CASE
        WHEN substring(url_parameters FROM 'utm_campaign=([^&#$]+)') IS NULL THEN NULL
        WHEN lower(substring(url_parameters FROM 'utm_campaign=([^&#$]+)')) = 'nan' THEN NULL
        ELSE lower(pg_temp.decode_url_part(
                 substring(url_parameters FROM 'utm_campaign=([^&#$]+)')))
    END                                  AS utm_campaign,
    SUM(spend)                           AS total_spend,
    SUM(clicks)                          AS total_clicks,
    SUM(impressions)                     AS total_impressions,
    SUM(reach)                           AS total_reach,
    SUM(leads)                           AS total_leads,
    SUM(value)                           AS total_value
FROM combined_ads
GROUP BY
    ad_date,
    source,
    campaign_name,
    adset_name,
    utm_campaign
ORDER BY
    ad_date,
    source,
    campaign_name;
