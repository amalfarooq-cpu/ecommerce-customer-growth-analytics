-- PROJECT: E-commerce Customer Journey & Growth Analytics
-- STAGE: Data Quality & Validation
-- PART B: Session-Level Validation
-- PURPOSE: Explore nested event parameters,
-- extract session identifiers, assess completeness
-- and establish unique session keys.


-- Query 1: Discover available event parameters

SELECT
    ep.key AS parameter_name,
    COUNT(*) AS parameter_occurrences,
    COUNTIF(ep.value.string_value IS NOT NULL)
        AS string_values,
    COUNTIF(ep.value.int_value IS NOT NULL)
        AS integer_values,
    COUNTIF(ep.value.double_value IS NOT NULL)
        AS double_values,
    COUNTIF(ep.value.float_value IS NOT NULL)
        AS float_values

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201101` AS e

CROSS JOIN UNNEST(e.event_params) AS ep

GROUP BY
    parameter_name

ORDER BY
    parameter_occurrences DESC;



-- Query 2: Extract session-level parameters

SELECT
    event_date,
    event_timestamp,
    user_pseudo_id,
    event_name,

    (
        SELECT ep.value.int_value
        FROM UNNEST(event_params) AS ep
        WHERE ep.key = 'ga_session_id'
        LIMIT 1
    ) AS session_id,

    (
        SELECT ep.value.int_value
        FROM UNNEST(event_params) AS ep
        WHERE ep.key = 'ga_session_number'
        LIMIT 1
    ) AS session_number

FROM
    `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201101`

LIMIT 100;



-- Query 3: Session identifier quality assessment

WITH session_validation AS (

    SELECT
        user_pseudo_id,
        event_name,

        (
            SELECT ep.value.int_value
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
            LIMIT 1
        ) AS session_id,

        (
            SELECT COUNT(*)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id_key_count

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)

SELECT
    COUNT(*) AS total_events,

    COUNTIF(session_id IS NULL)
        AS missing_session_ids,

    COUNTIF(session_id <= 0)
        AS invalid_session_ids,

    COUNTIF(session_id_key_count > 1)
        AS repeated_session_id_parameters,

    COUNTIF(
        session_id > 0
        AND session_id_key_count = 1
    ) AS valid_session_events,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(
                session_id > 0
                AND session_id_key_count = 1
            ),
            COUNT(*)
        ) * 100, 2
    ) AS valid_session_pct

FROM session_validation;



-- Query 4: Session uniqueness assessment

WITH session_data AS (

    SELECT
        user_pseudo_id,
        event_name,

        (
            SELECT ep.value.int_value
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
            LIMIT 1
        ) AS session_id,

        (
            SELECT COUNT(*)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id_key_count

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),

valid_sessions AS (

    SELECT
        *,
        CONCAT(
            user_pseudo_id,
            '_',
            CAST(session_id AS STRING)
        ) AS session_key

    FROM session_data

    WHERE
        session_id > 0
        AND session_id_key_count = 1
        AND user_pseudo_id IS NOT NULL
        AND TRIM(user_pseudo_id) != ''
)

SELECT
    COUNT(*) AS total_session_events,

    COUNT(DISTINCT user_pseudo_id)
        AS unique_users,

    COUNT(DISTINCT session_id)
        AS distinct_session_ids,

    COUNT(DISTINCT session_key)
        AS unique_sessions,

    COUNT(DISTINCT session_key)
        - COUNT(DISTINCT session_id)
        AS session_count_difference,

    COUNTIF(event_name = 'session_start')
        AS session_start_events,

    ROUND(
        SAFE_DIVIDE(
            COUNT(*),
            COUNT(DISTINCT session_key)
        ), 2
    ) AS avg_events_per_session,

    ROUND(
        SAFE_DIVIDE(
            COUNT(DISTINCT session_key),
            COUNT(DISTINCT user_pseudo_id)
        ), 2
    ) AS avg_sessions_per_user

FROM valid_sessions;



-- Query 5: Session start consistency

WITH event_data AS (

    SELECT
        user_pseudo_id,
        event_name,
        event_timestamp,

        (
            SELECT ep.value.int_value
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
            LIMIT 1
        ) AS session_id

    FROM
        `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`

    WHERE
        _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),

session_summary AS (

    SELECT
        user_pseudo_id,
        session_id,

        COUNT(*) AS total_events,

        COUNTIF(event_name = 'session_start')
            AS session_start_count,

        MIN(event_timestamp)
            AS first_event_timestamp,

        MIN(
            IF(
                event_name = 'session_start',
                event_timestamp,
                NULL
            )
        ) AS session_start_timestamp

    FROM event_data

    WHERE
        session_id > 0
        AND user_pseudo_id IS NOT NULL
        AND TRIM(user_pseudo_id) != ''

    GROUP BY
        user_pseudo_id,
        session_id
)

SELECT
    COUNT(*) AS total_sessions,

    COUNTIF(session_start_count = 0)
        AS sessions_without_start,

    COUNTIF(session_start_count = 1)
        AS sessions_with_one_start,

    COUNTIF(session_start_count > 1)
        AS sessions_with_multiple_starts,

    SUM(session_start_count)
        AS total_session_start_events,

    COUNTIF(total_events = 1)
        AS single_event_sessions,

    COUNTIF(
        session_start_timestamp > first_event_timestamp
    ) AS sessions_with_events_before_start,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(session_start_count = 0),
            COUNT(*)
        ) * 100, 2
    ) AS missing_session_start_pct

FROM session_summary;

