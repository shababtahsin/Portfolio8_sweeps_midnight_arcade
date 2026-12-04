# Midnight Arcade — Marketing Intelligence & Business Analytics

### Virtual Escapes Gaming | 2026

**Author:** Shah Tahsin

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-blue)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)
![Power Query](https://img.shields.io/badge/Power%20Query-ETL-green)
![DAX](https://img.shields.io/badge/DAX-Analytics-orange)

---

## 1. Executive Summary

This project was developed for Virtual Escapes Gaming to evaluate the marketing performance of Midnight Arcade, a mobile gaming product.

Using SQL Server and Power BI, the project analyses advertising expenditure, customer acquisition, campaign efficiency and customer targeting across five Australian markets.

The objective is simple: **help the business acquire more customers while making better use of its marketing budget.**

| Key Performance Indicator | Result |
|---|---:|
| Total Advertising Spend | A$33,450 |
| Total Impressions | 2,085,345 |
| Total Clicks | 46,786 |
| Total Installations | 7,887 |
| Total Registrations | 5,652 |
| Cost per Install | A$4.24 |
| Cost per Registration | A$5.92 |
| Click-to-Install Rate | 16.86% |
| Install-to-Registration Rate | 71.66% |

---

## 2. Business Objectives

- Reduce inefficient advertising expenditure.
- Acquire more customers at a lower cost.
- Identify the best-performing campaigns, markets and platforms.
- Improve customer targeting and conversion rates.
- Centralise marketing reporting and performance monitoring.

---

## 3. Key Business Findings

| Marketing Channel | Advertising Spend | Installations | Cost per Install |
|---|---:|---:|---:|
| Paid Search | A$9,193 | 3,913 | A$2.35 |
| Paid Social | A$17,533 | 3,023 | A$5.80 |
| Creator Partnerships | A$1,676 | 603 | A$2.78 |
| Paid Video | A$5,048 | 348 | A$14.50 |

### Major Discoveries

- **Paid Search** generates almost 50% of all installations while consuming approximately 27.5% of advertising expenditure.
- **Paid Video** costs more than six times as much per installation as Paid Search.
- **Google Game Search** leads individual campaign acquisition with 1,660 installations.
- **Google Visitor Retarget** achieves the lowest campaign cost per installation at A$1.76.
- **Android** delivers more installations and registrations at a lower acquisition cost than iOS.
- **12.01% of registrations** lack audience classification, limiting detailed customer targeting.

---

## 4. Power BI Dashboard

### Page 1 — Executive Marketing Overview

![Executive Marketing Overview](screenshots/marketing_analytics_1.png)

**Purpose:** Provides management with an overview of advertising expenditure, customer acquisition, conversion rates and marketing efficiency.

**Key Discovery:** Only 16.86% of clicks convert into installations, highlighting an important opportunity to improve the customer acquisition process.

---

### Page 2 — Campaign Performance & Acquisition

![Campaign Performance and Acquisition](screenshots/marketing_analytics_2.png)

**Purpose:** Compares individual campaigns and marketing channels based on installations, registrations and conversion rates.

**Key Discovery:** Paid Search leads customer acquisition with 3,913 installations. Google Game Search is the strongest individual campaign by installation volume.

---

### Page 3 — Campaign Spending & Cost Efficiency

![Campaign Spending and Cost Efficiency](screenshots/marketing_analytics_3.png)

**Purpose:** Identifies which advertising activities deliver the greatest acquisition value relative to expenditure.

**Key Discovery:** Paid Search achieves a cost per installation of A$2.35, compared with A$14.50 for Paid Video. This highlights an opportunity to redistribute existing marketing expenditure.

---

### Page 4 — Australian Geographic Performance

![Australian Geographic Performance](screenshots/marketing_analytics_4.png)

**Purpose:** Compares marketing performance across Perth, Sydney, Melbourne, Brisbane and Adelaide.

**Business Insight:** Comparing acquisition volume alongside acquisition costs allows management to distinguish high-volume markets from cost-efficient markets and make better regional investment decisions.

---

### Page 5 — Mobile Platform Performance

![Mobile Platform Performance](screenshots/marketing_analytics_5.png)

**Purpose:** Evaluates customer acquisition, advertising expenditure and conversion efficiency across Android and iOS.

| Metric | Android | iOS |
|---|---:|---:|
| Installations | 4,736 | 3,151 |
| Registrations | 3,425 | 2,227 |
| Cost per Install | A$4.03 | A$4.56 |

**Key Discovery:** Android delivers stronger acquisition volume and lower installation costs, making it a candidate for further marketing investment tests.

---

### Page 6 — Customer Segment Analysis

![Customer Segment Analysis](screenshots/marketing_analytics_6.png)

**Purpose:** Evaluates marketing performance across synthetic behavioural segments, age groups and gender categories.

**Key Discovery:** 679 of 5,652 registrations are unclassified. Improving audience classification could support more informed customer targeting decisions.

---

### Page 7 — Marketing Trends & Time Intelligence

![Marketing Trends and Time Intelligence](screenshots/marketing_analytics_7.png)

**Purpose:** Monitors monthly advertising expenditure, installations, registrations and changes in marketing performance.

**Business Insight:** Monthly monitoring allows management to identify declining efficiency, investigate unusual expenditure and adjust marketing activities earlier.

---

### Page 8 — Marketing Intelligence & Strategic Insights

![Marketing Intelligence and Strategic Insights](screenshots/marketing_analytics_8.png)

**Purpose:** Consolidates the analytical findings into practical business recommendations.

**Key Discovery:** The business has opportunities to improve acquisition efficiency through budget reallocation, campaign optimisation and platform prioritisation without necessarily increasing total marketing expenditure.

---

## 5. Strategic Recommendations

1. Test reallocating advertising expenditure from Paid Video towards Paid Search.
2. Test scaling Google Game Search and Google Visitor Retarget campaigns.
3. Prioritise Android acquisition tests while investigating iOS conversion efficiency.
4. Improve audience classification and customer targeting.
5. Monitor marketing costs and conversion performance monthly.

### Potential Commercial Value — Budget Reallocation

An illustrative scenario demonstrates the potential impact of reallocating A$1,000 from Paid Video towards Paid Search.

| Metric | Paid Video | Paid Search |
|---|---:|---:|
| Advertising Budget | A$1,000 | A$1,000 |
| Cost per Install | A$14.50 | A$2.35 |
| Estimated Installations | 69 | 426 |

**Potential additional installations: approximately 357.**

**Additional marketing expenditure: A$0.**

This scenario assumes unchanged acquisition costs and sufficient channel capacity. It represents a potential opportunity, not a guaranteed outcome.

---

## 6. Dataset & Data Model

The project uses 10,000 synthetic marketing performance records covering 15 campaigns, four marketing channels and five Australian markets.

A star schema was developed using one fact table and five dimension tables.

```mermaid
flowchart TD

    A["Dim_Date"] --> F["Fact_Marketing"]
    B["Dim_Campaign"] --> F
    C["Dim_Geography"] --> F
    D["Dim_Platform"] --> F
    E["Dim_CustomerSegment"] --> F
```

| Table | Records | Purpose |
|---|---:|---|
| Fact_Marketing | 10,000 | Marketing performance |
| Dim_Date | 365 | Time analysis |
| Dim_Campaign | 15 | Campaign and channel analysis |
| Dim_Geography | 5 | Australian market analysis |
| Dim_Platform | 2 | Android and iOS analysis |
| Dim_CustomerSegment | 61 | Synthetic audience targeting |

---

## 7. Analytical Workflow

```mermaid
flowchart LR

    A[Raw CSV Data] --> B[SQL Server]
    A --> C[Power Query]
    B --> D[SQL Analysis]
    C --> E[Star Schema]
    E --> F[DAX Measures]
    F --> G[Power BI]
    D --> H[Business Insights]
    G --> H
    H --> I[Business Recommendations]
```

### SQL Server

The SQL component covers seven analytical phases:

| Phase | Analytical Scope |
|---|---|
| 1 | Database setup and data ingestion |
| 2 | Data cleaning and validation |
| 3 | Exploratory data analysis |
| 4 | Data integration and KPI development |
| 5 | Business performance analysis |
| 6 | Advanced SQL analytics |
| 7 | Reporting views and final validation |

**SQL techniques:** Joins, aggregations, subqueries, CTEs, window functions, ranking, rolling averages and reporting views.

### Power BI

- Power Query data cleaning and transformation.
- Dimensional modelling using a star schema.
- DAX measures and time intelligence.
- Interactive dashboards, slicers and navigation.
- Executive reporting and business performance monitoring.

---

## 8. Tools & Technologies

| Technology | Application |
|---|---|
| SQL Server & SSMS | Database development and analysis |
| T-SQL | Data cleaning, validation and business queries |
| Power Query | Data transformation |
| Power BI | Interactive business intelligence |
| DAX | Business metrics and calculations |
| Excel & CSV | Data storage and preparation |
| GitHub | Project documentation |

---

## 9. Repository Files

| File | Description |
|---|---|
| `Fact_Marketing_10000_RAW.csv` | Original marketing dataset |
| `Dim_*.csv` | Five supporting dimension tables |
| [sweeps_db2.sql](sweeps_db2.sql) | Complete SQL analysis |
| [midnight_arcade_present_BI.pbix](midnight_arcade_present_BI.pbix) | Interactive Power BI report |
| [screenshots/](screenshots/) | Eight dashboard images |

To explore the project, download the PBIX file and open it using Power BI Desktop.

To reproduce the SQL analysis, open the SQL script in SQL Server Management Studio and update the source file paths to match your local environment.

---

## 10. Project Limitations

- The project uses synthetic marketing data for business analysis and scenario modelling.
- Dashboard design images may contain illustrative figures that differ from the underlying dataset.
- Recommendations require real-world testing before implementation.
- Estimated acquisition improvements are hypothetical, not realised commercial results.

---

## Author

**Shah Tahsin**

Business Analysis | Data Analytics | Business Intelligence

**Project:** Midnight Arcade — Virtual Escapes Gaming
