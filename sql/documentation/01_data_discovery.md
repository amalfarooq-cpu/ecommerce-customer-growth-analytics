
# 01 - Data Discovery & Exploratory Analysis

## Objective

Understand the structure, scale, coverage and analytical
potential of the GA4 e-commerce dataset before developing
business KPIs and analytical models.

## Data Source

- Source: Google Merchandise Store
- Platform: Google BigQuery
- Dataset: ga4_obfuscated_sample_ecommerce
- Granularity: Event level
- Period: November 2020 - January 2021

## Dataset Overview

| Metric | Value |
|---|---:|
| Total events | 4,295,584 |
| Unique user identifiers | 270,154 |
| Distinct event types | 17 |
| Calendar days covered | 92 |
| Purchase events | 5,692 |
| Unique purchasing identifiers | 4,419 |

## Customer Journey Event Distribution

| Event | Event Count | Unique Users |
|---|---:|---:|
| session_start | 354,970 | 267,116 |
| view_item | 386,068 | 61,252 |
| add_to_cart | 58,543 | 12,545 |
| begin_checkout | 38,757 | 9,715 |
| add_shipping_info | 19,722 | 9,714 |
| add_payment_info | 13,899 | 5,751 |
| purchase | 5,692 | 4,419 |

## Preliminary Findings

- The dataset supports detailed customer journey analysis.
- Product discovery and cart conversion present potential
  opportunities for investigation.
- Shipping and payment progression require further analysis.
- Promotion and search events enable additional analysis
  of customer behaviour and product discovery.
- The period includes major seasonal shopping events.

## Data Limitations

- Data is anonymised and obfuscated.
- Only three months of historical data are available.
- User identifiers do not necessarily represent individuals.
- Event counts do not necessarily represent transactions.
- Independent event-level user counts cannot establish
  sequential conversion rates.
- Data completeness and quality require further validation.

## Next Steps

- Define business objectives and KPIs.
- Perform data quality and completeness checks.
- Extract session identifiers from nested event parameters.
- Develop event, session and customer-level data models.
- Construct validated sequential conversion funnels.

## Supporting SQL

[Data Discovery Queries](../sql/01_data_discovery.sql)
