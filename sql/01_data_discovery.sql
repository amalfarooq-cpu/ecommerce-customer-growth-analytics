-- PROJECT: E-commerce Customer Journey & Growth Analytics
-- STAGE: Data Discovery
-- PURPOSE: Understand the structure, volume and
-- available events in the GA4 dataset.

-- Query 1: Table schema exploration
SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name = 'events_20201101'
ORDER BY
    ordinal_position;

-- Query 2: Dataset overview
SELECT
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_pseudo_id) AS unique_users,
    COUNT(DISTINCT event_name) AS unique_event_types,
    MIN(PARSE_DATE('%Y%m%d', event_date)) AS start_date,
    MAX(PARSE_DATE('%Y%m%d', event_date)) AS end_date
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';

-- Query 3: Event distribution analysis
ELECT
    event_name,
    COUNT(*) AS event_count,
    COUNT(DISTINCT user_pseudo_id) AS unique_users
FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
GROUP BY
    event_name
ORDER BY
    event_count DESC;
