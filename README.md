Midnight Arcade | Marketing Analytics & Business Intelligence
Client: Virtual Escapes Gaming · Industry: Mobile gaming · Period: January–December 2026 (simulated)  
Project type: End-to-end SQL and Power BI analytics portfolio / pro bono client project
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927) ![Power BI](https://img.shields.io/badge/Power%20BI-Business%20Intelligence-F2C811) ![DAX](https://img.shields.io/badge/DAX-Measures-9747FF) ![Data](https://img.shields.io/badge/Data-Synthetic-168AAD)
1. Project overview
Midnight Arcade is a marketing intelligence solution designed to evaluate the acquisition performance of a mobile game across Australian markets. The project transforms raw marketing records into validated analytical datasets, reusable SQL reporting views and an interactive eight-page Power BI report.
The objective is to support evidence-based decisions about advertising allocation, campaign effectiveness, acquisition costs, geographic performance, platform performance and audience targeting.
> **Data disclosure:** This project uses synthetic marketing data and targeting personas. Results represent simulated business scenarios, not actual advertising outcomes or observed player demographics. The reporting period is the 2026 calendar year, labelled FY2026 in the project.
2. Business questions
How effectively does advertising convert impressions into clicks, installs and registrations?
Which campaigns and marketing channels generate the strongest acquisition outcomes at the lowest cost?
Which Australian cities and mobile platforms offer the strongest acquisition efficiency?
How do simulated audience segments differ in performance?
How does marketing efficiency change over time, relative to benchmarks?
Where should management test budget reallocation and campaign optimisation?
3. Executive performance summary
The following figures were recalculated directly from the supplied CSV files, after removing currency symbols and labels from advertising spend.
Key performance indicator	Result
Total advertising spend	A$33,450.00
Total impressions	2,085,345
Total clicks	46,786
Total installs	7,887
Total attributed registrations	5,652
Total waitlist signups	479
Click-through rate	2.24%
Click-to-install rate	16.86%
Install-to-registration rate	71.66%
Click-to-registration rate	12.08%
Cost per click	A$0.71
Cost per install	A$4.24
Cost per registration	A$5.92
4. Key findings and strategic recommendations
Marketing channel	Advertising spend	Installs	Registrations	Cost per install
Paid Search	A$9,193.00	3,913	2,921	A$2.35
Paid Social	A$17,533.02	3,023	2,084	A$5.80
Creator Partnerships	A$1,676.30	603	439	A$2.78
Paid Video	A$5,047.68	348	208	A$14.50
Paid Search leads acquisition. It delivers the highest install volume and lowest channel-level cost per install. Test incremental budget shifts from Paid Video towards Paid Search while monitoring marginal acquisition cost.
Google campaigns demonstrate strong performance. Google Game Search delivers 1,660 installs, the highest campaign volume. Google Visitor Retarget delivers 904 installs at A$1.76 per install, the lowest cost among campaigns with installs. Prioritise controlled scaling tests rather than assuming historical efficiency will persist.
Android leads platform acquisition. Android generates 4,736 installs and 3,425 registrations, compared with 3,151 installs and 2,227 registrations for iOS. Android also has a lower cost per install (A$4.03 versus A$4.56). Test Android expansion and investigate iOS conversion friction.
Audience coverage requires care. Of 5,652 registrations, 679 are assigned to the unclassified audience (12.01%). Improve classification coverage before drawing detailed targeting conclusions.
These recommendations are hypotheses for controlled business experiments, not demonstrated causal effects or realised commercial improvements.
5. Technology stack
Technology	Application
Microsoft SQL Server / SSMS	Database creation, ingestion, cleaning, validation and business analysis
T-SQL	Joins, aggregations, CTEs, window functions and reporting views
Power BI Desktop	Semantic modelling, interactive dashboards and reporting
Power Query	Data preparation for the reporting model
DAX	Dynamic measures, acquisition metrics and time intelligence
CSV	Source data and reproducible analytical inputs
6. Data architecture
The dataset follows a dimensional star-schema design, with one marketing fact table and five supporting dimensions. Each fact row represents a marketing performance observation, not an individual player.
Table	Rows	Purpose	Key
`Fact_Marketing`	10,000	Marketing activity, spend and acquisition outcomes	`Marketing_Performance_ID`
`Dim_Date`	365	Calendar hierarchy and time intelligence	`Date_ID`
`Dim_Campaign`	15	Campaign names, types and channels	`Campaign_ID`
`Dim_Geography`	5	Perth, Sydney, Melbourne, Brisbane and Adelaide	`Country_ID`
`Dim_Platform`	2	Android and iOS	`Platform_ID`
`Dim_CustomerSegment`	61	Synthetic targeting personas, including unclassified audience	`CustomerSegment_ID`
```mermaid
erDiagram
    Dim_Date ||--o{ Fact_Marketing : Date_ID
    Dim_Campaign ||--o{ Fact_Marketing : Campaign_ID
    Dim_Geography ||--o{ Fact_Marketing : Country_ID
    Dim_Platform ||--o{ Fact_Marketing : Platform_ID
    Dim_CustomerSegment ||--o{ Fact_Marketing : CustomerSegment_ID
```
7. SQL development lifecycle
The SQL script is organised into seven analytical phases.
Phase	Scope	Techniques
1	Database setup and ingestion	`CREATE DATABASE`, `CREATE TABLE`, `BULK INSERT`, source reconciliation
2	Data cleaning and validation	Staging tables, duplicate checks, `TRIM`, `REPLACE`, `CASE`, `TRY_CAST`, `TRY_CONVERT`, key validation
3	Exploratory data analysis	`COUNT`, `DISTINCT`, `MIN`, `MAX`, `SUM`, `AVG`, `GROUP BY`, ranking
4	Data integration and metric construction	`INNER JOIN`, `LEFT JOIN`, `UNION ALL`, CTEs, calculated metrics
5	Business performance analysis	Segmentation, campaign comparisons, time series, financial efficiency and conversion diagnostics
6	Advanced analytical SQL	Window benchmarks, partitioned rankings, running totals, rolling averages, `LAG`, `LEAD`
7	Final validation and reporting	Data quality certification queries, reporting views and reconciliation
Data quality and governance
The script preserves raw landing tables and works with staging copies. It includes checks for duplicate identifiers, missing values, inconsistent categories, invalid numeric conversions, date formatting issues, hidden characters, orphaned dimension keys and reconciliation across reporting levels. Financial text values are cleaned and converted to `DECIMAL(18,4)`. Cost metrics are assessed in context, including records with no acquisition activity.
Reusable SQL reporting layer
The script defines six reporting views:
`dbo.vw_Executive_KPIs`
`dbo.vw_Campaign_Performance`
`dbo.vw_Channel_Performance`
`dbo.vw_Geography_Performance`
`dbo.vw_Platform_Performance`
`dbo.vw_CustomerSegment_Performance`
These views provide a reusable SQL reporting layer; the Power BI file is supplied separately and is not assumed to connect directly to these views.
8. Power BI report
The report contains eight analytical pages plus two DAX checking pages. The visual design uses a dark arcade-inspired palette, purple and cyan accents, page navigation and contextual slicers.
> The images below are **illustrative dashboard design references**, not verified exports of the final PBIX. Some labels, example values and prior-period comparisons differ from the actual source data. Use the executive summary above and the PBIX for analytical review.
Page 01 — Executive Marketing Overview
Executive KPIs, acquisition funnel and marketing cost efficiency.
Key discovery: A$33,450 in simulated advertising expenditure generated 7,887 installs and 5,652 registrations. The click-to-install conversion rate of 16.86% identifies a stage for further investigation.
![Page 1: Executive Marketing Overview](screenshots/marketing_analytics_1.png)
Page 02 — Campaign Performance & Acquisition
Campaign-level registrations, installs, click-through rates, conversion rates and performance matrix.
Key discovery: Paid Search led acquisition with 3,913 installs; Google Game Search was the highest-volume campaign with 1,660 installs.
![Page 2: Campaign Performance & Acquisition](screenshots/marketing_analytics_2.png)
Page 03 — Campaign Spending & Cost Efficiency
Advertising spend, cost per install, cost per registration, spending contribution and rankings.
Key discovery: Paid Search achieved A$2.35 per install versus A$14.50 for Paid Video. Google Visitor Retarget achieved the lowest campaign cost per install (A$1.76).
![Page 3: Campaign Spending & Cost Efficiency](screenshots/marketing_analytics_3.png)
Page 04 — Australian Geographic Performance
City-level acquisition, advertising spend, registration efficiency and geographic comparison.
Key discovery: Sydney led volume with 2,285 installs and 1,641 registrations; Perth achieved the lowest cost per registration (A$5.52).
![Page 4: Australian Geographic Performance](screenshots/marketing_analytics_4.png)
Page 05 — Mobile Platform Performance
Android and iOS acquisition, expenditure, installation costs and conversion rates.
Key discovery: Android generated 4,736 installs versus 3,151 for iOS, at a lower cost per install (A$4.03 versus A$4.56).
![Page 5: Mobile Platform Performance](screenshots/marketing_analytics_5.png)
Page 06 — Synthetic Audience Segment Analysis
Behaviour, age, gender, classification coverage and segment performance.
Key discovery: 679 registrations (12.01%) were unclassified, limiting confidence in granular targeting decisions. Personas are synthetic.
![Page 6: Synthetic Audience Segment Analysis](screenshots/marketing_analytics_6.png)
Page 07 — Marketing Trends & Time Intelligence
Monthly advertising spend, registrations, installs, month-over-month movement and cumulative expenditure.
Key discovery: July had the highest spend (A$3,578.29), while August led installs (844) and registrations (601). This supports monthly monitoring rather than relying solely on annual totals.
![Page 7: Marketing Trends & Time Intelligence](screenshots/marketing_analytics_7.png)
Page 08 — Marketing Intelligence & Strategic Insights
Spend versus installs, campaign efficiency, conversion performance, rankings and recommendations.
Key discovery: Test budget reallocation from Paid Video to Paid Search, controlled scaling of Google campaigns and Android acquisition, and improved audience classification. These are proposed experiments, not realised improvements.
![Page 8: Marketing Intelligence & Strategic Insights](screenshots/marketing_analytics_8.png)
9. DAX and metric methodology
Example measure definitions below show the calculation methodology for the portfolio; they are not a full extraction of the PBIX measure library.
```dax
Total Impressions = SUM(fact_marketing[Impressions])

Total Clicks = SUM(fact_marketing[Clicks])

Total Installs = SUM(fact_marketing[Installs])

Total Registrations = SUM(fact_marketing[Attributed_Registrations])

Total Advertising Spend = SUM(fact_marketing[Ad_Spend])

Click Through Rate = DIVIDE([Total Clicks], [Total Impressions])

Click to Install Rate = DIVIDE([Total Installs], [Total Clicks])

Install to Registration Rate = DIVIDE([Total Registrations], [Total Installs])

Cost Per Install = DIVIDE([Total Advertising Spend], [Total Installs])

Cost Per Registration = DIVIDE([Total Advertising Spend], [Total Registrations])
```
Rates and unit costs use ratios of aggregated totals rather than unweighted averages of row-level rates. Spend must be numeric before aggregation. Zero-denominator cases should remain blank unless a documented business rule specifies otherwise.
10. Repository structure
```text
Portfolio8_sweeps_midnight_arcade/
├── README.md
├── Fact_Marketing_10000_RAW.csv
├── Dim_Campaign.csv
├── Dim_CustomerSegment.csv
├── Dim_Date.csv
├── Dim_Geography.csv
├── Dim_Platform.csv
├── sweeps_db2.sql
├── midnight_arcade_present_BI.pbix
└── screenshots/
    ├── marketing_analytics_1.png
    ├── marketing_analytics_2.png
    ├── marketing_analytics_3.png
    ├── marketing_analytics_4.png
    ├── marketing_analytics_5.png
    ├── marketing_analytics_6.png
    ├── marketing_analytics_7.png
    └── marketing_analytics_8.png
```
11. Reproduce the project
Download or clone the repository.
Open the SQL script in SQL Server Management Studio.
Update the hard-coded `BULK INSERT` paths to point to your local source CSV files in the repository root. Ensure the SQL Server service can access those paths.
Execute the SQL phases in sequence in a fresh development database. Review each validation result before advancing; the script includes state-changing operations and is not certified as an idempotent deployment script.
Open the Power BI report in Power BI Desktop. Update source paths if needed, refresh the model and inspect the eight reporting pages and DAX checks.
Reconcile report metrics against the source totals and SQL reporting views. Review the customer-segment view's expected row count (60) against its actual output; the supplied dimension has 61 records including the unclassified category.
12. Skills demonstrated
Business requirements and marketing KPI definition
Relational database development and dimensional modelling
Data ingestion, cleansing, validation and reconciliation
Intermediate and advanced T-SQL analytical techniques
Campaign, customer, geographic and platform analysis
DAX calculation design and time intelligence
Interactive Power BI reporting and visual storytelling
Executive communication and evidence-based recommendations
13. Limitations
Synthetic data cannot establish real customer behaviour, campaign incrementality or commercial return on investment.
Prior-period comparisons must use a valid comparison period; the supplied source calendar covers 2026 only.
The illustrative dashboard images are not authoritative numerical outputs.
SQL Server execution and live Power BI refresh are not independently certified by this README review.
Author
Shah Tahsin — Business & Data Analytics Portfolio
Project: Midnight Arcade | Virtual Escapes Gaming
