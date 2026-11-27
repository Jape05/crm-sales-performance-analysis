# CRM Sales Performance & Strategic Analysis

[Español](README.md) | **English**

**Data Analytics & Business Intelligence**  
**Author:** Jesús Perdomo  
**Technologies:** SQL · Google BigQuery · Looker Studio


**[View interactive Looker Studio report](https://datastudio.google.com/reporting/e0247e6f-8f07-4b9e-b640-5f2e8107d05e)**

## 1. Executive Summary

An end-to-end sales analytics project for a B2B technology products business, based on 8,800 CRM opportunities. The objective is to turn data into actionable information about sales performance, agent effectiveness, temporal trends and business concentration.

The workflow covers exploration, validation, cleaning, transformation, SQL analysis and four Looker Studio dashboard pages. Recorded deal closures span March 1 to December 31, 2017.

## 2. Business Objectives

- Evaluate opportunity volume, status and value.
- Measure conversion and compare sales agent effectiveness and workload.
- Identify monthly changes in won deal value, volume and conversion.
- Analyze products, industries, accounts, regional offices and geographic concentration.
- Develop recommendations grounded in findings and limitations.

## 3. Dataset and Data Model

Source: [CRM Sales Opportunities — Maven Analytics](https://mavenanalytics.io/data-playground/crm-sales-opportunities).

| Table | Records | Purpose | Logical key |
|---|---:|---|---|
| sales_pipeline | 8,800 | Sales opportunities | opportunity_id |
| accounts | 85 | Customer companies | account |
| products | 7 | Product catalog | product |
| sales_teams | 35 | Agents and sales organization | sales_agent |

The original data dictionary contains 21 descriptive records. The central table expands from eight to ten columns after transformation. Relationships are logical one-to-many relationships; BigQuery key enforcement is not assumed.

```mermaid
erDiagram
    accounts o|--o{ sales_pipeline : account
    products ||--o{ sales_pipeline : product
    sales_teams ||--o{ sales_pipeline : sales_agent
```

`accounts.office_location` identifies customer location; `sales_teams.regional_office` identifies the sales team's office. These are distinct dimensions.

## 4. Tools and Methodology

- CSV: original and transformed data.
- SQL: exploration, conditional aggregation, JOINs, CTEs, rankings and temporal analysis.
- Google BigQuery: storage and GoogleSQL query execution.
- Looker Studio: visualization, calculated fields and custom queries for leading-category KPIs.

Workflow: CSV → exploration and quality checks → transformation → BigQuery/SQL → Looker Studio → insights and recommendations.

## 5. Data Quality

| Validation | Original result |
|---|---:|
| Duplicate opportunity IDs | 0 |
| GTXPro name inconsistent with catalog | 1,480 |
| Unassigned accounts | 1,425 (16.19%) |
| Null engage_date | 500 |
| Null close_date | 2,089 |
| Null close_value | 2,089 |
| Close date before or equal to engagement | 0 |
| Close date after engagement | 6,711 |
| Null subsidiary_of | 70 of 85 |

Missing accounts occur in open opportunities; no won or lost opportunity lacks an account. Missing dates and values are interpreted in the context of deal stage rather than automatically imputed. A missing parent company does not establish an error. The original labels `technolgy` and `Philipines` are additional spelling inconsistencies observed; they are not claimed to have been corrected in the CSV.

## 6. Data Cleaning and Transformation

1. Normalized `GTXPro` to `GTX Pro` in 1,480 records.
2. Created `estimated_value`: historical mean `close_value` of Won opportunities for the same product, rounded to two decimals and assigned to Lost, Engaging and Prospecting. Original `close_value` is retained; Lost has zero values and open opportunities have null values.
3. Created `opportunity_status`: Won → Closed Won; Lost → Closed Lost; Engaging and Prospecting → Open.

The estimate is a historical monetary proxy, not revenue, an accounting loss or a probability-weighted forecast. Won deal value does not necessarily represent collected revenue either.

## 7. SQL Analysis

| Stage | File | Purpose |
|---|---|---|
| 01 | `01_data_exploration.sql` | Structure and counts |
| 02 | `02_data_quality.sql` | Keys, nulls, integrity and dates |
| 03 | `03_data_transformation.sql` | Non-destructive transformation reproduction |
| 04 | `04_commercial_performance.sql` | Volume, value and agent ranking |
| 05 | `05_conversion_analysis.sql` | Overall and agent conversion |
| 06 | `06_temporal_analysis.sql` | Monthly trends and date range |
| 07 | `07_strategic_analysis.sql` | Products, industries, accounts and geography |

Queries were reconstructed or adapted to GoogleSQL and their execution was checked by the author in BigQuery. Stages 1–3 query the available, already transformed `DataSet_CRMsales.sales_pipeline` table; therefore they do not automatically reproduce historical issues from the original CSV. Auditing those issues requires inspecting the original file separately. Stage 3 does not overwrite the table.

## 8. Dashboards and Results

### 8.1 Commercial Performance

![Commercial Performance](dashboards/01_commercial_performance.png)

| Metric | Result |
|---|---:|
| Total Opportunities | 8,800 |
| Closed Won | 4,238 (48.16%) |
| Closed Lost | 2,473 (28.10%) |
| Open | 2,089 (23.74%) |
| Won Deal Value | $10,005,534 |
| Estimated Lost Deal Value | $5,935,434.90 |
| Estimated Open Pipeline Value | $4,956,858.70 |

### 8.2 Conversion & Sales Effectiveness

![Conversion & Sales Effectiveness](dashboards/02_conversion_effectiveness.png)

Win Rate = Won / (Won + Lost); Loss Rate = Lost / (Won + Lost). Open opportunities are excluded.

Of 6,711 closed opportunities, 63.15% were won and 36.85% were lost. Hayden Neloms leads conversion (70.39%; 152 closures), while Darcel Schlecht leads volume (553 closures; 63.11% conversion). Volume and effectiveness should be evaluated together.

### 8.3 Temporal Sales Analysis

![Temporal Sales Analysis](dashboards/03_temporal_sales_analysis.png)

June leads won deal value ($1,338,466) and conversion (82.84%). July has the lowest won deal value ($696,932), a 47.93% decrease from June. April has the lowest conversion (48.63%).

March, June, September and December show conversion rates of 82.07%, 82.84%, 79.21% and 78.49%. This pattern coincides with quarter ends, but ten months of data cannot establish seasonality or causation.

### 8.4 Strategic Sales Analysis

![Strategic Sales Analysis](dashboards/04_strategic_sales_analysis.png)

| Metric | Result |
|---|---|
| Leading product by value | GTX Pro — $3,510,578 |
| Leading industry | Retail — $1,867,528 |
| Leading account | Kan-code — $341,455 |
| Leading regional office | West — $3,568,647 |
| Top three product concentration | 83.52% |
| United States concentration | 84.22% |

MG Special has the highest conversion (64.84%) but the lowest won deal value ($43,768). GTK 500 has a 60% conversion rate based on only 25 closures. Kan-code accounts for 3.41% of total value; this does not rule out concentration across customer groups.

## 9. Business Recommendations

| Finding | Proposed action |
|---|---|
| 36.85% of closures lost | Investigate loss reasons and segment by product and agent. |
| Differences in volume and conversion | Compare sales practices while controlling for portfolio mix and deal complexity. |
| Quarter-end peaks | Compare against targets, incentives and additional years of data. |
| Product and country concentration | Assess diversification risks and opportunities before reallocating resources. |
| Estimated open pipeline | Prioritize opportunity reviews and collect deal-specific values and probabilities. |

## 10. Limitations

- Historical practice dataset; it does not represent an identified current business.
- Insufficient information about margins, costs, collections, loss reasons or campaigns.
- Product-level estimates do not reflect discounts, quantities or closure probabilities.
- Conversion rankings may be affected by sample size and portfolio composition.
- Leading-category KPIs based on custom LIMIT 1 queries represent global leaders; recalculation under report filters is not guaranteed.

## 11. Conclusion

The project combines data preparation, SQL and visualization to distinguish sales volume, value and effectiveness. Findings support further investigation and proposed actions without treating descriptive associations as established causes.

## 12. Repository and Access

Repository structure:

```text
crm-sales-performance-analysis/
├── dashboards/
├── data/
│   ├── raw/
│   └── processed/
├── sql/
├── README.md
└── README_EN.md
```

**Interactive dashboard:** [Looker Studio](https://datastudio.google.com/reporting/e0247e6f-8f07-4b9e-b640-5f2e8107d05e).

**Data:** original source: Maven Analytics (link in section 3). Original and processed CSV files are organized in `data/raw/` and `data/processed/`. See the original source for usage terms.

**Reproduction:** import the four tables into BigQuery using DATE fields and numeric monetary values; parse Spanish number and date formats in the transformed CSV before loading. The validated scripts use `DataSet_CRMsales.sales_pipeline` as the central table. To reproduce pre-cleaning checks, first load the original version; for final analyses, use the processed version. Stage 3 does not overwrite the table.
