-- PROJECT: E-commerce Customer Journey & Growth Analytics
-- STAGE: Data Quality & Validation
-- PART A: Event and User-Level Validation
-- PURPOSE: Assess completeness, uniqueness,
-- date validity and event volume consistency.


-- Query 1: Missing values assessment

SELECT
    COUNT(*) AS total_events,

    COUNTIF(user_pseudo_id IS NULL
        OR TRIM(user_pseudo_id) = '') AS missing_user_id,

    COUNTIF(event_name IS NULL
        OR TRIM(event_name) = '') AS missing_event_name,

    COUNTIF(event_timestamp IS NULL)
        AS missing_event_timestamp,

    COUNTIF(event_date IS NULL
        OR TRIM(event_date) = '') AS missing_event_date,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(user_pseudo_id IS NULL
                OR TRIM(user_pseudo_id) = ''),
            COUNT(*)
        ) * 100, 2
    ) AS missing_user_id_pct

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';



-- Query 2: Potential duplicate event assessment

WITH event_groups AS (

    SELECT
        user_pseudo_id,
        event_name,
        event_timestamp,
        COUNT(*) AS record_count

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
        AND user_pseudo_id IS NOT NULL
        AND TRIM(user_pseudo_id) != ''
        AND event_timestamp IS NOT NULL
        AND event_name IS NOT NULL

    GROUP BY
        user_pseudo_id,
        event_name,
        event_timestamp
)

SELECT
    COUNT(*) AS distinct_event_groups,

    COUNTIF(record_count > 1)
        AS potential_duplicate_groups,

    SUM(record_count - 1)
        AS additional_event_records,

    SUM(record_count)
        AS total_assessed_events,

    ROUND(
        SAFE_DIVIDE(
            SUM(record_count - 1),
            SUM(record_count)
        ) * 100, 2
    ) AS potential_duplicate_pct

FROM event_groups;


-- Query 3: Date validity and coverage

WITH date_validation AS (

    SELECT
        event_date,
        SAFE.PARSE_DATE('%Y%m%d', event_date)
            AS parsed_date

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)

SELECT
    COUNT(*) AS total_events,

    COUNTIF(parsed_date IS NULL)
        AS missing_or_invalid_dates,

    MIN(parsed_date) AS earliest_date,

    MAX(parsed_date) AS latest_date,

    COUNT(DISTINCT parsed_date)
        AS actual_days,

    DATE_DIFF(
        MAX(parsed_date),
        MIN(parsed_date),
        DAY
    ) + 1 AS expected_days_between_dates,

    92 - COUNT(DISTINCT IF(
        parsed_date BETWEEN DATE '2020-11-01'
                        AND DATE '2021-01-31',
        parsed_date, NULL
    )) AS missing_days_in_expected_period

FROM date_validation;



-- Query 4: Daily event volume assessment

SELECT
    SAFE.PARSE_DATE('%Y%m%d', event_date)
        AS activity_date,

    COUNT(*) AS total_events,

    COUNT(DISTINCT user_pseudo_id)
        AS unique_users,

    COUNTIF(event_name = 'session_start')
        AS session_start_events,

    COUNTIF(event_name = 'purchase')
        AS purchase_events

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

WHERE
    _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'

GROUP BY
    activity_date

ORDER BY
    activity_date;

