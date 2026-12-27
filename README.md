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

> This project uses synthetic marketing data to simulate business performance and support analytical decision-making.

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
- **Android** delivers more installations and registrations at a lower installation cost than iOS.
- **12.01% of registrations** lack audience classification, limiting detailed customer targeting.

---

## 4. Power BI Dashboard

The screenshots below show the eight pages of the Midnight Arcade Power BI report. All pages show the full year 2026 unless a note says otherwise.

### Page 1 — Executive Marketing Overview

![Executive Marketing Overview](screenshots/marketing_analytics_1.png)

**Purpose:** Provides management with an overview of advertising expenditure, customer acquisition, conversion rates and marketing efficiency.

**Key Discovery:** Only 16.86% of clicks convert into installations across the full dataset, highlighting an important area for investigating customer acquisition performance.

*The screenshot has the DATE filter set to October (month 10), so its figures cover October only. The figures in the Executive Summary above cover the full year.*

**October against September:**

| Metric | October | Change from September |
|---|---:|---:|
| Advertising spend | A$2,994 | +5.63% |
| Impressions | 191,996 | +9.14% |
| Clicks | 4,240 | +6.67% |
| Installations | 729 | +11.13% |
| Registrations | 534 | +9.88% |

---

### Page 2 — Campaign Performance & Acquisition

![Campaign Performance and Acquisition](screenshots/marketing_analytics_2.png)

**Purpose:** Compares individual campaigns and marketing channels based on installations, registrations and conversion rates.

**Key Discovery:** Paid Search leads customer acquisition with 3,913 installations. Google Game Search is the strongest individual campaign by installation volume. These are full-year results.

*The screenshot has the DATE filter set to February (month 2), so its charts cover February only.*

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

Sydney generates the highest installation volume with 2,285 installations, while Perth achieves the lowest cost per registration at approximately A$5.52.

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

**Key Discovery:** Registrations peaked in August at 601. In December, spend fell 24.04% and registrations fell 21.58% compared with November.

**Business Insight:** Monthly monitoring allows management to identify declining efficiency, investigate unusual expenditure and adjust marketing activities earlier.

---

### Page 8 — Marketing Intelligence & Strategic Insights

![Marketing Intelligence and Strategic Insights](screenshots/marketing_analytics_8.png)

**Purpose:** Consolidates the analytical findings into practical business recommendations.

**Key Discovery:** The business has opportunities to improve acquisition efficiency through budget reallocation, campaign optimisation and platform prioritisation without necessarily increasing total marketing expenditure.

---

## 5. Business Recommendations

| Recommendation | Expected Business Benefit |
|---|---|
| Reallocate advertising expenditure from Paid Video towards Paid Search | Reduce inefficient advertising expenditure and potentially increase customer acquisition. |
| Scale Google Game Search and Google Visitor Retarget through controlled testing | Acquire more customers at a lower cost. |
| Prioritise Android acquisition tests while investigating iOS performance | Improve mobile marketing efficiency. |
| Investigate the low click-to-install conversion rate | Convert more interested customers into actual players. |
| Improve audience classification | Improve customer targeting and advertising relevance. |
| Establish monthly marketing performance reviews | Identify underperforming campaigns and respond earlier. |

### Potential Commercial Value — Budget Reallocation

The analysis identifies an opportunity to generate more installations without increasing the existing A$33,450 marketing expenditure.

A hypothetical reallocation of A$1,000 from Paid Video towards Paid Search demonstrates this opportunity.

| Metric | Paid Video | Paid Search |
|---|---:|---:|
| Advertising Budget | A$1,000 | A$1,000 |
| Cost per Install | A$14.50 | A$2.35 |
| Estimated Installations | 69 | 426 |

- **Potential additional installations:** Approximately 357
- **Additional marketing expenditure:** A$0

This scenario assumes unchanged acquisition costs and sufficient channel capacity. Actual results require controlled testing.

---

## 6. Commercial Results & Business Value

The analytical findings were translated into measurable commercial opportunities to help management understand the potential benefits of implementing the recommendations.

| Discovery | Business Capability Demonstrated | Quantifiable Business Benefit |
|---|---|---|
| Paid Video costs A$14.50 per installation compared with A$2.35 for Paid Search. | Identification of inefficient expenditure. | **357 potential additional installations.** Redirecting A$1,000 from Paid Video to Paid Search could generate approximately 426 installations instead of 69, without increasing advertising expenditure. |
| Paid Search generates 49.6% of installations using only 27.5% of the advertising budget. | Resource allocation and investment optimisation. | **253 potential additional installations.** Paid Search generates approximately 1.8 times the average installation output per advertising dollar. Redirecting A$1,000 from Paid Social to Paid Search could generate 253 additional installations within the existing budget. |
| Google Visitor Retarget achieves a cost per installation of A$1.76, compared with the overall average of A$4.24. | Campaign benchmarking and cost reduction. | **A$2,480 in potential savings per 1,000 installations.** Acquiring 1,000 installations would cost A$1,760 through Google Visitor Retarget instead of A$4,240 at the overall average acquisition cost. |
| 38,899 advertisement clicks did not convert into installations. | Customer acquisition and conversion analysis. | **1,470 potential additional installations and approximately 1,054 additional registrations.** Improving click-to-install conversion from 16.86% to 20%, while maintaining existing click volume and registration conversion rates, could generate these additional results. |
| Android generates installations at A$4.03 compared with A$4.56 for iOS. | Operational efficiency and platform benchmarking. | **A$530 in potential savings per 1,000 installations.** Acquiring 1,000 installations through Android would cost A$4,030 compared with A$4,560 through iOS, representing an approximately 11.6% reduction in acquisition costs. |
| 679 registrations lack audience classification. | Data quality management and customer intelligence. | **679 additional classifiable registrations.** Accurately resolving all missing classifications could increase audience classification coverage from 87.99% to 100%, supporting more informed customer targeting. The financial benefit cannot be quantified from the available data. |

### Commercial Value at a Glance

| Business Opportunity | Potential Benefit |
|---|---:|
| Paid Video to Paid Search budget reallocation | +357 installations per A$1,000 |
| Paid Social to Paid Search budget reallocation | +253 installations per A$1,000 |
| Google Visitor Retarget campaign optimisation | A$2,480 savings per 1,000 installations |
| Customer conversion improvement | +1,470 installations |
| Customer registration improvement | +1,054 registrations |
| Android platform prioritisation | A$530 savings per 1,000 installations |
| Audience data quality improvement | 679 additional classified registrations |

### Analytical Integrity & Disclaimer

All findings are derived from synthetic marketing data.

The quantified commercial benefits are hypothetical scenarios calculated using the documented marketing performance figures. They do not represent realised savings, additional revenue or achieved customer growth.

The scenarios assume:

- Unchanged customer acquisition costs.
- Sufficient campaign and platform capacity.
- Unchanged advertising click volume where applicable.
- Consistent installation-to-registration conversion rates.
- Accurate resolution of missing audience classifications.

Each scenario represents an independent business opportunity. The estimated benefits should not be added together, as some scenarios may overlap.

Actual commercial outcomes require controlled testing and real-world validation. Improving conversion rates may also require additional operational investment.

---

## 7. Dataset & Data Model

The project uses 10,000 synthetic marketing performance records covering 15 campaigns, four marketing channels and five Australian markets.

A star schema was developed using one fact table and five dimension tables.

![Power BI data model](screenshots/marketing_analytics_9.png)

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

Each fact table record represents a marketing performance observation rather than an individual customer.

---

## 8. Analytical Workflow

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

**SQL techniques:** Joins, aggregations, subqueries, CTEs, window functions, ranking, rolling averages, reporting views and a stored procedure.

### Power BI

- Power Query data cleaning and transformation.
- Dimensional modelling using a star schema.
- DAX measures and time intelligence.
- Interactive dashboards, slicers and navigation.
- Executive reporting and business performance monitoring.

### Data Quality

- Duplicate and missing value checks.
- Data-type validation and standardisation.
- Primary and foreign key validation.
- Numerical and financial data validation.
- Referential integrity checks.
- Metric reconciliation.

---

## 9. Tools & Technologies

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

## 10. Repository Files

| File | Description |
|---|---|
| `Fact_Marketing_10000_RAW.csv` | Original marketing dataset |
| `Dim_*.csv` | Five supporting dimension tables |
| [sweeps_db2.sql](sweeps_db2.sql) | Complete SQL analysis |
| [midnight_arcade_present_BI.pbix](midnight_arcade_present_BI.pbix) | Interactive Power BI report |
| [screenshots/](screenshots/) | Eight dashboard pages and the data model |
| [midnight_arcade_budget_estimator.html](midnight_arcade_budget_estimator.html) | Interactive budget estimator. Download it and open it in a browser |

To explore the project, download the PBIX file and open it using Power BI Desktop.

To reproduce the SQL analysis, open the SQL script in SQL Server Management Studio and update the source file paths to match your local environment.

---

## 11. Project Limitations

- The project uses synthetic marketing data for business analysis and scenario modelling.
- Dashboard screenshots may display rounded figures or filtered results that differ from the full dataset totals.
- Recommendations require real-world testing before implementation.
- Estimated acquisition improvements are hypothetical, not realised commercial results.
- Customer lifetime value, retention and profitability require additional customer and revenue data.

---

## 12. Conclusion

The Midnight Arcade project demonstrates how marketing data can be transformed into practical business intelligence that supports better commercial decisions.

The analysis identifies opportunities to improve advertising efficiency, reduce customer acquisition costs and make better use of existing marketing resources.

### Value Delivered to the Business

| Business Value | Description |
|---|---|
| Reduce Wasted Money | Identify advertising activities that deliver insufficient results. |
| Acquire More Customers for Less | Identify opportunities to improve acquisition without increasing expenditure. |
| Better Decision-Making | Support marketing investment decisions with measurable evidence. |
| Save Time | Centralise marketing information and reduce manual reporting requirements. |
| Identify Problems Early | Monitor underperforming campaigns and emerging business opportunities. |

By combining SQL Server, Power Query, DAX and Power BI, the project delivers an integrated analytical solution that goes beyond reporting and supports business decision-making.

The findings provide a foundation for real-world marketing experiments and continuous performance improvement.

**The ultimate objective is to help the business save money, save time, make better decisions and grow more efficiently.**

---

## Author

**Shah Tahsin**

Business Analysis | Data Analytics | Business Intelligence

**Project:** Midnight Arcade — Virtual Escapes Gaming
