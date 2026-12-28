
# 03 - Data Quality Assessment

## Objective

Assess data completeness, uniqueness, validity,
consistency and reliability before developing
analytical models and business KPIs.

## Dataset Scope

- Source: GA4 Google Merchandise Store sample dataset
- Period: November 1, 2020 - January 31, 2021
- Observation period: 92 calendar days
- Granularity: Event-level data

---

## Part A - Event and User-Level Validation

### Validation Results

| Validation Check | Result | Status |
|---|---:|---|
| Total records assessed | 4,295,584 | Complete |
| Missing user identifiers | 0 | Pass |
| Missing event names | 0 | Pass |
| Missing event timestamps | 0 | Pass |
| Missing event dates | 0 | Pass |
| Potential duplicate groups | 0 | Pass |
| Additional duplicate records | 0 | Pass |
| Invalid event dates | 0 | Pass |
| Expected calendar days | 92 | Pass |
| Actual calendar days | 92 | Pass |
| Missing calendar days | 0 | Pass |

### Daily Event Volume Assessment

| Metric | Result |
|---|---:|
| Average daily events | 46,691 |
| Median daily events | 45,148.5 |
| Highest daily volume | 92,199 |
| Highest volume date | 2020-12-08 |
| Lowest daily volume | 21,355 |
| Lowest volume date | 2020-12-25 |
| Highest daily purchase events | 160 |
| Highest purchase event date | 2020-12-11 |

### Key Findings

- No missing values were identified in the
  fundamental event-level fields assessed.
- The candidate event key, consisting of user
  identifier, event name and event timestamp,
  is unique across all assessed records.
- Complete calendar date coverage was confirmed.
- Daily event volumes exhibit recurring weekly
  patterns and potential seasonal fluctuations.
- Increased activity was observed in early
  December, followed by a holiday-period decline.

### Analytical Decisions

- Retain all event records at this stage.
- No event-level deduplication is currently required.
- Retain high and low-volume days pending further
  investigation of business context.
- Use event timestamps for chronological analysis.
- Validate session and transaction identifiers
  before calculating session and revenue KPIs.

### Limitations

- Populated identifiers do not guarantee validity.
- Candidate key uniqueness does not guarantee
  the absence of all logical duplicates.
- Calendar coverage does not guarantee complete
  event collection within each day.
- Seasonal explanations remain hypotheses.

### Supporting SQL

[Event-Level Validation Queries](../sql/02_data_quality_events.sql)

---

## Part B - Session-Level Validation

### Objective

Validate nested session parameters, establish
unique session identifiers and assess session
event completeness and consistency.

### Session Identifier Validation

| Validation Check | Result |
|---|---:|
| Total events assessed | 4,295,584 |
| Missing session IDs | 0 |
| Invalid session IDs | 0 |
| Repeated session ID parameters | 0 |
| Valid session events | 4,295,584 |
| Valid session ID coverage | 100% |

### Session Uniqueness Assessment

| Metric | Result |
|---|---:|
| Distinct session IDs | 349,545 |
| Unique composite session keys | 360,129 |
| Session ID undercount | 10,584 |
| Session ID undercount percentage | 2.94% |
| Session start events | 354,970 |
| Average events per session | 11.93 |
| Average sessions per user | 1.33 |

Session IDs alone are not globally unique.
A composite key combining user_pseudo_id and
ga_session_id is required to identify sessions.

### Session Start Consistency

| Validation Check | Result |
|---|---:|
| Total unique sessions | 360,129 |
| Sessions without a start | 5,272 |
| Sessions with exactly one start | 354,752 |
| Sessions with multiple starts | 105 |
| Additional session start events | 113 |
| Single-event sessions | 565 |
| Sessions with events before start | 174 |
| Missing session start percentage | 1.46% |

### Session Count Reconciliation

360,129 unique sessions
- 5,272 sessions without start events
+ 113 additional session start events
= 354,970 session start events

The reconciliation confirms that counting
session_start events is not equivalent to
counting unique sessions.

### Additional Parameter Findings

Initial parameter discovery identified:

- Mixed string and integer representations
  of session_engaged.
- Mixed integer and double representations
  of the value parameter.
- Missing page_referrer values.
- Obfuscated session identifiers.

These findings require further validation
and standardisation during data modelling.

### Analytical Decisions

- Adopt composite session keys as the
  session-level analytical baseline.
- Retain sessions without session start events.
- Retain sessions with multiple start events.
- Retain single-event sessions.
- Introduce session quality flags.
- Use observed event timestamps for session timing.
- Standardise relevant parameter data types.
- Preserve original source data.

### Proposed Data Quality Flags

| Field | Purpose |
|---|---|
| has_session_start | Identify sessions with a start event |
| session_start_count | Identify multiple start events |
| is_single_event_session | Identify single-event sessions |
| has_events_before_start | Identify chronological inconsistencies |
| first_observed_event_timestamp | Establish observed session beginning |
| last_observed_event_timestamp | Establish observed session ending |
| session_quality_status | Classify session quality |

### Business Implications

Incorrect session identification could distort
conversion rates, acquisition performance,
engagement metrics and revenue per session.

The validated session baseline provides a
consistent denominator for downstream KPIs.

### Limitations

- Missing session starts may reflect observation
  boundaries or incomplete event collection.
- Observed session duration may not represent
  actual session duration.
- Parameter discovery was initially conducted
  using one day of data.
- The causes of session inconsistencies have
  not been established.

### Supporting SQL

[Session-Level Validation Queries](../sql/03_data_quality_sessions.sql)

---

## Part C - Transaction and Revenue Validation

Pending.

---

## Preliminary Analytical Baseline

| KPI | Value |
|---|---:|
| Total events | 4,295,584 |
| Unique user identifiers | 270,154 |
| Unique sessions | 360,129 |
| Purchase events | 5,692 |
| Sessions per user | 1.33 |
| Events per session | 11.93 |
| Events per user | 15.90 |
| Valid session ID coverage | 100% |

Purchase events do not necessarily represent
unique orders. Transaction and revenue metrics
will be established following Part C validation.

## Overall Data Quality Status

| Validation Area | Status |
|---|---|
| Event completeness | Passed |
| User identifier completeness | Passed |
| Candidate event key uniqueness | Passed |
| Calendar date coverage | Passed |
| Session identifier completeness | Passed |
| Session uniqueness | Validated |
| Session start consistency | Validated with exceptions |
| Parameter type consistency | Transformation required |
| Transaction validation | Pending |
| Revenue validation | Pending |

## Supporting Documentation

- [Data Discovery](01_data_discovery.md)
- [Business Objectives and KPIs](02_business_objectives_and_kpis.md)

