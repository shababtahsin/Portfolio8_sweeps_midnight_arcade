/*
“I conducted an end-to-end SQL marketing analytics
project for a gaming business, covering data cleaning, validation, 
transformation and performance analysis.
I analysed 10,000 marketing records using SQL Server, 
CTEs and window functions to evaluate campaign conversions, 
customer segments and advertising efficiency.
My objective was to identify underperforming investments,
uncover growth opportunities and deliver actionable recommendations 
to improve marketing ROI.”
--MAIN FILE  


*/


-- 1.1 — CREATE DATABASE / USE
-- 1.1.1 — Create Database sweeps_db2
-- Task: Create a new database without affecting the original.
-- (We create a fresh workspace and leave the old one untouched.)

Create Database sweeps_db2;
Go

-- 1.1 — CREATE DATABASE / USE
-- 1.1.2 — Select the Database Using USE
-- Task: Activate sweeps_db2.
-- (Tell SQL Server which database we want to work inside.)

Use sweeps_db2 ;
Go

-- 1.1 — CREATE DATABASE / USE
-- 1.1.3 — Verify Database Context
-- Task: Confirm sweeps_db2 is the active database.
-- (Check that SQL Server is working inside our new database.)

Select DB_NAME() AS Active_Database;


-- 1.2 — CREATE TABLE / Data Types
-- 1.2.1 — Identify the Six Source Tables and Their Row Grain
-- Task: Document the six datasets and what each row represents.
-- (We label each table so we know exactly what one row means.)

/*We determine row grain by identifying what makes one record unique in each table.
Table	Unique identifier	Row grain
Dim_Campaign	Campaign_ID	One campaign
Dim_CustomerSegment	CustomerSegment_ID	One customer segment
Dim_Date	Date_ID	One calendar date
Dim_Geography	Country_ID	One geographic market
Dim_Platform	Platform_ID	One platform
Fact_Marketing	Marketing_Performance_ID	One marketing performance record

How did we decide?
1. Understand: What does the table store?
2. Identify: Which column is intended to uniquely identify each record?
3. Verify: Check whether that identifier is unique and non-NULL.
4. Define: Describe what one row represents.
Important: Row grain is not a column itself. It describes the meaning of a row. The primary key identifies that row.

For example, Campaign_ID = 3 identifies a particular campaign, so the intended grain of Dim_Campaign is one campaign per row.

Memory formula: TABLE PURPOSE → UNIQUE KEY → ROW GRAIN → VERIFY. ⚔️ */

-- 1.2 — CREATE TABLE / Data Types
-- 1.2.1 — Identify the Six Source Tables and Their Row Grain
-- Task: Document the six datasets and what each row represents.
-- (We label each table so we know exactly what one row means.)



SELECT 'Dim_Campaign' AS Table_Name, 'One Campaign' AS Row_Grain
UNION ALL
SELECT 'Dim_CustomerSegment', 'One Customer Segment'
UNION ALL
SELECT 'Dim_Date', 'One Calendar Date'
UNION ALL
SELECT 'Dim_Geography', 'One Geographic Market'
UNION ALL
SELECT 'Dim_Platform', 'One Platform'
UNION ALL
SELECT 'Fact_Marketing', 'One Marketing Performance Record';

-- 1.2 — CREATE TABLE / Data Types
-- 1.2.2 — Define Column Names and SQL Data Types
-- Task: Inspect the columns and data types in our new database.
-- (We check what columns already exist before deciding how to build our tables.)

Select 
Table_Name,
Column_Name,
Data_Type
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 1.2 — CREATE TABLE / Data Types
-- 1.2.3 — Identify Expected Primary and Foreign Keys
-- Task: Document the unique keys and relationships of our six tables.
-- (Primary keys identify rows; foreign keys connect tables together.)

SELECT 'Dim_Campaign' AS Table_Name, 'Campaign_ID' AS Primary_Key, 'None' AS Foreign_Keys
UNION ALL
SELECT 'Dim_CustomerSegment', 'CustomerSegment_ID', 'None'
UNION ALL
SELECT 'Dim_Date', 'Date_ID', 'None'
UNION ALL
SELECT 'Dim_Geography', 'Country_ID', 'None'
UNION ALL
SELECT 'Dim_Platform', 'Platform_ID', 'None'
UNION ALL
SELECT 'Fact_Marketing', 'Marketing_Performance_ID',
       'Date_ID, Campaign_ID, Country_ID, Platform_ID, CustomerSegment_ID';


-- FOREIGN KEY (FK):
-- A foreign key is a column that connects one table to another
-- by referencing a Primary Key (or another unique key) in that table.
-- Example: Fact_Marketing.Campaign_ID references Dim_Campaign.Campaign_ID.
-- This lets us JOIN marketing records with their campaign details.
-- Memory Rule: PRIMARY KEY = Identifies a row; FOREIGN KEY = Connects tables.


/*
SQL SERVER DATA TYPES — REFERENCE CHEAT SHEET

1. INTEGER TYPES
BIT             — Stores 0, 1, or NULL. Example: 1
TINYINT         — Whole numbers 0 to 255. Example: 200
SMALLINT        — Whole numbers -32,768 to 32,767. Example: 1500
INT             — Whole numbers up to approximately ±2.1 billion. Example: 10000
BIGINT          — Very large whole numbers. Example: 9000000000

2. DECIMAL & NUMERIC TYPES
DECIMAL(18,4)   — Exact decimal number with 18 digits, 4 after decimal. Example: 125.4567
NUMERIC(10,2)   — Same as DECIMAL, with specified precision. Example: 1250.75
FLOAT           — Approximate floating-point number. Example: 3.14159265
REAL            — Lower-precision approximate floating-point number. Example: 3.14
MONEY           — Currency-style fixed-scale number. Example: 1599.99
SMALLMONEY      — Currency-style number with a smaller range. Example: 49.95

3. TEXT / STRING TYPES
CHAR(10)        — Fixed-length non-Unicode text. Example: 'AU'
VARCHAR(50)     — Variable-length non-Unicode text. Example: 'Google Ads'
VARCHAR(MAX)    — Large non-Unicode text. Example: 'Long description...'
NCHAR(10)       — Fixed-length Unicode text. Example: N'Hello'
NVARCHAR(100)   — Variable-length Unicode text. Example: N'Sydney'
NVARCHAR(MAX)   — Large Unicode text. Example: N'Long description...'

4. DATE & TIME TYPES
DATE            — Stores calendar date only. Example: '2026-11-15'
TIME            — Stores time only. Example: '14:30:00'
DATETIME        — Stores date and time. Example: '2026-11-15 14:30:00'
DATETIME2       — Stores date and time with greater precision. Example: '2026-11-15 14:30:00.1234567'
SMALLDATETIME   — Stores date and time to the minute. Example: '2026-11-15 14:30'
DATETIMEOFFSET  — Stores date, time, and UTC offset. Example: '2026-11-15 14:30:00 +08:00'

5. BINARY TYPES
BINARY(4)       — Fixed-length binary data. Example: 0x12345678
VARBINARY(50)   — Variable-length binary data. Example: 0xABCDEF
VARBINARY(MAX)  — Large binary data. Example: File contents

6. OTHER SQL SERVER TYPES
UNIQUEIDENTIFIER — Stores a GUID. Example: '550e8400-e29b-41d4-a716-446655440000'
XML              — Stores XML documents. Example: '<Campaign>Google</Campaign>'
ROWVERSION       — Auto-generated binary version for detecting row changes.
SQL_VARIANT      — Stores values of different supported SQL types. Example: 42

7. SPECIALISED TYPES
GEOGRAPHY        — Stores geographic locations. Example: GPS coordinates
GEOMETRY         — Stores spatial shapes. Example: Polygon
HIERARCHYID      — Stores hierarchical positions. Example: Organisation tree

-------------------------------------------------------
MOST IMPORTANT FOR MIDNIGHT ARCADE
-------------------------------------------------------
INT             → IDs and whole-number counts
VARCHAR         → Text and raw CSV values
NVARCHAR        → Unicode text and categories
DECIMAL(18,4)   → Advertising costs and financial metrics
DATE            → Calendar dates
DATETIME2       → Date and time when needed
BIT             → True/false-style flags (0 or 1)

MEMORY RULE:
INT = Whole numbers
DECIMAL = Exact decimal numbers
VARCHAR = Text
NVARCHAR = Unicode text
DATE = Calendar date
BIT = 0 or 1
*/

-- 1.2 — CREATE TABLE / Data Types
-- 1.2.4 — Create Raw Landing Tables 
-- Task: Create the first table to receive campaign CSV data.
-- (We build an empty table to hold our campaign records.)

CREATE TABLE Dim_Campaign (
    Campaign_ID       VARCHAR(50),
    Campaign_Name     NVARCHAR(255),
    Campaign_Type     NVARCHAR(100),
    Marketing_Channel NVARCHAR(100),
    Scenario_ID       VARCHAR(50),
    Start_Date        VARCHAR(50),
    End_Date          VARCHAR(50)
);

CREATE TABLE Dim_CustomerSegment (
    CustomerSegment_ID VARCHAR(50),
    Behaviour_Segment  NVARCHAR(100),
    Gender             NVARCHAR(50),
    Age_Group          NVARCHAR(50),
    Segment_Source     NVARCHAR(100)
);


CREATE TABLE Dim_Date (
    Date_ID    VARCHAR(50),
    Full_Date  VARCHAR(50),
    Year       INT,
    Quarter    VARCHAR(20),
    Month      INT,
    Day        INT,
    Day_Name   NVARCHAR(50)
);

CREATE TABLE Dim_Geography (
    Country_ID   VARCHAR(50),
    Country      NVARCHAR(100),
    Region       NVARCHAR(100),
    City         NVARCHAR(100),
    Market_Group NVARCHAR(100)
);


CREATE TABLE Dim_Platform (
    Platform_ID   VARCHAR(50),
    Platform_Name NVARCHAR(100),
    Device_Type   NVARCHAR(100),
    OS_Family     NVARCHAR(100),
    Store         NVARCHAR(100)
);


CREATE TABLE Fact_Marketing (
    Marketing_Performance_ID VARCHAR(50),
    Date_ID                  VARCHAR(50),
    Campaign_ID              VARCHAR(50),
    Country_ID               VARCHAR(50),
    Platform_ID              VARCHAR(50),
    CustomerSegment_ID       VARCHAR(50),
    Impressions              INT,
    Clicks                   INT,
    Installs                 INT,
    Attributed_Registrations INT,
    Waitlist_Signups         INT,
    Cost_Per_Click           VARCHAR(50),
    Cost_Per_Install         VARCHAR(50),
    Cost_Per_Acquisition     VARCHAR(50),
    Ad_Spend                 VARCHAR(50),
    Ad_Spend_Provenance      NVARCHAR(100)
);

-- 1.2 — CREATE TABLE / Data Types
-- 1.2.4 — Verify All Six Landing Tables
-- Task: Confirm all six tables exist and contain zero records.
-- (Check that our six empty containers are ready for CSV data.)

SELECT 'Dim_Campaign' AS Table_Name, COUNT(*) AS Total_Rows FROM Dim_Campaign
UNION ALL
SELECT 'Dim_CustomerSegment', COUNT(*) FROM Dim_CustomerSegment
UNION ALL
SELECT 'Dim_Date', COUNT(*) FROM Dim_Date
UNION ALL
SELECT 'Dim_Geography', COUNT(*) FROM Dim_Geography
UNION ALL
SELECT 'Dim_Platform', COUNT(*) FROM Dim_Platform
UNION ALL
SELECT 'Fact_Marketing', COUNT(*) FROM Fact_Marketing;



-- 1.3 — BULK INSERT / CSV Import
-- 1.3.1 — Import all tables
-- Task: Load campaign records from CSV into SQL Server.
-- (We fill our empty campaign table with the CSV records.)

BULK INSERT Dim_Campaign
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Campaign.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);

BULK INSERT Dim_Date
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Date.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);


BULK INSERT Dim_Geography
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Geography.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);


BULK INSERT Dim_Platform
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Platform.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);

BULK INSERT Fact_Marketing
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Fact_Marketing_10000_RAW.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);

BULK INSERT Dim_CustomerSegment
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_CustomerSegment.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);


-- 1.3 — BULK INSERT / CSV Import
-- 1.3.3 — Check Import Errors and Column Mapping
-- Task: Verify imported records and inspect their column values.
-- (We check that the CSV data landed in the correct places.)

SELECT TOP 5 *
FROM Dim_Campaign;

SELECT TOP 5 *
FROM Dim_CustomerSegment;

SELECT TOP 5 *
FROM Dim_Date;

SELECT TOP 5 *
FROM Dim_Geography;

SELECT TOP 5 *
FROM Dim_Platform;

SELECT TOP 5 *
FROM Fact_Marketing;



-- 1.4 — SELECT TOP / Initial Inspection
-- 1.4.2 — Compare Actual Columns With Source Schema
-- Task: Inspect column names, data types, and column order across all six tables.
-- (We check that every table has the correct columns in the correct places.)

SELECT TABLE_NAME, ORDINAL_POSITION AS Column_No,
       COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Dim_Campaign', 'Dim_CustomerSegment',
                     'Dim_Date', 'Dim_Geography',
                     'Dim_Platform', 'Fact_Marketing')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 1.4 — SELECT TOP / Initial Inspection
-- 1.4.3 — Inspect Representative Distinct Values
-- Task: Identify the different business categories in our dimension tables.
-- (We check which campaigns, customer groups, cities, and platforms exist.)

SELECT DISTINCT Campaign_Type, Marketing_Channel
FROM Dim_Campaign;

SELECT DISTINCT Behaviour_Segment, Gender, Age_Group
FROM Dim_CustomerSegment;

SELECT DISTINCT City, Region
FROM Dim_Geography;

SELECT DISTINCT Platform_Name, Device_Type
FROM Dim_Platform;


SELECT DISTINCT Quarter, Month
FROM Dim_Date
ORDER BY Month;

-- 1.5 — COUNT / UNION ALL / CTE
-- 1.5.1 — Count Records Across All Six Datasets
-- Task: Count the total records in each imported table.
-- (We count how many rows are inside each of our six tables.)

Select COUNT(*) AS total_rows from Dim_Campaign;
Select COUNT(*) as total_rows from Dim_CustomerSegment;
Select COUNT(*) as total_rows from Dim_Date;
Select COUNT(*) as total_rows from Dim_Geography;
Select COUNT(*) as total_rows from Dim_Platform;
Select COUNT(*) as total_rows from Fact_Marketing;


-- 1.5 — COUNT / UNION ALL / CTE
-- 1.5.2 — Consolidate Table Counts Using UNION ALL
-- Task: Display row counts for all six tables in one result.
-- (We combine six separate counts into one easy-to-read table.)

SELECT 'Dim_Campaign' AS Table_Name, COUNT(*) AS Total_Rows FROM Dim_Campaign
UNION ALL
SELECT 'Dim_CustomerSegment', COUNT(*) FROM Dim_CustomerSegment
UNION ALL
SELECT 'Dim_Date', COUNT(*) FROM Dim_Date
UNION ALL
SELECT 'Dim_Geography', COUNT(*) FROM Dim_Geography
UNION ALL
SELECT 'Dim_Platform', COUNT(*) FROM Dim_Platform
UNION ALL
SELECT 'Fact_Marketing', COUNT(*) FROM Fact_Marketing; 

--!!! Discrepancy 

-- 1.5 — COUNT / UNION ALL / CTE
-- 1.5.3 — Investigate Geography Row Count
-- Task: Check whether geographic records were imported twice.
-- (We count how many times each geographic ID appears.)

SELECT Country_ID, COUNT(*) AS Record_Count
FROM Dim_Geography
GROUP BY Country_ID
ORDER BY Country_ID;

--fix 
-- 1.5 — COUNT / UNION ALL / CTE
-- 1.5.3 — Correct Duplicate Geography Import
-- Task: Empty the duplicated table and reload the CSV once.
-- (We empty the box and refill it with the correct five records.)

TRUNCATE TABLE Dim_Geography;

BULK INSERT Dim_Geography
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Geography.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a'
);

SELECT COUNT(*) AS Total_Rows
FROM Dim_Geography;

-- 1.5 — COUNT / UNION ALL / CTE
-- 1.5.3 — Compare Counts Against CSV Source Totals
-- Task: Verify all six imported tables match their expected CSV row counts.
-- (We compare how many rows we have with how many we should have.)

SELECT 'Dim_Campaign' AS Table_Name, 15 AS Expected, COUNT(*) AS Actual FROM Dim_Campaign
UNION ALL
SELECT 'Dim_CustomerSegment', 61, COUNT(*) FROM Dim_CustomerSegment
UNION ALL
SELECT 'Dim_Date', 365, COUNT(*) FROM Dim_Date
UNION ALL
SELECT 'Dim_Geography', 5, COUNT(*) FROM Dim_Geography
UNION ALL
SELECT 'Dim_Platform', 2, COUNT(*) FROM Dim_Platform
UNION ALL
SELECT 'Fact_Marketing', 10000, COUNT(*) FROM Fact_Marketing;





-- 2.1 — SELECT INTO / Staging Tables
-- 2.1.1 — Identify Source and Staging Tables
-- Task: Document the six original tables and their staging copies.
-- (We identify the originals and name the copies we'll clean.)

SELECT 'Dim_Campaign' AS Source_Table, 'Dim_Campaign_Staging' AS Staging_Table
UNION ALL
SELECT 'Dim_CustomerSegment', 'Dim_CustomerSegment_Staging'
UNION ALL
SELECT 'Dim_Date', 'Dim_Date_Staging'
UNION ALL
SELECT 'Dim_Geography', 'Dim_Geography_Staging'
UNION ALL
SELECT 'Dim_Platform', 'Dim_Platform_Staging'
UNION ALL
SELECT 'Fact_Marketing', 'Fact_Marketing_Staging';


-- 2.1 — SELECT INTO / Staging Tables
-- 2.1.2 — Create All Six Staging Tables
-- Task: Copy all six raw tables into separate staging tables.
-- (We make working copies so our original data stays untouched.)

SELECT * INTO Dim_Campaign_Staging FROM Dim_Campaign;

SELECT * INTO Dim_CustomerSegment_Staging FROM Dim_CustomerSegment;

SELECT * INTO Dim_Date_Staging FROM Dim_Date;

SELECT * INTO Dim_Geography_Staging FROM Dim_Geography;

SELECT * INTO Dim_Platform_Staging FROM Dim_Platform;

SELECT * INTO Fact_Marketing_Staging FROM Fact_Marketing;


-- 2.1 — SELECT INTO / Staging Tables
-- 2.1.3 — Verify Copied Record Counts
-- Task: Compare original and staging table row counts.
-- (We check that every working copy contains the same number of rows as its original.)

SELECT 'Dim_Campaign' AS Table_Name,
       (SELECT COUNT(*) FROM Dim_Campaign) AS Source_Rows,
       COUNT(*) AS Staging_Rows FROM Dim_Campaign_Staging
UNION ALL
SELECT 'Dim_CustomerSegment', (SELECT COUNT(*) FROM Dim_CustomerSegment),
       COUNT(*) FROM Dim_CustomerSegment_Staging
UNION ALL
SELECT 'Dim_Date', (SELECT COUNT(*) FROM Dim_Date),
       COUNT(*) FROM Dim_Date_Staging
UNION ALL
SELECT 'Dim_Geography', (SELECT COUNT(*) FROM Dim_Geography),
       COUNT(*) FROM Dim_Geography_Staging
UNION ALL
SELECT 'Dim_Platform', (SELECT COUNT(*) FROM Dim_Platform),
       COUNT(*) FROM Dim_Platform_Staging
UNION ALL
SELECT 'Fact_Marketing', (SELECT COUNT(*) FROM Fact_Marketing),
       COUNT(*) FROM Fact_Marketing_Staging;


-- 2.1 — SELECT INTO / Staging Tables
-- 2.1.4 — Preserve Source Integrity
-- Task: Protect our six original tables from cleaning operations.
-- (We clean the copies and leave the originals untouched.)

-- RULE: Never UPDATE, DELETE, or TRUNCATE raw source tables.
-- All cleaning operations must target the six staging tables.
-- Source and staging row counts were verified in 2.1.3.


-- 2.2 — CTE + ROW_NUMBER() / Identify Duplicates
-- 2.2.1 — Identify Expected Unique Identifiers
-- Task: Identify the primary key column for each staging table.
-- (We identify which column should give every row its own unique ID.)

SELECT 'Dim_Campaign_Staging' AS Table_Name, 'Campaign_ID' AS Unique_ID
UNION ALL
SELECT 'Dim_CustomerSegment_Staging', 'CustomerSegment_ID'
UNION ALL
SELECT 'Dim_Date_Staging', 'Date_ID'
UNION ALL
SELECT 'Dim_Geography_Staging', 'Country_ID'
UNION ALL
SELECT 'Dim_Platform_Staging', 'Platform_ID'
UNION ALL
SELECT 'Fact_Marketing_Staging', 'Marketing_Performance_ID';


-- 2.2 — CTE + ROW_NUMBER() / Identify Duplicates
-- 2.2.2 — PARTITION BY / Group Repeated Identifiers
-- Task: Group records sharing the same Campaign_ID.
-- (We put records with matching IDs into the same group.count how many campaign_id)

SELECT Campaign_ID,
       COUNT(*) OVER(PARTITION BY Campaign_ID) AS ID_Count
FROM Dim_Campaign_Staging
ORDER BY Campaign_ID;


/*
SELECT Campaign_ID,
       COUNT(*) OVER() AS Total_Rows
FROM Dim_Campaign_Staging
ORDER BY Campaign_ID; */ 


-- 2.2 — CTE + ROW_NUMBER() / Identify Duplicates
-- 2.2.3 — Assign ROW_NUMBER()
-- Task: Number records within each Campaign_ID group.
-- (We give matching IDs numbers 1, 2, 3 so duplicates are easy to spot.)

SELECT Campaign_ID,
       ROW_NUMBER() OVER(PARTITION BY Campaign_ID ORDER BY Campaign_ID) AS Row_Num
FROM Dim_Campaign_Staging;



-- 2.2 — CTE + ROW_NUMBER() / Identify Duplicates
-- 2.2.4 — Identify Duplicate Records Across All Six Tables
-- Task: Count repeated primary keys in every staging table.
-- (We check whether any table has ID numbers used more than once.)

SELECT 'Dim_Campaign' AS Table_Name,
       COUNT(*) - COUNT(DISTINCT Campaign_ID) AS Duplicate_Count
FROM Dim_Campaign_Staging
UNION ALL
SELECT 'Dim_CustomerSegment', COUNT(*) - COUNT(DISTINCT CustomerSegment_ID)
FROM Dim_CustomerSegment_Staging
UNION ALL
SELECT 'Dim_Date', COUNT(*) - COUNT(DISTINCT Date_ID)
FROM Dim_Date_Staging
UNION ALL
SELECT 'Dim_Geography', COUNT(*) - COUNT(DISTINCT Country_ID)
FROM Dim_Geography_Staging
UNION ALL
SELECT 'Dim_Platform', COUNT(*) - COUNT(DISTINCT Platform_ID)
FROM Dim_Platform_Staging
UNION ALL
SELECT 'Fact_Marketing', COUNT(*) - COUNT(DISTINCT Marketing_Performance_ID)
FROM Fact_Marketing_Staging; 


-- 2.2 — CTE + ROW_NUMBER() / Identify Duplicates
-- 2.2.5 — Investigate Identical or Conflicting Duplicates
-- Task: Check whether repeated Campaign_ID values have different campaign details.
-- (If two rows share an ID, we check whether their other information matches.)

SELECT Campaign_ID,
       COUNT(*) AS Total_Rows,
       COUNT(DISTINCT Campaign_Name) AS Different_Names,
       COUNT(DISTINCT Marketing_Channel) AS Different_Channels
FROM Dim_Campaign_Staging
GROUP BY Campaign_ID
HAVING COUNT(*) > 1;


-- 2.3 — CTE + DELETE / Remove Duplicates
-- 2.3.1 — Create a Duplicate-Identification CTE
-- Task: Find repeated Campaign_ID values.
-- (First number matching IDs, then show only extra copies.)

;WITH Duplicate_Check AS (
    SELECT Campaign_ID,
           ROW_NUMBER() OVER(PARTITION BY Campaign_ID ORDER BY Campaign_ID) AS Row_Num
    FROM Dim_Campaign_Staging
)
SELECT *
FROM Duplicate_Check
WHERE Row_Num > 1;

-- 2.4 — TRIM / UPPER / LOWER / Standardise Text
-- 2.4.1 — Inspect Distinct Text Values
-- Task: Check the different text categories across our five dimension tables.
-- (We look for different spellings, spaces, or names that shouldn't be there.)

SELECT DISTINCT Campaign_Type, Marketing_Channel FROM Dim_Campaign_Staging;

SELECT DISTINCT Behaviour_Segment, Gender, Age_Group, Segment_Source
FROM Dim_CustomerSegment_Staging;

SELECT DISTINCT Country, Region, City, Market_Group FROM Dim_Geography_Staging;

SELECT DISTINCT Platform_Name, Device_Type, OS_Family, Store FROM Dim_Platform_Staging;

SELECT DISTINCT Quarter, Day_Name FROM Dim_Date_Staging;

SELECT DISTINCT Ad_Spend_Provenance FROM Fact_Marketing_Staging;


 -- 2.4 — TRIM / UPPER / LOWER / Standardise Text
-- 2.4.2 — Detect Unnecessary Whitespace
-- Task: Check text columns across all six staging tables for extra spaces.
-- (We subtract the trimmed text size from the original to find unwanted spaces.)

SELECT 'Dim_Campaign' AS Table_Name, COUNT(*) AS Affected_Rows
FROM Dim_Campaign_Staging
WHERE DATALENGTH(Campaign_Name) - DATALENGTH(TRIM(Campaign_Name)) > 0
   OR DATALENGTH(Campaign_Type) - DATALENGTH(TRIM(Campaign_Type)) > 0
   OR DATALENGTH(Marketing_Channel) - DATALENGTH(TRIM(Marketing_Channel)) > 0
   OR DATALENGTH(Scenario_ID) - DATALENGTH(TRIM(Scenario_ID)) > 0

UNION ALL
SELECT 'Dim_CustomerSegment', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE DATALENGTH(Behaviour_Segment) - DATALENGTH(TRIM(Behaviour_Segment)) > 0
   OR DATALENGTH(Gender) - DATALENGTH(TRIM(Gender)) > 0
   OR DATALENGTH(Age_Group) - DATALENGTH(TRIM(Age_Group)) > 0
   OR DATALENGTH(Segment_Source) - DATALENGTH(TRIM(Segment_Source)) > 0

UNION ALL
SELECT 'Dim_Geography', COUNT(*)
FROM Dim_Geography_Staging
WHERE DATALENGTH(Country) - DATALENGTH(TRIM(Country)) > 0
   OR DATALENGTH(Region) - DATALENGTH(TRIM(Region)) > 0
   OR DATALENGTH(City) - DATALENGTH(TRIM(City)) > 0
   OR DATALENGTH(Market_Group) - DATALENGTH(TRIM(Market_Group)) > 0

UNION ALL
SELECT 'Dim_Platform', COUNT(*)
FROM Dim_Platform_Staging
WHERE DATALENGTH(Platform_Name) - DATALENGTH(TRIM(Platform_Name)) > 0
   OR DATALENGTH(Device_Type) - DATALENGTH(TRIM(Device_Type)) > 0
   OR DATALENGTH(OS_Family) - DATALENGTH(TRIM(OS_Family)) > 0
   OR DATALENGTH(Store) - DATALENGTH(TRIM(Store)) > 0

UNION ALL
SELECT 'Dim_Date', COUNT(*)
FROM Dim_Date_Staging
WHERE DATALENGTH(Quarter) - DATALENGTH(TRIM(Quarter)) > 0
   OR DATALENGTH(Day_Name) - DATALENGTH(TRIM(Day_Name)) > 0

UNION ALL
SELECT 'Fact_Marketing' AS Table_Name, COUNT(*) AS Affected_Rows
FROM Fact_Marketing_Staging
WHERE DATALENGTH(Ad_Spend_Provenance) - DATALENGTH(TRIM(Ad_Spend_Provenance)) > 0;

-- > 0 produces TRUE or FALSE for each row.
-- WHERE keeps only rows where the condition is TRUE.
-- COUNT(*) counts those rows, so we see 2,000 instead of TRUE.


-- 2.4 — TRIM / UPPER / LOWER / Standardise Text
-- 2.4.3 — Detect Inconsistent Character Casing
-- Task: Check whether Ad_Spend_Provenance contains inconsistent capital letters.
-- (We compare the original names with capitalised versions to spot differences.)

SELECT DISTINCT
    Ad_Spend_Provenance AS Original_Value,
    UPPER(TRIM(Ad_Spend_Provenance)) AS Standardised_Value
FROM Fact_Marketing_Staging
ORDER BY Original_Value;


-- The 2,000 comes from the PREVIOUS whitespace-check query.
-- It means 2,000 fact-table rows still contain extra spaces.
-- Your new UPPER(TRIM()) query has not been executed yet.
-- Highlight the new query and press Execute to see its results.
-- No data has been changed or cleaned yet.\


-- 2.4 — TRIM / UPPER / LOWER / Standardise Text
-- 2.4.4 — Apply Justified Text Corrections
-- Task: Standardise all non-NULL Ad_Spend_Provenance values.
-- (We give the four versions of the same description one clean name.)

UPDATE Fact_Marketing_Staging
SET Ad_Spend_Provenance = 'Scenario: incremental paid media (simulated)'
WHERE Ad_Spend_Provenance IS NOT NULL;

-- 2.4 — TRIM / UPPER / LOWER / Standardise Text
-- 2.4.5 — Verify Text Consistency
-- Task: Confirm all descriptions are standardised and extra spaces are gone.
-- (We check that every record has the same clean text.)

SELECT Ad_Spend_Provenance, COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging
GROUP BY Ad_Spend_Provenance;

SELECT COUNT(*) AS Remaining_Whitespace
FROM Fact_Marketing_Staging
WHERE DATALENGTH(Ad_Spend_Provenance) - DATALENGTH(TRIM(Ad_Spend_Provenance)) > 0;





-- Step 1: Discover existing values and their frequencies.
SELECT Ad_Spend_Provenance, COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging
GROUP BY Ad_Spend_Provenance;
go

SELECT DISTINCT Ad_Spend_Provenance
FROM Fact_Marketing_Staging;




-- ========================================
-- Important note
-- ========================================

/*
==========================================================
SQL TEMPLATE — STANDARDISE MULTIPLE TEXT CATEGORIES
==========================================================

PURPOSE:
Discover messy text values, identify their correct categories,
standardise them using CASE WHEN, and verify the results.

EXAMPLE CATEGORIES:
1. Paid Search
2. Paid Social
3. Paid Video

IMPORTANT:
This is a hypothetical learning template.
DO NOT execute the UPDATE on our actual Ad_Spend_Provenance data.

WORKFLOW:
INSPECT → COUNT → STANDARDISE → VERIFY
*/


-- ========================================================
-- CODE 1 — SELECT DISTINCT / Inspect Existing Values
-- ========================================================
-- Task: Discover the different text values in the column.
-- (We look at every different name without repeating identical names.)

SELECT DISTINCT Ad_Spend_Provenance
FROM Fact_Marketing_Staging;


-- ========================================================
-- CODE 2 — GROUP BY / Count Existing Values
-- ========================================================
-- Task: Count how many records contain each text value.
-- (We find each different name and count how many times it appears.)

SELECT Ad_Spend_Provenance, COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging
GROUP BY Ad_Spend_Provenance;


-- ========================================================
-- CODE 3 — UPDATE + CASE WHEN / Standardise Categories
-- ========================================================
-- Task: Convert messy category names into three standard names.
-- (We recognise each category and replace it with its correct name.)

/* TEMPLATE ONLY — NOT RUN. These names are not in this column.

UPDATE Fact_Marketing_Staging
SET Ad_Spend_Provenance =
    CASE
        WHEN UPPER(TRIM(Ad_Spend_Provenance)) = 'PAID SEARCH' THEN 'Paid Search'
        WHEN UPPER(TRIM(Ad_Spend_Provenance)) = 'PAID SOCIAL' THEN 'Paid Social'
        WHEN UPPER(TRIM(Ad_Spend_Provenance)) = 'PAID VIDEO' THEN 'Paid Video'
        ELSE Ad_Spend_Provenance
    END;
*/


-- ========================================================
-- CODE 4 — GROUP BY / Verify Standardised Categories
-- ========================================================
-- Task: Check the categories and record counts after cleaning.
-- (We confirm that our messy names have become the correct names.)

SELECT Ad_Spend_Provenance, COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging
GROUP BY Ad_Spend_Provenance;


/*
==========================================================
11-YEAR-OLD EXPLANATION
==========================================================

CODE 1 — DISTINCT
Shows every different text value in the selected column.

CODE 2 — GROUP BY + COUNT
Shows each different value and how many records contain it.
We use these results to decide which names need correcting.

CODE 3 — UPDATE + CASE WHEN
Checks each value against our chosen categories.
If it matches a condition, SQL replaces it with the clean name.
ELSE keeps values that do not match our conditions unchanged.

CODE 4 — VERIFY
Shows the values after cleaning and counts their records.
We check whether unwanted variations have disappeared.

==========================================================
IMPORTANT PROFESSIONAL RULES
==========================================================

1. Never invent category names without inspecting the data.
2. Define correct names using actual business rules.
3. Inspect records before updating them.
4. Preserve the original raw table.
5. Investigate unmatched values instead of assuming they are valid.
6. Always verify the results after UPDATE.

==========================================================
MEMORY FORMULA
==========================================================

DISTINCT → GROUP BY + COUNT → CASE WHEN + UPDATE → VERIFY

DISCOVER → UNDERSTAND → CORRECT → CHECK

NOTE:
For a shorter professional pipeline, CODE 1 is optional
because CODE 2 already displays every distinct value
alongside its count.

KEEP: CODE 2, CODE 3, CODE 4.
OPTIONAL: CODE 1.
==========================================================
*/




-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.1 — Define Valid Conditions
-- Task: Establish business rules before checking for invalid data.
-- (We decide what correct values look like before searching for mistakes.)

/*
VALIDATION RULES — MIDNIGHT ARCADE

1. PRIMARY KEY
   Marketing_Performance_ID → Positive, non-NULL, unique.

2. FOREIGN KEYS
   Date_ID, Campaign_ID, Country_ID,
   Platform_ID, CustomerSegment_ID
   → Positive, non-NULL, matching dimension records.

3. MARKETING ACTIVITY
   Impressions              → >= 0
   Clicks                   → >= 0
   Installs                 → >= 0
   Attributed_Registrations → >= 0
   Waitlist_Signups         → >= 0

4. FINANCIAL METRICS
   Ad_Spend             → Numeric and >= 0
   Cost_Per_Click       → Non-negative when defined.
   Cost_Per_Install     → Non-negative when defined.
   Cost_Per_Acquisition → Non-negative when defined.

5. CROSS-COLUMN VALIDATION
   CPC → Check against Ad_Spend and Clicks.
   CPI → Check against Ad_Spend and Installs.
   CPA → Check against Ad_Spend and Registrations.
   Zero denominators require special handling.

6. CLASSIFICATION
   VALID   → Passes the defined business rules.
   REVIEW  → Suspicious or missing information.
   INVALID → Confirmed violation of a business rule.

MEMORY RULE:
DEFINE RULES → DETECT ERRORS → INVESTIGATE → CORRECT → VERIFY

NOTE:
These are our initial validation rules.
Additional checks will depend on the actual data and business definitions.
No data is modified in this subtask.
okay we have some selected columns here , 1 line asnwer why not ALL COLUMNS?

Because 2.5 focuses on numeric values and IDs; all remaining columns will be checked 
separately for text, dates, data types, NULLs, and business rules.

*/


-- NEXT: 2.5.2 — Detect Invalid Values.
-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.2 — Detect Invalid Values
-- Task: Count negative marketing and financial values in the fact table.
-- (We check several columns together to find numbers that should never be negative.)

SELECT
    SUM(CASE WHEN Impressions < 0 THEN 1 ELSE 0 END) AS Invalid_Impressions,
    SUM(CASE WHEN Clicks < 0 THEN 1 ELSE 0 END) AS Invalid_Clicks,
    SUM(CASE WHEN Installs < 0 THEN 1 ELSE 0 END) AS Invalid_Installs,
    SUM(CASE WHEN Attributed_Registrations < 0 THEN 1 ELSE 0 END) AS Invalid_Registrations,
    SUM(CASE WHEN Waitlist_Signups < 0 THEN 1 ELSE 0 END) AS Invalid_Waitlist,
    SUM(CASE WHEN TRY_CAST(Ad_Spend AS DECIMAL(18,4)) < 0 THEN 1 ELSE 0 END) AS Invalid_Ad_Spend,
    SUM(CASE WHEN TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) < 0 THEN 1 ELSE 0 END) AS Invalid_CPC,
    SUM(CASE WHEN TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) < 0 THEN 1 ELSE 0 END) AS Invalid_CPI,
    SUM(CASE WHEN TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) < 0 THEN 1 ELSE 0 END) AS Invalid_CPA
FROM Fact_Marketing_Staging;

-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.3 — Cross-Check Related Fields
-- Task: Find suspicious relationships between marketing metrics.
-- (We check whether the numbers make sense when compared with each other.)

SELECT
    SUM(CASE WHEN Clicks > Impressions THEN 1 ELSE 0 END) AS Clicks_Exceed_Impressions,
    SUM(CASE WHEN Installs > Clicks THEN 1 ELSE 0 END) AS Installs_Exceed_Clicks,
    SUM(CASE WHEN Attributed_Registrations > Installs THEN 1 ELSE 0 END) AS Registrations_Exceed_Installs
FROM Fact_Marketing_Staging;


-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.4 — Isolate Questionable Records
-- Task: Display marketing records that violate our metric relationships.
-- (We separate suspicious rows so we can inspect them individually.)

 With invalid_records AS (
 Select Marketing_Performance_ID, Impressions, Clicks,
           Installs, Attributed_Registrations
FROM Fact_Marketing_Staging
   WHERE Clicks > Impressions
       OR Installs > Clicks
       OR Attributed_Registrations > Installs
)
Select * 
FROM invalid_records;
-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.5 — Apply Justified Updates
-- Task: Correct confirmed invalid marketing values when necessary.
-- (We fix bad numbers only after checking that they really are mistakes.)

/*
PRACTICE TEMPLATE — DO NOT EXECUTE
No invalid records were found in 2.5.2 or 2.5.3.
This example shows how an UPDATE would work if correction were justified.

UPDATE Fact_Marketing_Staging
SET Clicks = 0
WHERE Clicks < 0;

WARNING:
Setting negative clicks to zero is only an example.
In a real project, investigate the correct value before updating it.

PROFESSIONAL RULE:
No confirmed problem = No UPDATE required.

STATUS: SKIP EXECUTION.
*/


-- 2.5 — CTE + CASE + UPDATE / Correct Invalid Values
-- 2.5.6 — Verify Corrected Records
-- Task: Confirm no invalid marketing relationships remain.
-- (We check again to make sure our numbers follow the rules.)

SELECT
    SUM(CASE WHEN Clicks > Impressions THEN 1 ELSE 0 END) AS Invalid_Clicks,
    SUM(CASE WHEN Installs > Clicks THEN 1 ELSE 0 END) AS Invalid_Installs,
    SUM(CASE WHEN Attributed_Registrations > Installs THEN 1 ELSE 0 END) AS Invalid_Registrations
FROM  Fact_Marketing_Staging;





--Kernel 2.6 = Identify incorrect data types → Test → Clean → Convert → Verify.


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.1 — Inspect Existing Data Types
-- Task: Check the current data types of all six staging tables.
-- (We find out which columns store text, numbers, and dates.)

Select TABLE_NAME, COLUMN_NAME ,DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ( 'Dim_Campaign_Staging', 'Dim_CustomerSegment_Staging',
    'Dim_Date_Staging', 'Dim_Geography_Staging',
    'Dim_Platform_Staging', 'Fact_Marketing_Staging' )
ORDER BY TABLE_NAME,ordinal_position;     


--


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.2 — Identify Intended Data Types
-- Task: Document the correct data types for our marketing columns.
-- (We decide which columns should hold numbers, dates, or text.)

/*
COLUMN GROUP                  CURRENT TYPE      INTENDED TYPE

Primary / Foreign Keys        VARCHAR(50)       INT
Impressions                   INT               INT
Clicks                        INT               INT
Installs                      INT               INT
Attributed_Registrations      INT               INT
Waitlist_Signups              INT               INT

Ad_Spend                      VARCHAR(50)       DECIMAL(18,4)
Cost_Per_Click                VARCHAR(50)       DECIMAL(18,4)
Cost_Per_Install              VARCHAR(50)       DECIMAL(18,4)
Cost_Per_Acquisition          VARCHAR(50)       DECIMAL(18,4)

Dim_Campaign.Start_Date       VARCHAR(50)       DATE
Dim_Campaign.End_Date         VARCHAR(50)       DATE
Dim_Date.Full_Date            VARCHAR(50)       DATE

Names / Categories            NVARCHAR          NVARCHAR
Ad_Spend_Provenance           NVARCHAR(100)     NVARCHAR(100)

IMPORTANT:
1. These are intended types, not completed conversions.
2. Validate conversion success before changing any column.
3. Preserve NULLs when they represent genuinely undefined values.
4. Original raw tables remain untouched.

STATUS: DOCUMENTATION ONLY — NO EXECUTABLE SQL REQUIRED.
*/


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.3 — Verify Existing INT Columns
-- Task: Confirm five columns already use INT.
-- (Check that SQL stores these values as whole numbers.)

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Fact_Marketing_Staging'
AND COLUMN_NAME IN (
    'Impressions',
    'Clicks',
    'Installs',
    'Attributed_Registrations',
    'Waitlist_Signups'
)
ORDER BY ORDINAL_POSITION;

-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.3 — Detect Conversion Failures
-- Task: Count failed numeric and date conversions.
-- (Find values SQL cannot turn into numbers or dates.)

SELECT
    SUM(CASE
        WHEN TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL
        AND Ad_Spend IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Ad_Spend,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Click IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPC,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Install IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPI,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Acquisition IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPA
FROM Fact_Marketing_Staging;


SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DATE, Full_Date, 103) IS NULL
        AND Full_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Full_Date
FROM Dim_Date_Staging;


SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DATE, Start_Date, 103) IS NULL
        AND Start_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Start_Date,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, End_Date, 103) IS NULL
        AND End_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_End_Date
FROM Dim_Campaign_Staging;

-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.4 — Investigate Conversion Failures
-- Task: Inspect values that failed conversion.
-- (We look at the messy values to understand the problem.)
--o its the same code as 2.6.3 but this time we are just choosing 
--the top 10 from each tabel
SELECT DISTINCT TOP 10 Ad_Spend
FROM Fact_Marketing_Staging
WHERE TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL
  AND Ad_Spend IS NOT NULL;

SELECT DISTINCT TOP 10 Cost_Per_Click
FROM Fact_Marketing_Staging
WHERE TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL
  AND Cost_Per_Click IS NOT NULL;

SELECT DISTINCT TOP 10 Cost_Per_Install
FROM Fact_Marketing_Staging
WHERE TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL
  AND Cost_Per_Install IS NOT NULL;

SELECT DISTINCT TOP 10 Cost_Per_Acquisition
FROM Fact_Marketing_Staging
WHERE TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL
  AND Cost_Per_Acquisition IS NOT NULL;

SELECT DISTINCT End_Date
FROM Dim_Campaign_Staging
WHERE TRY_CONVERT(DATE, End_Date, 103) IS NULL
  AND End_Date IS NOT NULL;
  
  -- 2.6.4 — Investigate Conversion Failures
-- Task: Identify why financial values and dates failed conversion.

-- FINDING 1: FINANCIAL COLUMNS
-- Some values contain '$', such as '$0.64'.
-- SQL cannot directly convert these into DECIMAL.
-- Solution: Remove currency symbols before conversion.

-- FINDING 2: END_DATE
-- Five distinct date values failed conversion.
-- Solution: Investigate their format before converting.

-- NEXT: 2.6.5 — Clean Values Before Conversion.


 -- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.5 — Clean Values Before Conversion
-- Task: Remove currency formatting from four financial columns.
-- (We remove $ and AUD so SQL can read the numbers.)

UPDATE Fact_Marketing_Staging
SET
    Ad_Spend = TRIM(REPLACE(REPLACE(
        Ad_Spend, '$', ''), 'AUD', '')),

    Cost_Per_Click = TRIM(REPLACE(REPLACE(
        Cost_Per_Click, '$', ''), 'AUD', '')),

    Cost_Per_Install = TRIM(REPLACE(REPLACE(
        Cost_Per_Install, '$', ''), 'AUD', '')),

    Cost_Per_Acquisition = TRIM(REPLACE(REPLACE(
        Cost_Per_Acquisition, '$', ''), 'AUD', ''));


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.6 — Verify Cleaned Values
-- Task: Recheck financial conversion failures after cleaning.
-- (Confirm every non-NULL value can become a number.)

SELECT
    SUM(CASE
        WHEN TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL
        AND Ad_Spend IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Ad_Spend,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Click IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPC,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Install IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPI,

    SUM(CASE
        WHEN TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL
        AND Cost_Per_Acquisition IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_CPA
FROM Fact_Marketing_Staging;



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.7 — Convert Four Financial Columns to DECIMAL
-- Task: Permanently change financial columns to DECIMAL.
-- (Turn the cleaned text numbers into real numbers.)

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Ad_Spend DECIMAL(18,4) NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Cost_Per_Click DECIMAL(18,4) NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Cost_Per_Install DECIMAL(18,4) NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Cost_Per_Acquisition DECIMAL(18,4) NULL;
GO
-- (New batch, so SQL Server sees the new data types.)


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.8 — Verify Financial Data Types
-- Task: Confirm all four columns are DECIMAL.
-- (Check that SQL saved our new data types.)

SELECT COLUMN_NAME, DATA_TYPE,
       NUMERIC_PRECISION, NUMERIC_SCALE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Fact_Marketing_Staging'
AND COLUMN_NAME IN (
    'Ad_Spend',
    'Cost_Per_Click',
    'Cost_Per_Install',
    'Cost_Per_Acquisition'

);



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.9 — Investigate End_Date Conversion Failures
-- Task: Examine dates that failed conversion.
-- (Find out why these dates cannot become SQL dates.)

SELECT End_Date, COUNT(*) AS Failure_Count
FROM Dim_Campaign_Staging
WHERE TRY_CONVERT(DATE, End_Date, 103) IS NULL
  AND End_Date IS NOT NULL
GROUP BY End_Date
ORDER BY Failure_Count DESC;


-- 2.6.9 — Investigate End_Date Conversion Failures
-- STATUS: COMPLETE — 15 failed rows, 5 distinct values.

-- MY DISCOVERY:
-- TRY_CONVERT(DATE, End_Date, 103) failed for 15 rows.
-- GROUP BY revealed 5 different End_Date values.
-- DISTINCT values represent groups of repeated failures.

-- VERIFIED RESULTS:
-- 31/12/2026 = 11 failures
-- 30/06/2026 =  1 failure
-- 30/09/2026 =  1 failure
-- 30/11/2026 =  1 failure
-- 31/10/2026 =  1 failure
-- TOTAL      = 15 failures

-- WHAT HAPPENED:
-- SQL attempted to convert End_Date into DATE using style 103.
-- All 15 values returned NULL during TRY_CONVERT.
-- The original values were NOT NULL.
-- Therefore, SQL counted them as conversion failures.

-- IMPORTANT DISCOVERY:
-- All 5 distinct values appear to be valid DD/MM/YYYY dates.
-- Style 103 is designed to interpret DD/MM/YYYY dates.
-- Therefore, we cannot yet conclude these dates are invalid.
-- Hidden characters or formatting issues may be responsible.

-- CONCLUSION:
-- 2.6.9 identified WHICH dates failed conversion.
-- It has NOT identified WHY the conversions failed.
--failed trycovert hence cant become sql dates
-- KEEP:
-- Preserve the investigation and verified failure counts.

-- NEXT:
-- 2.6.10 — Investigate the underlying conversion problem.
-- Inspect the actual values before making corrections.
-- DO NOT UPDATE or ALTER the date columns yet.


/*
Imagine each character takes 1 byte in a simple VARCHAR example.
Text	    LEN (characters)	DATALENGTH (bytes)
'Apple'     	5	                    5
'Apple '	    5	                    6   
' Apple '	    6	                    7
'31/12/2026 '	10	                    11

Key distinction:
- LEN → Counts characters, excluding trailing spaces.
- DATALENGTH → Counts bytes, including trailing spaces. */


SELECT DISTINCT
    End_Date,
    LEN(End_Date) AS Character_Count,
    DATALENGTH(End_Date) AS Byte_Count,
    '[' + End_Date + ']' AS Visible_Date,
    TRY_CONVERT(DATE, TRIM(End_Date), 103)
        AS Trimmed_Conversion
FROM Dim_Campaign_Staging
WHERE TRY_CONVERT(DATE, End_Date, 103) IS NULL
  AND End_Date IS NOT NULL;


  
-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.11 — Identify Hidden Date Characters
-- Task: Identify the extra character in End_Date.
-- (Find the invisible character causing the problem.)

SELECT DISTINCT
    End_Date,
    LEN(End_Date) AS Character_Count,
    ASCII(RIGHT(End_Date, 1)) AS Last_Character_Code,
    ASCII(LEFT(End_Date, 1)) AS First_Character_Code
FROM Dim_Campaign_Staging
WHERE TRY_CONVERT(DATE, End_Date, 103) IS NULL
  AND End_Date IS NOT NULL;


  
-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.12 — Remove Hidden Characters from End_Date
-- Task: Remove carriage returns from affected dates.
-- (Delete the invisible character blocking conversion.)

UPDATE Dim_Campaign_Staging
SET End_Date = REPLACE(End_Date, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), End_Date) > 0;


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.13 — Verify End_Date Cleaning
-- Task: Check remaining characters and date failures.
-- (Make sure the hidden characters are gone.)

SELECT
    SUM(CASE
        WHEN CHARINDEX(CHAR(13), End_Date) > 0
        THEN 1 ELSE 0 END) AS Remaining_Characters,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, End_Date, 103) IS NULL
        AND End_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_End_Date
FROM Dim_Campaign_Staging;


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.13b — Remove the Same Hidden Character From the Other Tables
-- Task: Clean CHAR(13) from the last text column of four more tables.
-- (The CSV leaves it on the last column of every row, not only End_Date.)
-- TRIM() only removes spaces, so the 2.4 checks could not see it.
-- It also hid trailing spaces in 2.4.2: 4,000 rows had extra spaces, not 2,000.
-- Ad_Spend_Provenance is already clean because 2.4.4 replaced the whole value.

UPDATE Dim_CustomerSegment_Staging
SET Segment_Source = REPLACE(Segment_Source, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), Segment_Source) > 0;

UPDATE Dim_Date_Staging
SET Day_Name = REPLACE(Day_Name, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), Day_Name) > 0;

UPDATE Dim_Geography_Staging
SET Market_Group = REPLACE(Market_Group, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), Market_Group) > 0;

UPDATE Dim_Platform_Staging
SET Store = REPLACE(Store, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), Store) > 0;

-- Check: every count should be 0.
SELECT 'Dim_CustomerSegment' AS Table_Name, COUNT(*) AS Remaining_Characters
FROM Dim_CustomerSegment_Staging WHERE CHARINDEX(CHAR(13), Segment_Source) > 0
UNION ALL
SELECT 'Dim_Date', COUNT(*)
FROM Dim_Date_Staging WHERE CHARINDEX(CHAR(13), Day_Name) > 0
UNION ALL
SELECT 'Dim_Geography', COUNT(*)
FROM Dim_Geography_Staging WHERE CHARINDEX(CHAR(13), Market_Group) > 0
UNION ALL
SELECT 'Dim_Platform', COUNT(*)
FROM Dim_Platform_Staging WHERE CHARINDEX(CHAR(13), Store) > 0
UNION ALL
SELECT 'Fact_Marketing', COUNT(*)
FROM Fact_Marketing_Staging WHERE CHARINDEX(CHAR(13), Ad_Spend_Provenance) > 0;


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.14 — Verify All Three Date Columns
-- Task: Confirm dates are ready for conversion.
-- (Check all three date columns before changing types.)

SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DATE, Start_Date, 103) IS NULL
        AND Start_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Start_Date,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, End_Date, 103) IS NULL
        AND End_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_End_Date
FROM Dim_Campaign_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DATE, Full_Date, 103) IS NULL
        AND Full_Date IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Full_Date
FROM Dim_Date_Staging;


-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.15 — Convert Three Date Columns to DATE
-- Task: Permanently correct the date data types.
-- (Turn cleaned date text into real SQL dates.)

SET DATEFORMAT dmy;

ALTER TABLE Dim_Campaign_Staging
ALTER COLUMN Start_Date DATE NULL;

ALTER TABLE Dim_Campaign_Staging
ALTER COLUMN End_Date DATE NULL;

ALTER TABLE Dim_Date_Staging
ALTER COLUMN Full_Date DATE NULL;
GO
-- (New batch, so SQL Server sees the new data types.)




-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.16 — Verify Converted Date Columns
-- Task: Confirm date types and inspect stored dates.
-- (Make sure SQL now stores real calendar dates.)

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE (TABLE_NAME = 'Dim_Campaign_Staging'
       AND COLUMN_NAME IN ('Start_Date', 'End_Date'))
   OR (TABLE_NAME = 'Dim_Date_Staging'
       AND COLUMN_NAME = 'Full_Date')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT TOP 10 Start_Date, End_Date
FROM Dim_Campaign_Staging;

SELECT TOP 10 Full_Date
FROM Dim_Date_Staging;



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.17 — Inspect Primary and Foreign Key Data Types
-- Task: Check identifier column data types.
-- (See how SQL currently stores our table IDs.)

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Dim_Campaign_Staging',
    'Dim_CustomerSegment_Staging',
    'Dim_Date_Staging',
    'Dim_Geography_Staging',
    'Dim_Platform_Staging',
    'Fact_Marketing_Staging'
)
AND COLUMN_NAME LIKE '%ID'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.18 — Inspect Identifier Values
-- Task: Examine IDs across all six staging tables.
-- (Check whether our IDs contain numbers or text.)

SELECT TOP 5 Campaign_ID, Scenario_ID
FROM Dim_Campaign_Staging;

SELECT TOP 5 CustomerSegment_ID
FROM Dim_CustomerSegment_Staging;

SELECT TOP 5 Date_ID
FROM Dim_Date_Staging;

SELECT TOP 5 Country_ID
FROM Dim_Geography_Staging;

SELECT TOP 5 Platform_ID
FROM Dim_Platform_Staging;

SELECT TOP 5
    Marketing_Performance_ID, Date_ID,
    Campaign_ID, Country_ID,
    Platform_ID, CustomerSegment_ID
FROM Fact_Marketing_Staging;

-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.19 — Detect ID Conversion Failures
-- Task: Test 11 ID columns for INT conversion.
-- (Find IDs that SQL cannot turn into whole numbers.)

SELECT
    SUM(CASE
        WHEN TRY_CAST(Campaign_ID AS INT) IS NULL
        AND Campaign_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Campaign_ID,

    SUM(CASE
        WHEN TRY_CAST(Scenario_ID AS INT) IS NULL
        AND Scenario_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Scenario_ID
FROM Dim_Campaign_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CAST(CustomerSegment_ID AS INT) IS NULL
        AND CustomerSegment_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Segment_ID
FROM Dim_CustomerSegment_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CAST(Date_ID AS INT) IS NULL
        AND Date_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Date_ID
FROM Dim_Date_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CAST(Country_ID AS INT) IS NULL
        AND Country_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Country_ID
FROM Dim_Geography_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CAST(Platform_ID AS INT) IS NULL
        AND Platform_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Platform_ID
FROM Dim_Platform_Staging;

SELECT
    SUM(CASE
        WHEN TRY_CAST(Marketing_Performance_ID AS INT) IS NULL
        AND Marketing_Performance_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Performance_ID,

    SUM(CASE
        WHEN TRY_CAST(Date_ID AS INT) IS NULL
        AND Date_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Date_ID,

    SUM(CASE
        WHEN TRY_CAST(Campaign_ID AS INT) IS NULL
        AND Campaign_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Campaign_ID,

    SUM(CASE
        WHEN TRY_CAST(Country_ID AS INT) IS NULL
        AND Country_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Country_ID,

    SUM(CASE
        WHEN TRY_CAST(Platform_ID AS INT) IS NULL
        AND Platform_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Platform_ID,

    SUM(CASE
        WHEN TRY_CAST(CustomerSegment_ID AS INT) IS NULL
        AND CustomerSegment_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Failed_Segment_ID
FROM Fact_Marketing_Staging;




-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.20 — Check Identifier Formatting
-- Task: Find IDs with leading zeros.
-- (Make sure conversion won't remove important zeros.)

SELECT 'Campaign_ID' AS ID_Column,
       COUNT(*) AS Leading_Zero_Count
FROM Dim_Campaign_Staging
WHERE Campaign_ID LIKE '0%'

UNION ALL

SELECT 'CustomerSegment_ID', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE CustomerSegment_ID LIKE '0%'

UNION ALL

SELECT 'Date_ID', COUNT(*)
FROM Dim_Date_Staging
WHERE Date_ID LIKE '0%'

UNION ALL

SELECT 'Country_ID', COUNT(*)
FROM Dim_Geography_Staging
WHERE Country_ID LIKE '0%'

UNION ALL

SELECT 'Platform_ID', COUNT(*)
FROM Dim_Platform_Staging
WHERE Platform_ID LIKE '0%'

UNION ALL

SELECT 'Marketing_Performance_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Marketing_Performance_ID LIKE '0%';




-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.21 — Check Foreign Key Formatting
-- Task: Find foreign keys with leading zeros.
-- (Check that our linking IDs have no extra zeros.)

SELECT
    SUM(CASE WHEN Date_ID LIKE '0%'
        THEN 1 ELSE 0 END) AS Date_ID_Zeros,

    SUM(CASE WHEN Campaign_ID LIKE '0%'
        THEN 1 ELSE 0 END) AS Campaign_ID_Zeros,

    SUM(CASE WHEN Country_ID LIKE '0%'
        THEN 1 ELSE 0 END) AS Country_ID_Zeros,

    SUM(CASE WHEN Platform_ID LIKE '0%'
        THEN 1 ELSE 0 END) AS Platform_ID_Zeros,

    SUM(CASE WHEN CustomerSegment_ID LIKE '0%'
        THEN 1 ELSE 0 END) AS Segment_ID_Zeros
FROM Fact_Marketing_Staging;



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.22 — Verify Campaign ID Relationships
-- Task: Find Campaign_ID values without matching campaigns.
-- (Check that every campaign link points to a real campaign.)

SELECT COUNT(*) AS Orphan_Campaign_IDs
FROM Fact_Marketing_Staging AS f
LEFT JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID
WHERE c.Campaign_ID IS NULL
  AND f.Campaign_ID IS NOT NULL;



  
-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.23 — Verify Remaining Foreign Key Relationships
-- Task: Find unmatched IDs in four dimensions.
-- (Check that every linking ID has a matching record.)

SELECT
    SUM(CASE WHEN d.Date_ID IS NULL
        AND f.Date_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Orphan_Date_IDs,

    SUM(CASE WHEN g.Country_ID IS NULL
        AND f.Country_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Orphan_Country_IDs,

    SUM(CASE WHEN p.Platform_ID IS NULL
        AND f.Platform_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Orphan_Platform_IDs,

    SUM(CASE WHEN s.CustomerSegment_ID IS NULL
        AND f.CustomerSegment_ID IS NOT NULL
        THEN 1 ELSE 0 END) AS Orphan_Segment_IDs

FROM Fact_Marketing_Staging AS f
LEFT JOIN Dim_Date_Staging AS d
    ON f.Date_ID = d.Date_ID
LEFT JOIN Dim_Geography_Staging AS g
    ON f.Country_ID = g.Country_ID
LEFT JOIN Dim_Platform_Staging AS p
    ON f.Platform_ID = p.Platform_ID
LEFT JOIN Dim_CustomerSegment_Staging AS s
    ON f.CustomerSegment_ID = s.CustomerSegment_ID;


--This code ensures all four foreign keys in our marketing table match 
--existing records in their dimension tables,
--preventing broken relationships and inaccurate analysis. ⚔️



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.24 — Convert Dimension IDs to INT
-- Task: Change five dimension IDs to integers.
-- (Store numeric IDs as whole numbers instead of text.)

ALTER TABLE Dim_Campaign_Staging
ALTER COLUMN Campaign_ID INT NULL;

ALTER TABLE Dim_CustomerSegment_Staging
ALTER COLUMN CustomerSegment_ID INT NULL;

ALTER TABLE Dim_Date_Staging
ALTER COLUMN Date_ID INT NULL;

ALTER TABLE Dim_Geography_Staging
ALTER COLUMN Country_ID INT NULL;

ALTER TABLE Dim_Platform_Staging
ALTER COLUMN Platform_ID INT NULL;
GO
-- (New batch, so SQL Server sees the new data types.)



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.25 — Verify Converted Dimension IDs
-- Task: Confirm five dimension IDs are now INT.
-- (Check that SQL saved our new ID data types.)

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE
    (TABLE_NAME = 'Dim_Campaign_Staging'
     AND COLUMN_NAME = 'Campaign_ID')
 OR (TABLE_NAME = 'Dim_CustomerSegment_Staging'
     AND COLUMN_NAME = 'CustomerSegment_ID')
 OR (TABLE_NAME = 'Dim_Date_Staging'
     AND COLUMN_NAME = 'Date_ID')
 OR (TABLE_NAME = 'Dim_Geography_Staging'
     AND COLUMN_NAME = 'Country_ID')
 OR (TABLE_NAME = 'Dim_Platform_Staging'
     AND COLUMN_NAME = 'Platform_ID')
ORDER BY TABLE_NAME;



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.26 — Convert Fact Table IDs to INT
-- Task: Change six fact-table IDs to integers.
-- (Store our numeric IDs as whole numbers.)

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Marketing_Performance_ID INT NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Date_ID INT NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Campaign_ID INT NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Country_ID INT NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN Platform_ID INT NULL;

ALTER TABLE Fact_Marketing_Staging
ALTER COLUMN CustomerSegment_ID INT NULL;
GO
-- (New batch, so SQL Server sees the new data types.)



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.27 — Verify Converted Fact Table IDs
-- Task: Confirm six fact-table IDs are now INT.
-- (Check that SQL saved our new ID data types.)

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Fact_Marketing_Staging'
AND COLUMN_NAME IN (
    'Marketing_Performance_ID',
    'Date_ID',
    'Campaign_ID',
    'Country_ID',
    'Platform_ID',
    'CustomerSegment_ID'
)
ORDER BY ORDINAL_POSITION;



-- 2.6 — TRY_CAST / TRY_CONVERT / Correct Data Types
-- 2.6.28 — Final Consolidated Data-Type Audit
-- Task: Verify column types across all six tables.
-- (Check that every column has the right data type.)

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Dim_Campaign_Staging',
    'Dim_CustomerSegment_Staging',
    'Dim_Date_Staging',
    'Dim_Geography_Staging',
    'Dim_Platform_Staging',
    'Fact_Marketing_Staging'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;



-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.1 — Count NULL Values: Dim_Campaign
-- Task: Count missing values in each campaign column.
-- (Find out how many values are missing.)

SELECT
    COUNT(*) - COUNT(Campaign_ID) AS NULL_Campaign_ID,
    COUNT(*) - COUNT(Campaign_Name) AS NULL_Campaign_Name,
    COUNT(*) - COUNT(Campaign_Type) AS NULL_Campaign_Type,
    COUNT(*) - COUNT(Marketing_Channel) AS NULL_Channel,
    COUNT(*) - COUNT(Scenario_ID) AS NULL_Scenario_ID,
    COUNT(*) - COUNT(Start_Date) AS NULL_Start_Date,
    COUNT(*) - COUNT(End_Date) AS NULL_End_Date
FROM Dim_Campaign_Staging;



-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.2 — Count NULL Values: Dim_CustomerSegment
-- Task: Check missing values in customer segments.
-- (Count empty SQL NULL values in each column.)

SELECT
    COUNT(*) - COUNT(CustomerSegment_ID) AS NULL_Segment_ID,
    COUNT(*) - COUNT(Behaviour_Segment) AS NULL_Behaviour,
    COUNT(*) - COUNT(Gender) AS NULL_Gender,
    COUNT(*) - COUNT(Age_Group) AS NULL_Age_Group,
    COUNT(*) - COUNT(Segment_Source) AS NULL_Source
FROM Dim_CustomerSegment_Staging;



-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.3 — Count NULL Values: Dim_Date
-- Task: Count missing values in all date columns.
-- (Check if any calendar information is missing.)

SELECT
    COUNT(*) - COUNT(Date_ID) AS NULL_Date_ID,
    COUNT(*) - COUNT(Full_Date) AS NULL_Full_Date,
    COUNT(*) - COUNT(Year) AS NULL_Year,
    COUNT(*) - COUNT(Quarter) AS NULL_Quarter,
    COUNT(*) - COUNT(Month) AS NULL_Month,
    COUNT(*) - COUNT(Day) AS NULL_Day,
    COUNT(*) - COUNT(Day_Name) AS NULL_Day_Name
FROM Dim_Date_Staging;




-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.4 — Count NULL Values: Dim_Geography
-- Task: Count missing values in geography columns.
-- (Check if any location information is missing.)

SELECT
    COUNT(*) - COUNT(Country_ID) AS NULL_Country_ID,
    COUNT(*) - COUNT(Country) AS NULL_Country,
    COUNT(*) - COUNT(Region) AS NULL_Region,
    COUNT(*) - COUNT(City) AS NULL_City,
    COUNT(*) - COUNT(Market_Group) AS NULL_Market_Group
FROM Dim_Geography_Staging;


-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.5 — Count NULL Values: Dim_Platform
-- Task: Count missing values in platform columns.
-- (Check whether any platform information is missing.)

SELECT
    COUNT(*) - COUNT(Platform_ID) AS NULL_Platform_ID,
    COUNT(*) - COUNT(Platform_Name) AS NULL_Platform_Name,
    COUNT(*) - COUNT(Device_Type) AS NULL_Device_Type,
    COUNT(*) - COUNT(OS_Family) AS NULL_OS_Family,
    COUNT(*) - COUNT(Store) AS NULL_Store
FROM Dim_Platform_Staging;


-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.6 — Count NULL Values: Fact_Marketing
-- Task: Count NULLs across all 16 fact columns.
-- (Find missing marketing and financial values.)

SELECT
    COUNT(*) - COUNT(Marketing_Performance_ID)
        AS NULL_Performance_ID,
    COUNT(*) - COUNT(Date_ID) AS NULL_Date_ID,
    COUNT(*) - COUNT(Campaign_ID) AS NULL_Campaign_ID,
    COUNT(*) - COUNT(Country_ID) AS NULL_Country_ID,
    COUNT(*) - COUNT(Platform_ID) AS NULL_Platform_ID,
    COUNT(*) - COUNT(CustomerSegment_ID)
        AS NULL_Segment_ID,
    COUNT(*) - COUNT(Impressions) AS NULL_Impressions,
    COUNT(*) - COUNT(Clicks) AS NULL_Clicks,
    COUNT(*) - COUNT(Installs) AS NULL_Installs,
    COUNT(*) - COUNT(Attributed_Registrations)
        AS NULL_Registrations,
    COUNT(*) - COUNT(Waitlist_Signups)
        AS NULL_Waitlist,
    COUNT(*) - COUNT(Cost_Per_Click) AS NULL_CPC,
    COUNT(*) - COUNT(Cost_Per_Install) AS NULL_CPI,
    COUNT(*) - COUNT(Cost_Per_Acquisition) AS NULL_CPA,
    COUNT(*) - COUNT(Ad_Spend) AS NULL_Ad_Spend,
    COUNT(*) - COUNT(Ad_Spend_Provenance)
        AS NULL_Provenance
FROM Fact_Marketing_Staging;




-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.7 — Investigate Missing Financial Costs
-- Task: Check why CPC, CPI and CPA are NULL.
-- (See if missing costs relate to zero conversions.)

SELECT
    SUM(CASE WHEN Cost_Per_Click IS NULL
        AND Clicks = 0
        THEN 1 ELSE 0 END) AS NULL_CPC_Zero_Clicks,

    SUM(CASE WHEN Cost_Per_Click IS NULL
        AND Clicks > 0
        THEN 1 ELSE 0 END) AS NULL_CPC_With_Clicks,

    SUM(CASE WHEN Cost_Per_Install IS NULL
        AND Installs = 0
        THEN 1 ELSE 0 END) AS NULL_CPI_Zero_Installs,

    SUM(CASE WHEN Cost_Per_Install IS NULL
        AND Installs > 0
        THEN 1 ELSE 0 END) AS NULL_CPI_With_Installs,

    SUM(CASE WHEN Cost_Per_Acquisition IS NULL
        AND Attributed_Registrations = 0
        THEN 1 ELSE 0 END) AS NULL_CPA_Zero_Registrations,

    SUM(CASE WHEN Cost_Per_Acquisition IS NULL
        AND Attributed_Registrations > 0
        THEN 1 ELSE 0 END) AS NULL_CPA_With_Registrations
FROM Fact_Marketing_Staging;


-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.8 — Check Blank Text Values
-- Task: Find empty or space-only text values.
-- (Check whether text looks filled but is actually blank.)

SELECT
    'Dim_Campaign' AS Table_Name,
    SUM(CASE WHEN TRIM(Campaign_Name) = ''
        THEN 1 ELSE 0 END) AS Blank_Count
FROM Dim_Campaign_Staging

UNION ALL

SELECT 'Dim_CustomerSegment',
    SUM(CASE WHEN TRIM(Behaviour_Segment) = ''
        THEN 1 ELSE 0 END)
FROM Dim_CustomerSegment_Staging

UNION ALL

SELECT 'Dim_Date',
    SUM(CASE WHEN TRIM(Day_Name) = ''
        THEN 1 ELSE 0 END)
FROM Dim_Date_Staging

UNION ALL

SELECT 'Dim_Geography',
    SUM(CASE WHEN TRIM(City) = ''
        THEN 1 ELSE 0 END)
FROM Dim_Geography_Staging

UNION ALL

SELECT 'Dim_Platform',
    SUM(CASE WHEN TRIM(Platform_Name) = ''
        THEN 1 ELSE 0 END)
FROM Dim_Platform_Staging

UNION ALL

SELECT 'Fact_Marketing',
    SUM(CASE WHEN TRIM(Ad_Spend_Provenance) = ''
        THEN 1 ELSE 0 END)
FROM Fact_Marketing_Staging;



-- 2.7 — IS NULL / Identify Missing Values
-- 2.7.9 — Check Remaining Text Columns
-- Task: Find blanks in remaining text columns.
-- (Make sure no text column has hidden empty values.)

SELECT
    SUM(CASE WHEN TRIM(Campaign_Type) = ''
        THEN 1 ELSE 0 END) AS Blank_Campaign_Type,
    SUM(CASE WHEN TRIM(Marketing_Channel) = ''
        THEN 1 ELSE 0 END) AS Blank_Channel,
    SUM(CASE WHEN TRIM(Scenario_ID) = ''
        THEN 1 ELSE 0 END) AS Blank_Scenario_ID
FROM Dim_Campaign_Staging;

SELECT
    SUM(CASE WHEN TRIM(Gender) = ''
        THEN 1 ELSE 0 END) AS Blank_Gender,
    SUM(CASE WHEN TRIM(Age_Group) = ''
        THEN 1 ELSE 0 END) AS Blank_Age_Group,
    SUM(CASE WHEN TRIM(Segment_Source) = ''
        THEN 1 ELSE 0 END) AS Blank_Source
FROM Dim_CustomerSegment_Staging;

SELECT
    SUM(CASE WHEN TRIM(Quarter) = ''
        THEN 1 ELSE 0 END) AS Blank_Quarter
FROM Dim_Date_Staging;

SELECT
    SUM(CASE WHEN TRIM(Country) = ''
        THEN 1 ELSE 0 END) AS Blank_Country,
    SUM(CASE WHEN TRIM(Region) = ''
        THEN 1 ELSE 0 END) AS Blank_Region,
    SUM(CASE WHEN TRIM(Market_Group) = ''
        THEN 1 ELSE 0 END) AS Blank_Market_Group
FROM Dim_Geography_Staging;

SELECT
    SUM(CASE WHEN TRIM(Device_Type) = ''
        THEN 1 ELSE 0 END) AS Blank_Device_Type,
    SUM(CASE WHEN TRIM(OS_Family) = ''
        THEN 1 ELSE 0 END) AS Blank_OS_Family,
    SUM(CASE WHEN TRIM(Store) = ''
        THEN 1 ELSE 0 END) AS Blank_Store
FROM Dim_Platform_Staging;




-- 2.8 — CASE / Standardise Categories
-- 2.8.1 — Inspect Categorical Values
-- Task: Inspect categories across five dimensions.
-- (Find category names that may be inconsistent.)

SELECT DISTINCT Campaign_Type, Marketing_Channel
FROM Dim_Campaign_Staging
ORDER BY Campaign_Type, Marketing_Channel;

SELECT DISTINCT
    Behaviour_Segment, Gender,
    Age_Group, Segment_Source
FROM Dim_CustomerSegment_Staging
ORDER BY Behaviour_Segment, Gender, Age_Group;

SELECT DISTINCT Quarter, Day_Name
FROM Dim_Date_Staging
ORDER BY Quarter, Day_Name;

SELECT DISTINCT Country, Region, City, Market_Group
FROM Dim_Geography_Staging
ORDER BY Country, Region, City;

SELECT DISTINCT
    Platform_Name, Device_Type,
    OS_Family, Store
FROM Dim_Platform_Staging
ORDER BY Platform_Name, Device_Type;



-- 2.8 — CASE / Standardise Categories
-- 2.8.2 — Verify Category Consistency
-- Task: Find inconsistent category formatting.
-- (Check for unwanted spaces in category names.)

SELECT 'Campaign_Type' AS Category,
       COUNT(*) AS Problem_Count
FROM Dim_Campaign_Staging
WHERE Campaign_Type <> TRIM(Campaign_Type)

UNION ALL

SELECT 'Marketing_Channel', COUNT(*)
FROM Dim_Campaign_Staging
WHERE Marketing_Channel <> TRIM(Marketing_Channel)

UNION ALL

SELECT 'Behaviour_Segment', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE Behaviour_Segment <> TRIM(Behaviour_Segment)

UNION ALL

SELECT 'Gender', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE Gender <> TRIM(Gender)

UNION ALL

SELECT 'Age_Group', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE Age_Group <> TRIM(Age_Group)

UNION ALL

SELECT 'Platform_Name', COUNT(*)
FROM Dim_Platform_Staging
WHERE Platform_Name <> TRIM(Platform_Name);




-- 2.8 — CASE / Standardise Categories
-- 2.8.3 — Verify Trailing Spaces
-- Task: Check category formatting accurately.
-- (Find extra spaces the previous check might miss.)

SELECT
    SUM(CASE WHEN
        DATALENGTH(Campaign_Type) <>
        DATALENGTH(TRIM(Campaign_Type))
        THEN 1 ELSE 0 END) AS Campaign_Type_Issues,

    SUM(CASE WHEN
        DATALENGTH(Marketing_Channel) <>
        DATALENGTH(TRIM(Marketing_Channel))
        THEN 1 ELSE 0 END) AS Channel_Issues
FROM Dim_Campaign_Staging;

SELECT
    SUM(CASE WHEN
        DATALENGTH(Behaviour_Segment) <>
        DATALENGTH(TRIM(Behaviour_Segment))
        THEN 1 ELSE 0 END) AS Behaviour_Issues,

    SUM(CASE WHEN
        DATALENGTH(Gender) <>
        DATALENGTH(TRIM(Gender))
        THEN 1 ELSE 0 END) AS Gender_Issues,

    SUM(CASE WHEN
        DATALENGTH(Age_Group) <>
        DATALENGTH(TRIM(Age_Group))
        THEN 1 ELSE 0 END) AS Age_Group_Issues
FROM Dim_CustomerSegment_Staging;

SELECT
    SUM(CASE WHEN
        DATALENGTH(Platform_Name) <>
        DATALENGTH(TRIM(Platform_Name))
        THEN 1 ELSE 0 END) AS Platform_Issues
FROM Dim_Platform_Staging;




-- 2.9 — Final Cleaning Verification
-- 2.9.1 — Verify Final Staging Row Counts
-- Task: Check record totals across six tables.
-- (Make sure cleaning did not lose any records.)

SELECT 'Dim_Campaign' AS Table_Name,
       COUNT(*) AS Row_Count
FROM Dim_Campaign_Staging

UNION ALL

SELECT 'Dim_CustomerSegment', COUNT(*)
FROM Dim_CustomerSegment_Staging

UNION ALL

SELECT 'Dim_Date', COUNT(*)
FROM Dim_Date_Staging

UNION ALL

SELECT 'Dim_Geography', COUNT(*)
FROM Dim_Geography_Staging

UNION ALL

SELECT 'Dim_Platform', COUNT(*)
FROM Dim_Platform_Staging

UNION ALL

SELECT 'Fact_Marketing', COUNT(*)
FROM Fact_Marketing_Staging;




-- 2.9 — Final Cleaning Verification
-- 2.9.2 — Verify Primary Key Duplicates
-- Task: Check duplicate IDs across all six tables.
-- (Make sure each record has its own unique ID.)

SELECT 'Dim_Campaign' AS Table_Name,
    COUNT(*) - COUNT(DISTINCT Campaign_ID)
        AS Duplicate_IDs
FROM Dim_Campaign_Staging

UNION ALL

SELECT 'Dim_CustomerSegment',
    COUNT(*) - COUNT(DISTINCT CustomerSegment_ID)
FROM Dim_CustomerSegment_Staging

UNION ALL

SELECT 'Dim_Date',
    COUNT(*) - COUNT(DISTINCT Date_ID)
FROM Dim_Date_Staging

UNION ALL

SELECT 'Dim_Geography',
    COUNT(*) - COUNT(DISTINCT Country_ID)
FROM Dim_Geography_Staging

UNION ALL

SELECT 'Dim_Platform',
    COUNT(*) - COUNT(DISTINCT Platform_ID)
FROM Dim_Platform_Staging

UNION ALL

SELECT 'Fact_Marketing',
    COUNT(*) - COUNT(DISTINCT Marketing_Performance_ID)
FROM Fact_Marketing_Staging;



-- 2.9 — Final Cleaning Verification
-- 2.9.3 — Verify Final Marketing Business Rules
-- Task: Check invalid marketing values and relationships.
-- (Make sure our marketing numbers still make sense.)

SELECT
    SUM(CASE WHEN Impressions < 0 OR Clicks < 0
        OR Installs < 0 OR Attributed_Registrations < 0
        OR Waitlist_Signups < 0 OR Ad_Spend < 0
        THEN 1 ELSE 0 END) AS Negative_Value_Rows,

    SUM(CASE WHEN Clicks > Impressions
        THEN 1 ELSE 0 END) AS Invalid_Click_Rows,

    SUM(CASE WHEN Installs > Clicks
        THEN 1 ELSE 0 END) AS Invalid_Install_Rows,

    SUM(CASE WHEN Attributed_Registrations > Installs
        THEN 1 ELSE 0 END) AS Invalid_Registration_Rows

FROM Fact_Marketing_Staging;



-- 2.9 — Final Cleaning Verification
-- 2.9.4 — Final Referential Integrity Verification
-- Task: Verify all five foreign key relationships.
-- (Make sure every marketing ID links to a real record.)

SELECT
    SUM(CASE WHEN d.Date_ID IS NULL
        THEN 1 ELSE 0 END) AS Orphan_Date_IDs,

    SUM(CASE WHEN c.Campaign_ID IS NULL
        THEN 1 ELSE 0 END) AS Orphan_Campaign_IDs,

    SUM(CASE WHEN g.Country_ID IS NULL
        THEN 1 ELSE 0 END) AS Orphan_Country_IDs,

    SUM(CASE WHEN p.Platform_ID IS NULL
        THEN 1 ELSE 0 END) AS Orphan_Platform_IDs,

    SUM(CASE WHEN s.CustomerSegment_ID IS NULL
        THEN 1 ELSE 0 END) AS Orphan_Segment_IDs

FROM Fact_Marketing_Staging AS f
LEFT JOIN Dim_Date_Staging AS d
    ON f.Date_ID = d.Date_ID
LEFT JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID
LEFT JOIN Dim_Geography_Staging AS g
    ON f.Country_ID = g.Country_ID
LEFT JOIN Dim_Platform_Staging AS p
    ON f.Platform_ID = p.Platform_ID
LEFT JOIN Dim_CustomerSegment_Staging AS s
    ON f.CustomerSegment_ID = s.CustomerSegment_ID;



/*



**Database:** sweeps_db2  
**Status:** COMPLETE  
**Kernels Completed:** 2.1–2.9  
**Tables Validated:** 6 staging tables

---

## 1. FINAL PHASE 2 VALIDATION CHECKLIST

| Validation | Result | Status |
|---|---|---|
| Staging tables created | All 6 | PASSED |
| Row counts reconciled | All 6 matched | PASSED |
| Duplicate ID checks | 0 duplicates | PASSED |
| Financial data types | 4 converted to DECIMAL | PASSED |
| Date data types | 3 converted to DATE | PASSED |
| Numeric identifier types | 11 converted to INT | PASSED |
| NULL values | Investigated | PASSED |
| Blank text values | No blanks detected | PASSED |
| Category consistency | No confirmed corrections required | PASSED |
| Marketing business rules | 0 violations | PASSED |
| Foreign-key relationships | 0 orphan records | PASSED |

---

## 2. VERIFIED STAGING TABLE ROW COUNTS

| Table | Final Rows |
|---|---:|
| Dim_Campaign_Staging | 15 |
| Dim_CustomerSegment_Staging | 61 |
| Dim_Date_Staging | 365 |
| Dim_Geography_Staging | 5 |
| Dim_Platform_Staging | 2 |
| Fact_Marketing_Staging | 10,000 |

All six tables retained their expected row counts.

---

## 3. FINANCIAL DATA-TYPE CORRECTIONS

The following columns were converted from VARCHAR(50)
to DECIMAL(18,4):

1. Ad_Spend
2. Cost_Per_Click
3. Cost_Per_Install
4. Cost_Per_Acquisition

Currency formatting was cleaned before conversion.

All four data-type conversions were verified.

---

## 4. DATE DATA-TYPE CORRECTIONS

The following columns were converted from VARCHAR(50)
to DATE:

1. Dim_Campaign_Staging.Start_Date
2. Dim_Campaign_Staging.End_Date
3. Dim_Date_Staging.Full_Date

End_Date initially contained 15 conversion failures.

Investigation identified a hidden carriage-return
character: CHAR(13).

The unwanted characters were removed.

Final date-conversion failures: 0.

All three DATE data types were verified.

---

## 5. IDENTIFIER DATA-TYPE CORRECTIONS

Eleven numeric identifier columns were converted
from VARCHAR(50) to INT.

Five dimension IDs and six fact-table IDs were converted.

Scenario_ID remained VARCHAR because it contains text.

Conversion compatibility and identifier formatting
were checked before conversion.

Final identifier types were verified.

---

## 6. MISSING FINANCIAL VALUES

| Column | NULL Count | Decision |
|---|---:|---|
| Cost_Per_Click | 604 | RETAIN NULL |
| Cost_Per_Install | 5,489 | RETAIN NULL |
| Cost_Per_Acquisition | 6,343 | RETAIN NULL |

### Investigation Findings

- All 604 missing CPC values correspond to zero clicks.
- All 5,489 missing CPI values correspond to zero installs.
- All 6,343 missing CPA values correspond to zero registrations.
- No missing costs were found where the corresponding activity was positive.

### Decision

RETAIN existing NULL values.

These missing costs are consistent with undefined
per-event costs when the corresponding event count is zero.

No corrective UPDATE was necessary.

---

## 7. FINAL DATA-QUALITY RESULTS

### Primary Key Checks
- Duplicate IDs: 0 across all six tables.
- NULL identifiers: 0.

### Foreign Key Checks
- Orphan Date_ID records: 0.
- Orphan Campaign_ID records: 0.
- Orphan Country_ID records: 0.
- Orphan Platform_ID records: 0.
- Orphan CustomerSegment_ID records: 0.

### Marketing Business Rules
- Negative-value records: 0.
- Clicks exceeding impressions: 0.
- Installs exceeding clicks: 0.
- Registrations exceeding installs: 0.

### Text and Category Checks
- No blank or space-only values detected in checked text columns.
- No confirmed category inconsistencies requiring correction.
- Ad_Spend_Provenance was standardised earlier in Phase 2.
- Hidden CHAR(13) was also removed from the other tables (2.6.13b).

---

## 8. IMPORTANT LIMITATIONS

- Matching row counts do not prove every original record is unchanged.
- Primary-key and foreign-key constraints have not been created.
- Category checks do not guarantee every possible inconsistency is absent.
- The checks confirm practical data-quality readiness,
  not the absence of every conceivable anomaly.

---



*/




-- 3.1 — COUNT / Record Volumes
-- 3.1.1 — Count Marketing Records with Activity
-- Task: Count records with positive marketing activity.
-- (Find how many rows recorded actual user actions.)

SELECT
    COUNT(*) AS Active_Records
FROM Fact_Marketing_Staging
WHERE Clicks > 0
   OR Installs > 0
   OR Attributed_Registrations > 0;



-- 3.2 — DISTINCT / Unique Categories
-- 3.2.1 — Campaign Types and Marketing Channels
-- Task: Identify unique marketing categories.
-- (Show each different type and channel only once.)

SELECT DISTINCT
    Campaign_Type,
    Marketing_Channel
FROM Dim_Campaign_Staging
ORDER BY Campaign_Type, Marketing_Channel;



-- 3.2 — DISTINCT / Unique Categories
-- 3.2.2 — Identify Customer Segment Categories
-- Task: Find unique customer behaviour segments.
-- (Show every different customer group only once.)

SELECT DISTINCT
    Behaviour_Segment
FROM Dim_CustomerSegment_Staging
ORDER BY Behaviour_Segment;


-- 3.2 — DISTINCT / Unique Categories
-- 3.2.3 — Identify Geographic Categories
-- Task: Find unique regions and cities.
-- (Show each different region and city only once.)

SELECT DISTINCT
    Region,
    City
FROM Dim_Geography_Staging
ORDER BY Region, City;



-- 3.2 — DISTINCT / Unique Categories
-- 3.2.4 — Identify Platform Categories
-- Task: Find unique platform and device categories.
-- (Show each different platform combination once.)

SELECT DISTINCT
    Platform_Name,
    Device_Type,
    OS_Family
FROM Dim_Platform_Staging
ORDER BY Platform_Name;



-- 3.3 — MIN / MAX / Ranges
-- 3.3.1 — Earliest and Latest Marketing Dates
-- Task: Identify the date range of the dataset.
-- (Find the first and last recorded dates.)

SELECT
    MIN(Full_Date) AS Earliest_Date,
    MAX(Full_Date) AS Latest_Date
FROM Dim_Date_Staging;




-- 3.3 — MIN / MAX / Ranges
-- 3.3.2 — Minimum and Maximum Marketing Values Per Observation
-- Task: Find minimum and maximum values per observation.
-- (Find the smallest and largest values in individual rows.)

SELECT
    MIN(Impressions) AS Min_Impressions_Per_Observation,
    MAX(Impressions) AS Max_Impressions_Per_Observation,
    MIN(Clicks) AS Min_Clicks_Per_Observation,
    MAX(Clicks) AS Max_Clicks_Per_Observation,
    MIN(Installs) AS Min_Installs_Per_Observation,
    MAX(Installs) AS Max_Installs_Per_Observation,
    MIN(Attributed_Registrations) AS Min_Registrations_Per_Observation,
    MAX(Attributed_Registrations) AS Max_Registrations_Per_Observation,
    MIN(Ad_Spend) AS Min_Ad_Spend_Per_Observation,
    MAX(Ad_Spend) AS Max_Ad_Spend_Per_Observation
FROM Fact_Marketing_Staging;



-- 3.4 — SUM / AVG / Totals and Averages
-- 3.4.1 — Total Marketing Activity and Advertising Spend
-- Task: Calculate overall marketing totals.
-- (Add up marketing activity across all observations.)

SELECT
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Attributed_Registrations) AS Total_Registrations,
    SUM(Waitlist_Signups) AS Total_Waitlist_Signups,
    SUM(Ad_Spend) AS Total_Ad_Spend
FROM Fact_Marketing_Staging;




-- 3.4 — SUM / AVG / Totals and Averages
-- 3.4.2 — Average Marketing Activity Per Observation
-- Task: Calculate average values per observation.
-- (Find the average marketing activity in one row.)

SELECT
    AVG(CAST(Impressions AS DECIMAL(18,2))) AS Avg_Impressions_Per_Observation,
    AVG(CAST(Clicks AS DECIMAL(18,2))) AS Avg_Clicks_Per_Observation,
    AVG(CAST(Installs AS DECIMAL(18,2))) AS Avg_Installs_Per_Observation,
    AVG(CAST(Attributed_Registrations AS DECIMAL(18,2))) AS Avg_Registrations_Per_Observation,
    AVG(CAST(Waitlist_Signups AS DECIMAL(18,2))) AS Avg_Waitlist_Per_Observation,
    AVG(Ad_Spend) AS Avg_Ad_Spend_Per_Observation
FROM Fact_Marketing_Staging;


-- 3.5 — GROUP BY / Category Breakdown
-- 3.5.1 — Marketing Activity by Campaign ID
-- Task: Summarise marketing activity per campaign.
-- (Put matching campaigns together and add their activity.)

SELECT
    Campaign_ID,
    COUNT(*) AS Total_Observations_per_campaign,
    SUM(Clicks) AS Total_Clicks_per_campaign,
    SUM(Installs) AS Total_Installs_per_campaign,
    SUM(Attributed_Registrations) AS Total_Registrations_per_campaign
FROM Fact_Marketing_Staging
GROUP BY Campaign_ID
ORDER BY Campaign_ID;



-- 3.6 — HAVING / Aggregate Filtering
-- 3.6.1 — Campaigns with Clicks but Zero Installs
-- Task: Find campaigns with clicks but no installs.
-- (Find campaigns people clicked but never installed.)

SELECT
    Campaign_ID,
    SUM(Clicks) AS Total_Clicks_per_campaign,
    SUM(Installs) AS Total_Installs_per_campaign
FROM Fact_Marketing_Staging
GROUP BY Campaign_ID
HAVING SUM(Clicks) > 0
   AND SUM(Installs) = 0
ORDER BY Campaign_ID;



-- 3.7 — ORDER BY / TOP / Extremes
-- 3.7.1 — Top 3 Campaigns by Total Installs
-- Task: Find the three campaigns with most installs.
-- (Show the three campaigns with the most installs.)

SELECT TOP 3
    Campaign_ID,
    SUM(Installs) AS Total_Installs_Per_Campaign
FROM Fact_Marketing_Staging
GROUP BY Campaign_ID
ORDER BY Total_Installs_Per_Campaign DESC;



-- 3.7 — ORDER BY / TOP / Extremes
-- 3.7.1 — Top 3 Campaigns by Total Installs
-- Task: Find top campaigns, names and channels.
-- (Show the three campaigns with the most installs.)

SELECT TOP 3
    C.Campaign_ID,
    C.Campaign_Name,
    C.Marketing_Channel,
    SUM(F.Installs) AS Total_Installs_Per_Campaign
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
GROUP BY
    C.Campaign_ID,
    C.Campaign_Name,
    C.Marketing_Channel
ORDER BY Total_Installs_Per_Campaign DESC;




-- 3.2 — DISTINCT / Category Discovery
-- 3.2.4 — Count Records by Important Category
-- Task: Count campaigns in each campaign type.
-- (Count how many campaigns belong to each group.)

SELECT
    Campaign_Type,
    COUNT(*) AS Total_Campaigns_Per_Type
FROM Dim_Campaign_Staging
GROUP BY Campaign_Type
ORDER BY Total_Campaigns_Per_Type DESC;


-- 3.3 — MIN / MAX / Range Inspection
-- 3.3.3 — Inspect Advertising Spend and Cost Ranges
-- Task: Find minimum and maximum cost values.
-- (Find the smallest and largest costs per observation.)

SELECT
    MIN(Cost_Per_Click) AS Min_CPC_Per_Observation,
    MAX(Cost_Per_Click) AS Max_CPC_Per_Observation,
    MIN(Cost_Per_Install) AS Min_CPI_Per_Observation,
    MAX(Cost_Per_Install) AS Max_CPI_Per_Observation,
    MIN(Cost_Per_Acquisition) AS Min_CPA_Per_Observation,
    MAX(Cost_Per_Acquisition) AS Max_CPA_Per_Observation
FROM Fact_Marketing_Staging;


-- 3.3 — MIN / MAX / Range Inspection
-- 3.3.4 — Identify Values Requiring Investigation
-- Task: Inspect observations with highest click costs.
-- (Find the five observations with the costliest clicks.)

SELECT TOP 5
    Marketing_Performance_ID,
    Clicks,
    Cost_Per_Click,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Cost_Per_Click IS NOT NULL
ORDER BY Cost_Per_Click DESC;

--These five observations had the highest recorded costs per click 
--in the dataset. That makes them worth investigating to see 
--whether the advertising money was spent efficiently.



-- 3.5 — GROUP BY / Campaign Distribution
-- 3.5.3 — Campaign Contribution to Overall Installs
-- Task: Calculate each campaign's share of installs.
-- (Find how much each campaign adds to total installs.)

WITH Campaign_Installs AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    SUM(Total_Installs_Per_Campaign) OVER ()
        AS Overall_Total_Installs,
    ROUND(
        Total_Installs_Per_Campaign * 100.0 /
        SUM(Total_Installs_Per_Campaign) OVER (),
        2
    ) AS Install_Contribution_Pct
FROM Campaign_Installs
ORDER BY Install_Contribution_Pct DESC;



-- 3.6 — CTE + WHERE / Aggregate Filtering
-- 3.6.1 — Calculate Campaign-Level Totals
-- Task: Organise campaign installation totals in a CTE.
-- (Put each campaign's total installs into a named result.)

-- What is this table telling the business?
-- Campaign 106 leads with 1,660 installs, while Campaign 
--113 has zero, highlighting where acquisition performance differs.

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign
FROM Campaign_Totals
ORDER BY Campaign_ID;



-- 3.6 — CTE + WHERE / Aggregate Filtering
-- 3.6.2 — Apply Predefined Performance Thresholds
-- Task: Find campaigns generating at least 500 installs.
-- (Show campaigns reaching our 500-install target.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign
FROM Campaign_Totals
WHERE Total_Installs_Per_Campaign >= 500
ORDER BY Total_Installs_Per_Campaign DESC;

-- What is this table telling the business?
-- It identifies campaigns meeting our 500-install benchmark,
-- helping the business see which campaigns deliver higher acquisition volume.



-- 3.6 — CTE + WHERE / Aggregate Filtering
-- 3.6.3 — Compare Campaign Performance Thresholds
-- Task: Classify campaigns using a 500-install benchmark.
-- (Show which campaigns passed or missed the target.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    CASE
        WHEN Total_Installs_Per_Campaign >= 500
        THEN 'Meets Benchmark'
        ELSE 'Below Benchmark'
    END AS Performance_Status
FROM Campaign_Totals
ORDER BY Total_Installs_Per_Campaign DESC;

-- What is this table telling the business?
-- Our previous results show 7 campaigns meet the benchmark
-- and 8 fall below it, highlighting differences in acquisition volume.



-- 3.7 — CTE + RANK / Performance Extremes
-- 3.7.2 — Rank Campaigns by Installation Volume
-- Task: Rank campaigns by total installations.
-- (Give each campaign a position based on installs.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    RANK() OVER (
        ORDER BY Total_Installs_Per_Campaign DESC
    ) AS Install_Rank
FROM Campaign_Totals
ORDER BY Install_Rank;

-- What is this table telling the business?
-- It shows which campaigns lead or trail in installs,
-- helping identify the strongest and weakest acquisition volumes.


-- 3.7 — CTE + RANK / Performance Extremes
-- 3.7.3 — Identify the Highest Performers
-- Task: Find the three highest-ranked campaigns.
-- (Show the campaigns ranked first, second and third.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
),
Campaign_Rankings AS (
    SELECT
        Campaign_ID,
        Total_Installs_Per_Campaign,
        RANK() OVER (
            ORDER BY Total_Installs_Per_Campaign DESC
        ) AS Install_Rank
    FROM Campaign_Totals
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    Install_Rank
FROM Campaign_Rankings
WHERE Install_Rank <= 3
ORDER BY Install_Rank;

-- What is this table telling the business?
-- It identifies the three campaigns producing the most installs,
-- helping the business recognise its strongest acquisition campaigns.



-- 3.7 — CTE + RANK / Performance Extremes
-- 3.7.4 — Identify the Lowest Performers
-- Task: Find the three lowest-ranked campaigns.
-- (Show the campaigns with the fewest installs.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
),
Campaign_Rankings AS (
    SELECT
        Campaign_ID,
        Total_Installs_Per_Campaign,
        RANK() OVER (
            ORDER BY Total_Installs_Per_Campaign ASC
        ) AS Lowest_Install_Rank
    FROM Campaign_Totals
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    Lowest_Install_Rank
FROM Campaign_Rankings
WHERE Lowest_Install_Rank <= 3
ORDER BY Lowest_Install_Rank;

-- What is this table telling the business?
-- It identifies the three campaigns with the fewest
-- installs, helping the business investigate weak acquisition.



-- 3.7 — CTE + RANK / Performance Extremes
-- 3.7.4 — Identify the Lowest Performers
-- Task: Find the three lowest-ranked campaigns.
-- (Show the campaigns with the fewest installs.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
),
Campaign_Rankings AS (
    SELECT
        Campaign_ID,
        Total_Installs_Per_Campaign,
        RANK() OVER (
            ORDER BY Total_Installs_Per_Campaign ASC
        ) AS Lowest_Install_Rank
    FROM Campaign_Totals
)
SELECT
    Campaign_ID,
    Total_Installs_Per_Campaign,
    Lowest_Install_Rank
FROM Campaign_Rankings
WHERE Lowest_Install_Rank <= 3
ORDER BY Lowest_Install_Rank;

-- What is this table telling the business?
-- It identifies the three campaigns with the fewest
-- installs, helping the business investigate weak acquisition.



-- 3.7 — CTE + RANK / Performance Extremes
-- 3.7.5 — Handle Tied Results Correctly
-- Task: Check whether campaigns share install totals.
-- (Find campaigns with exactly the same installs.)

WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        SUM(Installs) AS Total_Installs_Per_Campaign
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
)
SELECT
    Total_Installs_Per_Campaign,
    COUNT(*) AS Campaigns_Sharing_Total
FROM Campaign_Totals
GROUP BY Total_Installs_Per_Campaign
HAVING COUNT(*) > 1
ORDER BY Total_Installs_Per_Campaign DESC;

-- What is this table telling the business?
-- It reveals campaigns sharing identical install totals,
-- so tied performers receive fair ranking treatment.
/*None of our 15 campaigns have the same total number of installs. 
Each campaign has a unique installation total,
so there are no ties in our rankings. */ 


-- 4.1 — INNER JOIN / Campaign Enrichment
-- 4.1.1 — Identify Campaign Primary and Foreign Keys
-- Task: Inspect campaign IDs in both tables.
-- (Find the shared ID connecting campaign information.)

SELECT TOP 10
    Campaign_ID AS Campaign_Primary_Key,
    Campaign_Name
FROM Dim_Campaign_Staging
ORDER BY Campaign_ID;

SELECT TOP 10
    Marketing_Performance_ID,
    Campaign_ID AS Campaign_Foreign_Key
FROM Fact_Marketing_Staging
ORDER BY Marketing_Performance_ID;

-- What is this table telling the business?
-- Campaign IDs connect each marketing observation to its
-- campaign, allowing accurate campaign-level reporting.
--We already verified unique dimension identifiers 
--and zero orphan campaign IDs in Phase 2. 
--These queries inspect the relationship; 
--they don't create physical PK/FK constraints.


-- 4.1 — INNER JOIN / Campaign Enrichment
-- 4.1.2 — Join Marketing Facts with Campaigns
-- Task: Match marketing observations with campaigns.
-- (Connect each marketing record to its campaign.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    F.Campaign_ID,
    C.Campaign_Name,
    C.Marketing_Channel
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It shows which named campaign and marketing channel
-- produced each observation, making results easier to understand.



-- 4.1 — INNER JOIN / Campaign Enrichment
-- 4.1.3 — Inspect Descriptive Campaign Attributes
-- Task: Inspect the business details of each campaign.
-- (Show the name, type, channel and dates of campaigns.)

SELECT
    Campaign_ID,
    Campaign_Name,
    Campaign_Type,
    Marketing_Channel,
    Start_Date,
    End_Date
FROM Dim_Campaign_Staging
ORDER BY Campaign_ID;

-- What is this table telling the business?
-- It identifies each campaign's purpose, marketing channel
-- and scheduled dates, making campaign reports easier to
-- understand and compare.



-- 4.1 — INNER JOIN / Campaign Enrichment
-- 4.1.4 — Verify Matched Record Counts
-- Task: Verify matching observations after joining.
-- (Check that all 10,000 observations matched once.)

SELECT
    COUNT(*) AS Total_Joined_Observations,
    COUNT(DISTINCT F.Marketing_Performance_ID)
        AS Unique_Joined_Observations
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID;

-- What is this table telling the business?
-- If both counts equal 10,000, every source observation
-- has one campaign match, with no missing or extra rows.
-- This supports reliable campaign-level reporting.



-- 4.2 — LEFT JOIN / Preserve Records
-- 4.2.1 — Left Join Marketing Facts with Dimension Records
-- Task: Keep all marketing observations during a join.
-- (Keep every observation even without a campaign match.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    F.Campaign_ID,
    C.Campaign_Name
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- LEFT JOIN keeps all marketing observations, even if
-- campaign information is missing, preventing records
-- from disappearing during campaign analysis.



-- 4.2 — LEFT JOIN / Preserve Records
-- 4.2.2 — Identify Unmatched Dimension Keys
-- Task: Find observations without campaign matches.
-- (Find marketing observations with missing campaigns.)

SELECT
    F.Marketing_Performance_ID,
    F.Campaign_ID
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
WHERE C.Campaign_ID IS NULL
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It identifies marketing observations that cannot be
-- linked to a campaign, helping prevent incomplete
-- campaign-level reporting.



-- 4.2 — LEFT JOIN / Preserve Records
-- 4.2.3 — Classify Missing Relationships
-- Task: Label matched and unmatched campaign records.
-- (Show whether each observation has a valid campaign.)

SELECT
    F.Marketing_Performance_ID,
    F.Campaign_ID,
    CASE
        WHEN C.Campaign_ID IS NULL
        THEN 'Missing Campaign'
        ELSE 'Matched Campaign'
    END AS Campaign_Match_Status
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It shows whether each marketing observation has
-- valid campaign information, helping the business
-- identify any records requiring investigation.

-- A marketing observation has valid campaign information
-- when its Campaign_ID in Fact_Marketing_Staging
-- matches an existing Campaign_ID in Dim_Campaign_Staging.
-- The Campaign_ID must exist in BOTH tables.



-- 4.2 — LEFT JOIN / Preserve Records
-- 4.2.4 — Verify Whether Source Fact Records Were Preserved
-- Task: Check if the LEFT JOIN preserved all observations.
-- (Make sure no marketing observations disappeared or multiplied.)

SELECT
    COUNT(*) AS Total_Observations_After_Left_Join,
    COUNT(DISTINCT F.Marketing_Performance_ID)
        AS Unique_Observations_After_Left_Join
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID;

-- What is this table telling the business?
-- If both counts equal 10,000, all marketing observations
-- were preserved exactly once, supporting reliable reporting.



-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.1 — Join Campaign Attributes
-- Task: Add campaign details to marketing observations.
-- (See which campaign produced each marketing result.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    F.Campaign_ID,
    C.Campaign_Name,
    C.Campaign_Type,
    C.Marketing_Channel,
    F.Impressions,
    F.Clicks,
    F.Installs,
    F.Ad_Spend
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It connects marketing results to campaign details,
-- allowing the business to identify which campaigns
-- generated impressions, clicks, installs and ad spend.
--
-- Each marketing observation has a valid campaign
-- because its Campaign_ID matches an existing ID
-- in Dim_Campaign_Staging.



-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.2 — Join Geographic Attributes
-- Task: Add geographic details to marketing observations.
-- (Find which city belongs to each marketing result.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    F.Campaign_ID,
    C.Campaign_Name,
    F.Country_ID,
    G.City,
    G.Region,
    F.Impressions,
    F.Clicks,
    F.Installs,
    F.Ad_Spend
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
LEFT JOIN Dim_Geography_Staging AS G
    ON F.Country_ID = G.Country_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It connects campaign performance to geographic markets.
-- The business can identify which cities generated
-- marketing activity and compare regional performance.

-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.3 — Join Platform and Customer Segment Attributes
-- Task: Add platform and customer segment information.
-- (See the device and audience linked to each observation.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    C.Campaign_Name,
    G.City,
    P.Platform_Name,
    P.Device_Type,
    S.Behaviour_Segment,
    S.Gender,
    S.Age_Group,
    F.Installs
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
LEFT JOIN Dim_Geography_Staging AS G
    ON F.Country_ID = G.Country_ID
LEFT JOIN Dim_Platform_Staging AS P
    ON F.Platform_ID = P.Platform_ID
LEFT JOIN Dim_CustomerSegment_Staging AS S
    ON F.CustomerSegment_ID = S.CustomerSegment_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It connects campaign performance to city, platform
-- and audience segment information.
-- This helps the business compare which devices and
-- customer groups are associated with more installs.


-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.4 — Join Date Attributes
-- Task: Add calendar information to marketing observations.
-- (Find the date, month and quarter of each result.)

SELECT TOP 10
    F.Marketing_Performance_ID,
    C.Campaign_Name,
    G.City,
    P.Platform_Name,
    D.Full_Date,
    D.Year,
    D.Quarter,
    D.Month,
    F.Installs
FROM Fact_Marketing_Staging AS F
LEFT JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
LEFT JOIN Dim_Geography_Staging AS G
    ON F.Country_ID = G.Country_ID
LEFT JOIN Dim_Platform_Staging AS P
    ON F.Platform_ID = P.Platform_ID
LEFT JOIN Dim_Date_Staging AS D
    ON F.Date_ID = D.Date_ID
ORDER BY F.Marketing_Performance_ID;

-- What is this table telling the business?
-- It connects marketing observations to calendar dates,
-- allowing Midnight Arcade to analyse campaign activity
-- by day, month, quarter and year.




-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.5 — Build a Readable CTE for Combined Dataset
-- Task: Combine marketing facts with all five dimensions.
-- (Create one readable dataset for marketing analysis.)

WITH Unified_Marketing AS
(
    SELECT
        F.Marketing_Performance_ID,
        D.Full_Date,
        D.Year,
        D.Quarter,
        D.Month,
        C.Campaign_Name,
        C.Campaign_Type,
        C.Marketing_Channel,
        G.City,
        G.Region,
        P.Platform_Name,
        S.Behaviour_Segment,
        S.Gender,
        S.Age_Group,
        F.Impressions,
        F.Clicks,
        F.Installs,
        F.Attributed_Registrations,
        F.Ad_Spend
    FROM Fact_Marketing_Staging AS F
    LEFT JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    LEFT JOIN Dim_Geography_Staging AS G
        ON F.Country_ID = G.Country_ID
    LEFT JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    LEFT JOIN Dim_CustomerSegment_Staging AS S
        ON F.CustomerSegment_ID = S.CustomerSegment_ID
    LEFT JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
)
SELECT TOP 10 *
FROM Unified_Marketing
ORDER BY Marketing_Performance_ID;

-- What is this table telling the business?
-- Each observation now contains campaign, location,
-- platform, audience and date information alongside
-- marketing results such as clicks, installs and spend.
--
-- This gives Midnight Arcade one combined dataset
-- for analysing marketing performance across dimensions.



-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.6 — Validate One-Row-Per-Source-Fact Grain
-- Task: Verify every source observation appears once.
-- (Check that five joins did not lose or duplicate rows.)

WITH Unified_Marketing AS
(
    SELECT
        F.Marketing_Performance_ID
    FROM Fact_Marketing_Staging AS F
    LEFT JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    LEFT JOIN Dim_Geography_Staging AS G
        ON F.Country_ID = G.Country_ID
    LEFT JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    LEFT JOIN Dim_CustomerSegment_Staging AS S
        ON F.CustomerSegment_ID = S.CustomerSegment_ID
    LEFT JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
)
SELECT
    COUNT(*) AS Total_Joined_Observations,
    COUNT(DISTINCT Marketing_Performance_ID)
        AS Unique_Joined_Observations
FROM Unified_Marketing;

-- What is this table telling the business?
-- If both counts equal 10,000, all marketing observations
-- have been preserved exactly once after five joins.
-- This prevents inflated clicks, installs and ad spend
-- caused by accidental duplicate records.




-- 4.3 — Multiple JOINs / Unified Dataset
-- 4.3.6 — Validate One-Row-Per-Source-Fact Grain
-- Task: Verify every source observation appears once.
-- (Check that five joins did not lose or duplicate rows.)

WITH Unified_Marketing AS
(
    SELECT
        F.Marketing_Performance_ID
    FROM Fact_Marketing_Staging AS F
    LEFT JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    LEFT JOIN Dim_Geography_Staging AS G
        ON F.Country_ID = G.Country_ID
    LEFT JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    LEFT JOIN Dim_CustomerSegment_Staging AS S
        ON F.CustomerSegment_ID = S.CustomerSegment_ID
    LEFT JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
)
SELECT
    COUNT(*) AS Total_Joined_Observations,
    COUNT(DISTINCT Marketing_Performance_ID)
        AS Unique_Joined_Observations
FROM Unified_Marketing;

-- What is this table telling the business?
-- If both counts equal 10,000, all marketing observations
-- have been preserved exactly once after five joins.
-- This prevents inflated clicks, installs and ad spend
-- caused by accidental duplicate records.



-- 4.4 — UNION / UNION ALL
-- 4.4.1 — Prepare Compatible Marketing Subsets
-- Task: Prepare two compatible platform datasets.
-- (Separate Android and iOS using the same columns.)

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 1;

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 2;

-- What is this table telling the business?
-- Marketing observations can be separated by platform
-- while retaining identical columns and data types.
-- This prepares Android and iOS datasets for combining
-- and comparing their marketing performance.



-- 4.4 — UNION / UNION ALL
-- 4.4.2 — Combine Subsets Using UNION ALL
-- Task: Combine both platform datasets into one.
-- (Stack the two sets of marketing observations together.)

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 1

UNION ALL

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 2;

-- What is this table telling the business?
-- UNION ALL stacks both platform datasets together.
-- It retains every observation without eliminating
-- duplicate-looking rows.
-- This allows combined analysis across both platforms.

-- 4.4 — UNION / UNION ALL
-- 4.4.3 — Compare with UNION When Distinct-Row Behaviour Matters
-- Task: Compare UNION with the previous UNION ALL.
-- (See what happens when SQL removes duplicate rows.)

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 1

UNION

SELECT
    Marketing_Performance_ID,
    Platform_ID,
    Impressions,
    Clicks,
    Installs,
    Ad_Spend
FROM Fact_Marketing_Staging
WHERE Platform_ID = 2;

-- What is this table telling the business?
-- UNION combines both platform datasets but removes
-- rows that are completely identical across all columns.
--
-- Because Marketing_Performance_ID is unique, we expect
-- all 10,000 observations to remain in this example.
-- UNION ALL would retain duplicates if they existed.



-- 4.4 — UNION / UNION ALL
-- 4.4.4 — Verify Row Counts and Duplicate Expectations
-- Task: Compare UNION ALL and UNION row counts.
-- (Check whether combining platforms removed any records.)

WITH Platform_Data AS
(
    SELECT Marketing_Performance_ID, Platform_ID
    FROM Fact_Marketing_Staging
    WHERE Platform_ID = 1

    UNION ALL

    SELECT Marketing_Performance_ID, Platform_ID
    FROM Fact_Marketing_Staging
    WHERE Platform_ID = 2
)
SELECT
    COUNT(*) AS Total_Union_All_Rows,
    COUNT(DISTINCT Marketing_Performance_ID)
        AS Unique_Marketing_Observations,
    COUNT(*) - COUNT(DISTINCT Marketing_Performance_ID)
        AS Duplicate_Observation_IDs
FROM Platform_Data;

-- What is this table telling the business?
-- It checks whether combining the two platforms
-- preserves every unique marketing observation.
--
-- Expected: 10,000 total rows, 10,000 unique IDs,
-- and zero duplicate observation IDs.
-- This supports accurate marketing performance totals.



-- 4.5 — CASE WHEN / Derived Categories
-- 4.5.1 — Define Performance Classification Rules
-- Task: Examine installs before defining categories.
-- (See how many observations generated each install count.)

SELECT
    Installs,
    COUNT(*) AS Total_Observations
FROM Fact_Marketing_Staging
GROUP BY Installs
ORDER BY Installs;

-- What is this table telling the business?
-- It shows how frequently each install count occurs.
-- The business can use this distribution to define
-- meaningful observation-level performance categories.
--
-- These categories describe individual marketing
-- observations, NOT overall campaign performance.



-- 4.5 — CASE WHEN / Derived Categories
-- 4.5.2 — Create Derived Categories
-- Task: Classify observations based on install counts.
-- (Give each observation a performance category.)

SELECT
    Marketing_Performance_ID,
    Installs,
    CASE
        WHEN Installs = 0
            THEN 'No Installs'
        WHEN Installs BETWEEN 1 AND 2
            THEN 'Low Installs'
        WHEN Installs BETWEEN 3 AND 4
            THEN 'Moderate Installs'
        WHEN Installs >= 5
            THEN 'High Installs'
        ELSE 'Unclassified'
    END AS Install_Performance_Category
FROM Fact_Marketing_Staging
ORDER BY Marketing_Performance_ID;

-- What is this table telling the business?
-- Each marketing observation is classified according
-- to the number of installs it generated.
--
-- This helps Midnight Arcade distinguish observations
-- with no installs from those generating more installs.
-- These labels do not measure overall campaign success.



-- 4.5 — CASE WHEN / Derived Categories
-- 4.5.3 — Count Records by Derived Category
-- Task: Count observations in each performance category.
-- (Turn 10,000 observations into four summary rows.)

WITH Install_Categories AS
(
    SELECT
        CASE
            WHEN Installs = 0
                THEN 'No Installs'
            WHEN Installs BETWEEN 1 AND 2
                THEN 'Low Installs'
            WHEN Installs BETWEEN 3 AND 4
                THEN 'Moderate Installs'
            WHEN Installs >= 5
                THEN 'High Installs'
            ELSE 'Unclassified'
        END AS Install_Performance_Category
    FROM Fact_Marketing_Staging
)
SELECT
    Install_Performance_Category,
    COUNT(*) AS Total_Observations
FROM Install_Categories
GROUP BY Install_Performance_Category
ORDER BY Total_Observations DESC;

-- What is this table telling the business?
-- It shows how marketing observations are distributed
-- across the four install-performance categories.
--
-- The business can identify how common zero-install
-- observations are compared with higher-install ones.
-- These categories are not campaign success ratings.



-- 4.5 — CASE WHEN / Derived Categories
-- 4.5.4 — Verify Classification Coverage
-- Task: Check whether all observations were classified.
-- (Make sure no observation was missed.)

WITH Install_Categories AS
(
    SELECT
        Marketing_Performance_ID,
        CASE
            WHEN Installs = 0
                THEN 'No Installs'
            WHEN Installs BETWEEN 1 AND 2
                THEN 'Low Installs'
            WHEN Installs BETWEEN 3 AND 4
                THEN 'Moderate Installs'
            WHEN Installs >= 5
                THEN 'High Installs'
            ELSE 'Unclassified'
        END AS Install_Performance_Category
    FROM Fact_Marketing_Staging
)
SELECT
    COUNT(*) AS Total_Observations,
    COUNT(DISTINCT Marketing_Performance_ID)
        AS Unique_Observations,
    SUM(CASE
        WHEN Install_Performance_Category = 'Unclassified'
        THEN 1 ELSE 0
    END) AS Unclassified_Observations
FROM Install_Categories;

-- What is this table telling the business?
-- It verifies whether all 10,000 marketing observations
-- were assigned a valid install-performance category.
--
-- Zero unclassified observations means the rules
-- cover every observation in the marketing dataset.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.1 — Calculate Click-Through Rate
-- Task: Calculate the overall marketing CTR.
-- (Find what percentage of ad views became clicks.)

WITH Marketing_Totals AS
(
    SELECT
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Impressions,
    Total_Clicks,
    ROUND(
        100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2
    ) AS Overall_CTR_Percent
FROM Marketing_Totals;

-- What is this table telling the business?
-- CTR measures how often an advertising impression
-- results in a click across the entire dataset.
--
-- A higher CTR generally indicates stronger engagement,
-- but does not necessarily mean more installs or profit.
--
-- NULLIF prevents division by zero.
--


-- 4.6 — CTE + Calculated Metrics
-- 4.6.2 — Calculate Click-to-Install Conversion Rate
-- Task: Calculate the overall click-to-install rate.
-- (Find what percentage of clicks became installs.)

WITH Marketing_Totals AS
(
    SELECT
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Clicks,
    Total_Installs,
    ROUND(
        100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2
    ) AS Click_To_Install_Rate_Percent
FROM Marketing_Totals;

-- What is this table telling the business?
-- It measures how effectively advertising clicks
-- turn into app installs across the entire dataset.
--
-- It helps identify potential conversion friction
-- between clicking an ad and installing the game.
-- NULLIF prevents division by zero.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.3 — Calculate Install-to-Registration Conversion Rate
-- Task: Calculate the install-to-registration rate.
-- (Find what percentage of installs became registrations.)

WITH Marketing_Totals AS
(
    SELECT
        SUM(Installs) AS Total_Installs,
        SUM(Attributed_Registrations)
            AS Total_Registrations
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Installs,
    Total_Registrations,
    ROUND(
        100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2
    ) AS Install_To_Registration_Rate_Percent
FROM Marketing_Totals;

-- What is this table telling the business?
-- It measures how effectively app installs turn
-- into registrations across the entire dataset.
--
-- A lower rate may indicate onboarding friction.
-- NULLIF prevents division by zero.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.4 — Calculate Cost Per Install
-- Task: Calculate overall advertising cost per install.
-- (Find how much each install costs on average.)

WITH Marketing_Totals AS
(
    SELECT
        SUM(Ad_Spend) AS Total_Ad_Spend,
        SUM(Installs) AS Total_Installs
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Ad_Spend,
    Total_Installs,
    ROUND(
        Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2
    ) AS Cost_Per_Install
FROM Marketing_Totals;

-- What is this table telling the business?
-- CPI measures average advertising spend per install
-- across all marketing observations.
--
-- Lower CPI generally indicates greater cost efficiency,
-- but campaign objectives and install quality also matter.
-- NULLIF prevents division by zero.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.5 — Calculate Cost Per Registration
-- Task: Calculate overall advertising cost per registration.
-- (Find how much each registration costs on average.)

WITH Marketing_Totals AS
(
    SELECT
        SUM(Ad_Spend) AS Total_Ad_Spend,
        SUM(Attributed_Registrations)
            AS Total_Registrations
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Ad_Spend,
    Total_Registrations,
    ROUND(
        Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2
    ) AS Cost_Per_Registration
FROM Marketing_Totals;

-- What is this table telling the business?
-- CPR measures average advertising spend required
-- to generate one registration.
--
-- It helps Midnight Arcade assess acquisition costs
-- further down the marketing conversion funnel.
-- NULLIF prevents division by zero.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.6 — Handle Zero Denominators with NULLIF
-- Task: Calculate CPI safely for zero-install groups.
-- (Avoid dividing money by zero installs.)

WITH Install_Groups AS
(
    SELECT
        CASE
            WHEN Installs = 0 THEN 'Zero Installs'
            ELSE 'One or More Installs'
        END AS Install_Group,
        Installs,
        Ad_Spend
    FROM Fact_Marketing_Staging
)
SELECT
    Install_Group,
    COUNT(*) AS Total_Observations,
    SUM(Installs) AS Total_Installs,
    SUM(Ad_Spend) AS Total_Ad_Spend,
    ROUND(
        SUM(Ad_Spend) /
        NULLIF(SUM(Installs), 0), 2
    ) AS Cost_Per_Install
FROM Install_Groups
GROUP BY Install_Group
ORDER BY Total_Installs;

-- What is this table telling the business?
-- It separates observations with zero installs
-- from observations that generated installs.
--
-- NULLIF changes a zero denominator into NULL,
-- preventing a division-by-zero error.
--
-- Zero-install observations may still incur ad spend.
-- Their CPI is undefined, not zero.



-- 4.6 — CTE + Calculated Metrics
-- 4.6.7 — Verify Calculation Accuracy at Intended Reporting Grain
-- Task: Reconcile overall marketing totals and KPIs.
-- (Check that all 10,000 observations give correct totals.)

WITH Marketing_Totals AS
(
    SELECT
        COUNT(*) AS Total_Observations,
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Attributed_Registrations)
            AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging
)
SELECT
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    ROUND(
        100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2
    ) AS CTR_Percent,
    ROUND(
        100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2
    ) AS Click_To_Install_Percent,
    ROUND(
        100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2
    ) AS Install_To_Registration_Percent,
    ROUND(
        Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2
    ) AS CPI,
    ROUND(
        Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2
    ) AS CPR
FROM Marketing_Totals;

-- What is this table telling the business?
-- It confirms that marketing totals and KPI calculations
-- reconcile at the overall dataset reporting grain.
--
-- The results should match our previously verified KPIs.
-- This ensures consistent figures for client reporting.

-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.1 — Aggregate by Campaign and City
-- Task: Summarise installs and spending by campaign and city.
-- (Find how each campaign performs in each city.)

WITH Campaign_City_Data AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        f.Country_ID,
        g.City,
        f.Installs,
        f.Ad_Spend
    FROM Fact_Marketing_Staging AS f
    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID
)
SELECT
    Campaign_ID,
    Campaign_Name,
    City,
    COUNT(*) AS Total_Observations,
    SUM(Installs) AS Total_Installs,
    SUM(Ad_Spend) AS Total_Ad_Spend
FROM Campaign_City_Data
GROUP BY
    Campaign_ID,
    Campaign_Name,
    City
ORDER BY
    Campaign_Name,
    City;

-- What is this table telling the business?
-- It compares campaign activity across Australian cities.
--
-- The business can identify where each campaign
-- generates installs and how much advertising it costs.
--
-- Each result represents one campaign-city combination.



-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.2 — Aggregate by Campaign and Platform
-- Task: Summarise installs and spending by campaign and platform.
-- (Compare Android and iOS performance for each campaign.)

WITH Campaign_Platform_Data AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        p.Platform_Name,
        f.Installs,
        f.Ad_Spend
    FROM Fact_Marketing_Staging AS f
    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS p
        ON f.Platform_ID = p.Platform_ID
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    COUNT(*) AS Total_Observations,
    SUM(Installs) AS Total_Installs,
    SUM(Ad_Spend) AS Total_Ad_Spend
FROM Campaign_Platform_Data
GROUP BY
    Campaign_ID,
    Campaign_Name,
    Platform_Name
ORDER BY
    Campaign_Name,
    Platform_Name;

-- What is this table telling the business?
-- It compares each campaign's install volume and
-- advertising expenditure across Android and iOS.
--
-- The business can identify which platform generates
-- more installs within each campaign.
-- Higher install volume alone does not prove efficiency.



-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.3 — Aggregate by Campaign and Customer Segment
-- Task: Summarise marketing results by campaign and segment.
-- (Find which customer segments generate registrations.)

WITH Campaign_Segment_Data AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        s.Behaviour_Segment,
        f.Installs,
        f.Attributed_Registrations
    FROM Fact_Marketing_Staging AS f
    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Behaviour_Segment,
    COUNT(*) AS Total_Observations,
    SUM(Installs) AS Total_Installs,
    SUM(Attributed_Registrations) AS Total_Registrations
FROM Campaign_Segment_Data
GROUP BY
    Campaign_ID,
    Campaign_Name,
    Behaviour_Segment
ORDER BY
    Campaign_Name,
    Total_Registrations DESC;

-- What is this table telling the business?
-- It shows which behaviour segments generate installs
-- and registrations within each marketing campaign.
--
-- The business can identify segments with higher
-- registration volumes and investigate their performance.
--
-- Multiple customer segment IDs may share the same
-- behaviour segment and are grouped together here.




/*
IMPORTANT — OBSERVATIONS VS INSTALLS
------------------------------------

1. ONE OBSERVATION = ONE MARKETING-PERFORMANCE RECORD.

   Marketing_Performance_ID identifies one record
   in Fact_Marketing_Staging.

2. INSTALLS = A NUMERIC METRIC WITHIN THAT RECORD.

   A single observation can record multiple installs.

   Example:
   Marketing_Performance_ID = 100
   Impressions = 500
   Clicks = 40
   Installs = 7

   This represents ONE observation containing
   SEVEN installs, not seven observations.

3. WHY CAN INSTALLS EXCEED OBSERVATIONS?

   COUNT(*) counts the number of records.

   SUM(Installs) adds the install values
   stored across those records.

   Therefore:
   Total_Installs > Total_Observations
   is possible and is not automatically an error.

4. BUSINESS ANALYSIS IMPLICATION

   Never interpret Total_Observations as
   the number of customers, clicks, or installs.

   Always distinguish between:
   - Record count: COUNT(*)
   - Total impressions: SUM(Impressions)
   - Total clicks: SUM(Clicks)
   - Total installs: SUM(Installs)

5. DATA QUALITY WARNING

   Multiple installs per observation are valid
   IF the source grain is aggregated marketing activity.

   Confirm the source grain and attribution rules.
   Check that installs are consistent with clicks
   and that records are not duplicated.

GOLDEN RULE:
COUNT(*) measures HOW MANY RECORDS exist.
SUM(Installs) measures HOW MANY INSTALLS occurred.

These are different measurements.
*/
/*
Segment Share (%) — How much of the campaign's registrations 
came from one customer group.



Segment Registrations — How many people registered from that
customer group.



Campaign Registrations — How many people registered from the 
entire campaign.



× 100 — Turns the answer into a percentage.


*/



-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.4 — Calculate Comparative Shares Using Window Aggregations Where Useful
-- Task: Calculate each segment's share of campaign registrations.
-- (Find how much each segment contributes to its campaign.)

WITH Campaign_Segment_Totals AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        s.Behaviour_Segment,
        SUM(f.Attributed_Registrations)
            AS Total_Registrations
    FROM Fact_Marketing_Staging AS f
    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name,
        s.Behaviour_Segment
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Behaviour_Segment,
    Total_Registrations,
    SUM(Total_Registrations) OVER(
        PARTITION BY Campaign_ID
    ) AS Campaign_Registrations,
    ROUND(
        100.0 * Total_Registrations /
        NULLIF(
            SUM(Total_Registrations) OVER(
                PARTITION BY Campaign_ID
            ), 0
        ), 2
    ) AS Segment_Share_Percent
FROM Campaign_Segment_Totals
ORDER BY
    Campaign_Name,
    Segment_Share_Percent DESC;

-- What is this table telling the business?
-- It shows how much each behaviour segment contributes
-- to the total registrations within its campaign.
--
-- PARTITION BY resets the comparison for each campaign.
-- NULLIF safely handles campaigns with zero registrations.
--
-- A higher share means a larger contribution to volume,
-- not necessarily better conversion or profitability.




-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.5 — Produce Analytical Summaries at Explicitly Stated Grains
-- Task: Create a campaign-level marketing performance summary.
-- (Compare campaigns using totals and cost-efficiency KPIs.)

WITH Campaign_Totals AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        COUNT(*) AS Total_Observations,
        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,
        SUM(f.Attributed_Registrations) AS Total_Registrations,
        SUM(f.Ad_Spend) AS Total_Ad_Spend

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Observations,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent,

    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2)
        AS CPI,

    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2)
        AS CPR

FROM Campaign_Totals

ORDER BY Total_Installs DESC;

/*
BUSINESS INTERPRETATION

Each row represents ONE campaign.

The CTE collects all marketing observations
belonging to the same campaign.

The final SELECT calculates:
- CTR: Percentage of impressions generating clicks.
- CPI: Average advertising cost per install.
- CPR: Average advertising cost per registration.

NULLIF prevents division by zero.
*/



-- 4.7 — CTE + Multidimensional Aggregation
-- 4.7.5 — Produce Analytical Summaries at Explicitly Stated Grains
-- Task: Create a campaign-level marketing performance summary.
-- (Compare campaigns using totals and cost-efficiency KPIs.)

WITH Campaign_Totals AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        COUNT(*) AS Total_Observations,
        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,
        SUM(f.Attributed_Registrations) AS Total_Registrations,
        SUM(f.Ad_Spend) AS Total_Ad_Spend

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Observations,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(
        100.0 * Total_Clicks
        / NULLIF(Total_Impressions, 0),
        2
    ) AS CTR_Percent,

    ROUND(
        Total_Ad_Spend
        / NULLIF(Total_Installs, 0),
        2
    ) AS CPI,

    ROUND(
        Total_Ad_Spend
        / NULLIF(Total_Registrations, 0),
        2
    ) AS CPR

FROM Campaign_Totals

ORDER BY Total_Installs DESC;

/*
BUSINESS INTERPRETATION

Each row represents ONE campaign.

The CTE collects all marketing observations
belonging to the same campaign.

The final SELECT calculates:
- CTR: Percentage of impressions generating clicks.
- CPI: Average advertising cost per install.
- CPR: Average advertising cost per registration.

NULLIF prevents division by zero.
*/

-- 5.1 — Descriptive Analysis / Overall Performance
-- 5.1.1 — Calculate Total Impressions and Clicks
-- Task: Compare impressions and clicks across marketing channels.
-- (Find which channels attract the most attention.)

WITH Channel_Performance AS
(
    SELECT
        c.Marketing_Channel,
        f.Impressions,
        f.Clicks

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
)

SELECT
    Marketing_Channel,
    COUNT(*) AS Total_Observations,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks

FROM Channel_Performance

GROUP BY Marketing_Channel

ORDER BY Total_Clicks DESC;

/*
BUSINESS INTERPRETATION

Each row represents ONE marketing channel.

Total_Observations counts marketing records.
Total_Impressions counts advertisement views.
Total_Clicks counts advertisement clicks.

The business can identify which marketing channels
generate the most advertising exposure and clicks.

The totals across all channels should reconcile to:
2,085,345 impressions and 46,786 clicks.
*/

-- 5.1 — Descriptive Analysis / Overall Performance
-- 5.1.2 — Calculate Total Installs and Registrations
-- Task: Compare installs and registrations by channel.
-- (Find which channels bring in the most new players.)

WITH Channel_Performance AS
(
    SELECT
        c.Marketing_Channel,
        f.Installs,
        f.Attributed_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID
)

SELECT
    Marketing_Channel,
    COUNT(*) AS Total_Observations,
    SUM(Installs) AS Total_Installs,
    SUM(Attributed_Registrations) AS Total_Registrations

FROM Channel_Performance

GROUP BY Marketing_Channel

ORDER BY Total_Installs DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing channel.

Total_Installs shows how many app installs
were generated by each advertising channel.

Total_Registrations shows how many attributed
registrations came from each channel.

The business can identify which channels
contribute the most players to Midnight Arcade.

Expected grand totals:
7,887 installs and 5,652 registrations.
*/



-- 5.1 — Descriptive Analysis / Overall Performance
-- 5.1.3 — Calculate Click-Through Rate
-- Task: Compare click-through rates across channels.
-- (Find which channels turn ad views into clicks.)

WITH Channel_Totals AS
(
    SELECT
        c.Marketing_Channel,
        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        c.Marketing_Channel
)

SELECT
    Marketing_Channel,
    Total_Impressions,
    Total_Clicks,

    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent

FROM Channel_Totals

ORDER BY CTR_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing channel.

CTR measures how often an ad impression
results in a click.

A higher CTR indicates more clicks relative
to the number of impressions.

The client can compare audience engagement
across Paid Search, Paid Social, Paid Video,
and Creator Partnerships.

CTR alone does not measure profitability.
*/


-- 5.1 — Descriptive Analysis / Overall Performance
-- 5.1.4 — Calculate Installation and Registration Conversion Rates
-- Task: Compare conversion rates across marketing channels.
-- (Find which channels turn clicks into registered players.)

WITH Channel_Totals AS
(
    SELECT
        c.Marketing_Channel,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,
        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        c.Marketing_Channel
)

SELECT
    Marketing_Channel,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,

    ROUND(100.0 * Total_Installs / NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Percent,

    ROUND(100.0 * Total_Registrations / NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Percent

FROM Channel_Totals

ORDER BY Click_To_Install_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing channel.

Click_To_Install_Percent:
Out of every 100 ad clicks, how many became installs?

Install_To_Registration_Percent:
Out of every 100 installs, how many became registrations?

The business can compare conversion effectiveness
across different advertising channels.

NULLIF prevents division by zero.

Higher conversion rates do not automatically mean
lower advertising costs or higher profitability.
*/




-- 5.1 — Descriptive Analysis / Overall Performance
-- 5.1.5 — Consolidate Key Metrics into One Analytical Result
-- Task: Build one complete marketing channel KPI summary.
-- (Put marketing results together in one readable report.)
--Can Midnight Arcade see all major marketing KPIs together in a
--single channel-level performance report?
WITH Channel_Totals AS
(
    SELECT
        c.Marketing_Channel,
        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,
        SUM(f.Attributed_Registrations) AS Total_Registrations,
        SUM(f.Ad_Spend) AS Total_Ad_Spend

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        c.Marketing_Channel
)

SELECT
    Marketing_Channel,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent,

    ROUND(100.0 * Total_Installs / NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Percent,

    ROUND(100.0 * Total_Registrations / NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Percent,

    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2)
        AS CPI,

    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2)
        AS CPR

FROM Channel_Totals

ORDER BY Total_Registrations DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing channel.

The report combines:
- Advertising exposure (Impressions)
- Audience engagement (Clicks and CTR)
- App acquisition (Installs)
- Customer acquisition (Registrations)
- Conversion effectiveness (Conversion Rates)
- Financial efficiency (CPI and CPR)

The client can compare volume, conversion rates
and advertising costs in one report.

Lower CPI and CPR indicate cheaper acquisition,
but not necessarily higher customer lifetime value.

NULLIF prevents division by zero.
*/



-- 5.2 — Segmentation Analysis / Customer Behaviour
-- 5.2.1 — Aggregate Registrations by Customer Segment
-- Business question: Which customer behaviour segments generate the most registrations for Midnight Arcade?
-- Task: Count registrations across customer behaviour segments.
-- (Find which groups bring in the most registered players.)

WITH Segment_Registrations AS
(
    SELECT
        s.Behaviour_Segment,
        f.Attributed_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
)

SELECT
    Behaviour_Segment,
    COUNT(*) AS Total_Observations,
    SUM(Attributed_Registrations) AS Total_Registrations

FROM Segment_Registrations

GROUP BY Behaviour_Segment

ORDER BY Total_Registrations DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE customer behaviour segment.

Total_Observations counts marketing records.

Total_Registrations counts attributed registrations
associated with each customer behaviour segment.

The business can identify which customer groups
contribute the most registrations.

Higher registration volume does not necessarily
mean higher conversion rates or customer value.

Expected total registrations: 5,652.
*/




-- 5.2 — Segmentation Analysis / Customer Behaviour
-- 5.2.2 — Compare Known Versus Unknown Segment Registrations
-- Business question: How many Midnight Arcade registrations have a known customer behaviour segment, and how many remain unclassified?
-- Task: Compare registrations with known and unknown segments.
-- (Find how many registered players have a known category.)

WITH Segment_Classification AS
(
    SELECT
        CASE
            WHEN s.Behaviour_Segment = 'Unknown / Unclassified'
                THEN 'Unknown'
            WHEN s.Behaviour_Segment IS NULL
                THEN 'Unknown'
            ELSE 'Known'
        END AS Segment_Status,

        f.Attributed_Registrations

    FROM Fact_Marketing_Staging AS f

    LEFT JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
)

SELECT
    Segment_Status,
    COUNT(*) AS Total_Observations,
    SUM(Attributed_Registrations) AS Total_Registrations

FROM Segment_Classification

GROUP BY Segment_Status

ORDER BY Total_Registrations DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE classification group.

Known:
Registrations linked to an identified
customer behaviour segment.

Unknown:
Registrations with an unknown, unclassified
or missing customer behaviour segment.

The business can assess how much registration
information is available for customer analysis.

Expected registrations:
Known   = 4,973
Unknown = 679
Total   = 5,652
*/





-- 5.2 — Segmentation Analysis / Customer Behaviour
-- 5.2.3 — Calculate Each Segment's Percentage Contribution
-- Business question: What percentage of Midnight Arcade's total registrations comes from each customer behaviour segment?
-- Task: Calculate each segment's share of all registrations.
-- (Find how much each customer group contributes.)

WITH Segment_Totals AS
(
    SELECT
        s.Behaviour_Segment,
        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID

    GROUP BY
        s.Behaviour_Segment
)

SELECT
    Behaviour_Segment,
    Total_Registrations,

    SUM(Total_Registrations) OVER ()
        AS All_Registrations,

    ROUND(100.0 * Total_Registrations /
        NULLIF(SUM(Total_Registrations) OVER (), 0), 2)
        AS Segment_Share_Percent

FROM Segment_Totals

ORDER BY Segment_Share_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE customer behaviour segment.

Total_Registrations:
Registrations from that specific customer group.

All_Registrations:
Registrations from ALL customer groups combined.

Segment_Share_Percent:
How much of the total comes from each group.

SUM() OVER () calculates the overall total
without removing individual segment rows.

The business can identify which customer groups
contribute the largest share of registrations.

Expected overall total: 5,652 registrations.
Expected combined segment share: approximately 100%.
*/



-- 5.2 — Segmentation Analysis / Customer Behaviour
-- 5.2.4 — Rank Segments by Registration Volume
-- Business question: Which Midnight Arcade customer behaviour segments rank highest and lowest in total registrations?
-- Task: Rank customer segments by registrations.
-- (Give each customer group a position based on registrations.)

WITH Segment_Totals AS
(
    SELECT
        s.Behaviour_Segment,
        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID

    GROUP BY
        s.Behaviour_Segment
)

SELECT
    Behaviour_Segment,
    Total_Registrations,

    RANK() OVER (ORDER BY Total_Registrations DESC)
        AS Registration_Rank

FROM Segment_Totals

ORDER BY Registration_Rank;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE customer behaviour segment.

RANK() assigns a position based on registrations.

Rank 1 = Most registrations.
Rank 6 = Fewest registrations, if there are no ties.

If two segments have equal registrations,
RANK() gives them the same position
and skips the following rank number.

The business can identify the largest
contributors to total customer registrations.

Ranking measures volume, not profitability.
*/



-- 5.2 — Segmentation Analysis / Customer Behaviour
-- 5.2.5 — Identify the Strongest Contributing Segments
-- Business question: Which three customer behaviour segments contribute the most registrations, and what percentage of total registrations do they represent?
-- Task: Identify the top three segments and their contribution.
-- (Find the three groups bringing in the most registrations.)

WITH Segment_Totals AS
(
    SELECT
        s.Behaviour_Segment,
        SUM(f.Attributed_Registrations) AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID

    GROUP BY
        s.Behaviour_Segment
),

Segment_Rankings AS
(
    SELECT
        Behaviour_Segment,
        Total_Registrations,

        RANK() OVER (ORDER BY Total_Registrations DESC)
            AS Registration_Rank,

        SUM(Total_Registrations) OVER ()
            AS All_Registrations

    FROM Segment_Totals
)

SELECT
    Behaviour_Segment,
    Total_Registrations,
    Registration_Rank,

    ROUND(100.0 * Total_Registrations / NULLIF(All_Registrations, 0), 2)
        AS Segment_Share_Percent

FROM Segment_Rankings

WHERE Registration_Rank <= 3

ORDER BY Registration_Rank;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE top-ranking customer segment.

Segment_Totals:
Calculates registrations for every customer group.

Segment_Rankings:
Ranks all groups and calculates overall registrations.

Final SELECT:
Shows the top three ranked groups and their
percentage contribution to ALL registrations.

IMPORTANT:
The percentage denominator includes all six
segments, not just the top three.

RANK() includes ties, so more than three rows
could appear if segments share a top-three rank.

The business can identify its largest
sources of registered players.

High registration volume does not necessarily
mean high profitability or conversion efficiency.
*/




-- 5.3 — Comparative Analysis / Campaign Benchmarks
-- 5.3.1 — Calculate Installs for Each Campaign Using a CTE
-- Business question: How many app installs did each Midnight Arcade marketing campaign generate?
-- Task: Calculate total installs for every campaign.
-- (Find how many app installs each campaign generated.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs

FROM Campaign_Installs

ORDER BY Total_Installs DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Installs shows how many app installs
were generated by each campaign.

The business can identify which campaigns
generated the highest and lowest install volumes.

This CTE also prepares campaign-level totals
for comparison against the campaign average
in the next sublisting.

IMPORTANT:
More installs do not automatically mean
better conversion rates or cost efficiency.

Expected:
15 campaigns.
7,887 installs across all campaigns.
*/



-- 5.3 — Comparative Analysis / Campaign Benchmarks
-- 5.3.2 — Calculate the Average Campaign Installation Volume
-- Business question: How many app installs does an average Midnight Arcade marketing campaign generate?
-- Task: Calculate the average installs across all campaigns.
-- (Find how many installs one campaign generates on average.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    COUNT(*) AS Total_Campaigns,
    SUM(Total_Installs) AS All_Installs,

    ROUND(AVG(CAST(Total_Installs AS DECIMAL(18,2))), 2)
        AS Average_Installs_Per_Campaign

FROM Campaign_Installs;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE row.

Total_Campaigns:
How many campaigns were analysed.

All_Installs:
The total installs generated by every campaign.

Average_Installs_Per_Campaign:
How many installs a campaign generates on average.

IMPORTANT:
We calculate campaign totals FIRST, then average
those totals so each campaign has equal weight.

CAST converts integer installs into decimal numbers
so AVG() keeps the fractional part.

This includes campaigns generating zero installs.

The average is a descriptive benchmark,
not a target or a measure of profitability.
*/



-- 5.3 — Comparative Analysis / Campaign Benchmarks
-- 5.3.3 — Compare Each Campaign Against That Average
-- Business question: How does each campaign's installation volume compare with the average across all campaigns?
-- Task: Display each campaign's installs beside the overall average.
-- (Put each campaign's score next to the average score.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    ROUND(AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER (), 2)
        AS Average_Campaign_Installs

FROM Campaign_Installs

ORDER BY Total_Installs DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Installs:
The campaign's actual installation volume.

Average_Campaign_Installs:
The average installation volume across all 15 campaigns.

The same benchmark appears beside every campaign,
allowing the business to compare actual performance.

The average includes campaigns with zero installs.

Expected:
15 rows.
Average_Campaign_Installs = 525.80 in every row.

This compares installation volume only,
not campaign profitability or cost efficiency.
*/



-- 5.3 — Comparative Analysis / Campaign Benchmarks
-- 5.3.4 — Classify Above-Average and Below-Average Campaigns
-- Business question: Which campaigns generate above-average or below-average installation volumes?
-- Task: Classify campaign performance against the average.
-- (Label each campaign based on its installation score.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Benchmarks AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER ()
            AS Average_Campaign_Installs

    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    ROUND(Average_Campaign_Installs, 2)
        AS Average_Campaign_Installs,

    CASE
        WHEN Total_Installs > Average_Campaign_Installs
            THEN 'Above Average'

        WHEN Total_Installs < Average_Campaign_Installs
            THEN 'Below Average'

        ELSE 'At Average'
    END AS Performance_Category

FROM Campaign_Benchmarks

ORDER BY Total_Installs DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

First CTE:
Calculates installation totals for each campaign.

Second CTE:
Adds the overall average installation benchmark.

Final SELECT:
Uses CASE to classify campaign performance.

Above Average = More than 525.80 installs.
Below Average = Fewer than 525.80 installs.
At Average = Exactly equal to the benchmark.

Expected:
6 campaigns above average.
9 campaigns below average.

These categories compare install volume,
not profitability or acquisition efficiency.
*/




-- 5.3 — Comparative Analysis / Campaign Benchmarks
-- 5.3.5 — Calculate the Size of Each Performance Difference
-- Business question: By how many installs and what percentage does each campaign differ from the average?
-- Task: Calculate absolute and percentage differences.
-- (Find how far each campaign is above or below the average.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Benchmarks AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER ()
            AS Average_Campaign_Installs

    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    ROUND(Average_Campaign_Installs, 2)
        AS Average_Campaign_Installs,

    ROUND(Total_Installs - Average_Campaign_Installs, 2)
        AS Install_Difference,

    ROUND(100.0 * (Total_Installs - Average_Campaign_Installs)
        / NULLIF(Average_Campaign_Installs, 0), 2)
        AS Difference_Percent

FROM Campaign_Benchmarks

ORDER BY Install_Difference DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Install_Difference:
How many installs above or below the average.

Difference_Percent:
The difference expressed as a percentage
of the average campaign's installs.

Positive = Above the benchmark.
Negative = Below the benchmark.
Zero = Exactly at the benchmark.

This measures installation volume gaps.
It does not measure statistical significance
or advertising cost efficiency.
*/



-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.1 — Aggregate Marketing Metrics by Month
-- Business question: How many impressions, clicks, installs, registrations and advertising dollars did Midnight Arcade generate each month?
-- Task: Calculate monthly marketing performance totals.
-- (Put each month's marketing numbers together.)

SELECT
    d.Year,
    d.Month,

    SUM(f.Impressions) AS Total_Impressions,
    SUM(f.Clicks) AS Total_Clicks,
    SUM(f.Installs) AS Total_Installs,

    SUM(f.Attributed_Registrations)
        AS Total_Registrations,

    ROUND(SUM(f.Ad_Spend), 2)
        AS Total_Ad_Spend

FROM Fact_Marketing_Staging AS f

INNER JOIN Dim_Date_Staging AS d
    ON f.Date_ID = d.Date_ID

GROUP BY
    d.Year,
    d.Month

ORDER BY
    d.Year,
    d.Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

The query combines all marketing observations
belonging to the same month.

It calculates monthly impressions, clicks,
installs, registrations and advertising spend.

The business can see how marketing activity
changes from January through December.

Expected:
12 monthly rows.

Annual totals should reconcile to:
Impressions = 2,085,345
Clicks = 46,786
Installs = 7,887
Registrations = 5,652
Ad Spend = A$33,450.00
*/



-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.2 — Calculate Monthly Installs and Registrations
-- Business question: How many installs and registrations occurred each month, and what percentage of installs became registrations?
-- Task: Calculate monthly installation and registration performance.
-- (Find how many installs and registrations each month generated.)

WITH Monthly_Conversions AS
(
    SELECT
        d.Year,
        d.Month,

        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    GROUP BY
        d.Year,
        d.Month
)

SELECT
    Year,
    Month,
    Total_Installs,
    Total_Registrations,

    ROUND(100.0 * Total_Registrations
        / NULLIF(Total_Installs, 0), 2)
        AS Registration_Rate_Percent

FROM Monthly_Conversions

ORDER BY
    Year,
    Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

Total_Installs:
The number of app installs recorded that month.

Total_Registrations:
The number of attributed registrations recorded.

Registration_Rate_Percent:
Monthly registrations divided by monthly installs.

The business can compare monthly registration
efficiency alongside installation volume.

IMPORTANT:
This is an aggregate monthly ratio.
It does not prove individual users who installed
in a month also registered in that same month.

NULLIF prevents division by zero.

Expected:
12 rows.
Annual installs = 7,887.
Annual registrations = 5,652.
*/





-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.3 — Retrieve Previous-Month Values Using LAG()
-- Business question: How do monthly installs and registrations compare with the immediately preceding month?
-- Task: Retrieve previous-month installs and registrations.
-- (Show this month's numbers beside last month's numbers.)

WITH Monthly_Performance AS
(
    SELECT
        d.Year,
        d.Month,

        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    GROUP BY
        d.Year,
        d.Month
)

SELECT
    Year,
    Month,
    Total_Installs,

    LAG(Total_Installs, 1) OVER (ORDER BY Year, Month)
        AS Previous_Month_Installs,

    Total_Registrations,

    LAG(Total_Registrations, 1) OVER (ORDER BY Year, Month)
        AS Previous_Month_Registrations

FROM Monthly_Performance

ORDER BY
    Year,
    Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

Total_Installs:
Installs recorded during the current month.

Previous_Month_Installs:
Installs recorded during the preceding month.

Total_Registrations:
Registrations recorded during the current month.

Previous_Month_Registrations:
Registrations recorded during the preceding month.

LAG() looks backward by one row based
on the chronological ORDER BY.

January has NULL previous-month values
because December 2025 is not in this dataset.

IMPORTANT:
LAG() retrieves the preceding available row.
If a calendar month were missing, an additional
calendar validation would be required.

This prepares our data for month-over-month analysis.
*/

-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.4 — Calculate Month-over-Month Absolute Changes
-- Business question: How many additional or fewer installs and registrations did each month generate compared with the previous month?
-- Task: Calculate monthly absolute changes.
-- (Subtract last month's numbers from this month's numbers.)

WITH Monthly_Performance AS
(
    SELECT
        d.Year,
        d.Month,

        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    GROUP BY
        d.Year,
        d.Month
),

Previous_Month AS
(
    SELECT
        Year,
        Month,
        Total_Installs,
        Total_Registrations,

        LAG(Total_Installs, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Installs,

        LAG(Total_Registrations, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Registrations

    FROM Monthly_Performance
)

SELECT
    Year,
    Month,
    Total_Installs,
    Previous_Month_Installs,

    Total_Installs - Previous_Month_Installs
        AS Install_Change,

    Total_Registrations,
    Previous_Month_Registrations,

    Total_Registrations - Previous_Month_Registrations
        AS Registration_Change

FROM Previous_Month

ORDER BY
    Year,
    Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

Install_Change:
Current month's installs minus previous month's installs.

Registration_Change:
Current month's registrations minus previous month's registrations.

Positive = Increase from the previous month.
Negative = Decrease from the previous month.
Zero = No change.

January returns NULL changes because no
December 2025 values are available.

This measures the absolute change in volume,
not the percentage growth rate.
*/



-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.5 — Calculate Month-over-Month Percentage Changes
-- Business question: By what percentage did installs and registrations increase or decrease compared with the previous month?
-- Task: Calculate monthly percentage growth or decline.
-- (Find how much each month's numbers changed in percentage terms.)

WITH Monthly_Performance AS
(
    SELECT
        d.Year,
        d.Month,

        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    GROUP BY
        d.Year,
        d.Month
),

Previous_Month AS
(
    SELECT
        Year,
        Month,
        Total_Installs,
        Total_Registrations,

        LAG(Total_Installs, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Installs,

        LAG(Total_Registrations, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Registrations

    FROM Monthly_Performance
)

SELECT
    Year,
    Month,
    Total_Installs,
    Previous_Month_Installs,

    ROUND(100.0 * (Total_Installs - Previous_Month_Installs)
        / NULLIF(Previous_Month_Installs, 0), 2)
        AS Install_MoM_Percent,

    Total_Registrations,
    Previous_Month_Registrations,

    ROUND(100.0 * (Total_Registrations - Previous_Month_Registrations)
        / NULLIF(Previous_Month_Registrations, 0), 2)
        AS Registration_MoM_Percent

FROM Previous_Month

ORDER BY
    Year,
    Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

Install_MoM_Percent:
Percentage change in installs from the previous month.

Registration_MoM_Percent:
Percentage change in registrations from the previous month.

Positive = Percentage growth.
Negative = Percentage decline.
Zero = No change.

January returns NULL because there is no
previous month in the available dataset.

NULLIF prevents division by zero when
the previous month's total is zero.

These percentages measure relative changes,
not the absolute number of additional users.
*/




-- 5.4 — Time-Series Analysis / Monthly Performance
-- 5.4.6 — Identify Months of Growth and Decline
-- Business question: Which months experienced growth, decline or no change in installs and registrations compared with the previous month?
-- Task: Classify monthly installation and registration trends.
-- (Label each month as growing, declining or unchanged.)

WITH Monthly_Performance AS
(
    SELECT
        d.Year,
        d.Month,

        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    GROUP BY
        d.Year,
        d.Month
),

Previous_Month AS
(
    SELECT
        Year,
        Month,
        Total_Installs,
        Total_Registrations,

        LAG(Total_Installs, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Installs,

        LAG(Total_Registrations, 1) OVER (ORDER BY Year, Month)
            AS Previous_Month_Registrations

    FROM Monthly_Performance
)

SELECT
    Year,
    Month,
    Total_Installs,
    Previous_Month_Installs,

    CASE
        WHEN Previous_Month_Installs IS NULL
            THEN 'No Previous Month'

        WHEN Total_Installs > Previous_Month_Installs
            THEN 'Growth'

        WHEN Total_Installs < Previous_Month_Installs
            THEN 'Decline'

        ELSE 'No Change'
    END AS Install_Trend,

    Total_Registrations,
    Previous_Month_Registrations,

    CASE
        WHEN Previous_Month_Registrations IS NULL
            THEN 'No Previous Month'

        WHEN Total_Registrations > Previous_Month_Registrations
            THEN 'Growth'

        WHEN Total_Registrations < Previous_Month_Registrations
            THEN 'Decline'

        ELSE 'No Change'
    END AS Registration_Trend

FROM Previous_Month

ORDER BY
    Year,
    Month;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE calendar month.

Install_Trend:
Classifies installations as Growth, Decline
or No Change compared with the previous month.

Registration_Trend:
Classifies registrations using the same logic.

January:
No Previous Month because December 2025
is unavailable.

The business can quickly identify periods
of improving or declining performance.

IMPORTANT:
These labels describe month-to-month changes.
They do not explain what caused those changes.
*/



-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.1 — Calculate Total Advertising Spend
-- Business question: How much money did Midnight Arcade spend on advertising during 2026?
-- Task: Calculate total advertising expenditure.
-- (Add together all the money spent on advertisements.)

SELECT
    COUNT(*) AS Total_Observations,

    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend

FROM Fact_Marketing_Staging;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE row.

Total_Observations:
The number of marketing performance records analysed.

Total_Ad_Spend:
The combined advertising expenditure across
all marketing observations.

The business can understand its total
advertising investment for the dataset.

IMPORTANT:
This measures advertising spend only.
It does not include additional fixed costs,
staff costs or other operating expenditure.

Expected:
10,000 observations.
A$33,450.00 total advertising spend.
*/



-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.2 — Calculate Campaign-Level Spend
-- Business question: How much advertising money did Midnight Arcade spend on each marketing campaign, and which campaigns consumed the largest budgets?
-- Task: Calculate advertising expenditure by campaign.
-- (Find how much money was spent on each campaign.)

SELECT
    f.Campaign_ID,
    c.Campaign_Name,

    COUNT(*) AS Total_Observations,

    ROUND(SUM(f.Ad_Spend), 2)
        AS Total_Ad_Spend

FROM Fact_Marketing_Staging AS f

INNER JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID

GROUP BY
    f.Campaign_ID,
    c.Campaign_Name

ORDER BY Total_Ad_Spend DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Observations:
The number of marketing performance records
belonging to that campaign.

Total_Ad_Spend:
The total advertising money allocated
to that campaign in the dataset.

The business can identify which campaigns
received the largest and smallest budgets.

IMPORTANT:
High spending does not automatically mean
poor efficiency or strong performance.

We need to compare advertising spend against
installs and registrations in later sublistings.

Expected:
15 campaigns.
Combined advertising spend = A$33,450.00.
*/

-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.3 — Calculate Cost per Install
-- Business question: How much advertising money does Midnight Arcade spend to generate one app install for each marketing campaign?
-- Task: Calculate campaign-level cost per install (CPI).
-- (Find how much advertising money each install costs.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Ad_Spend) AS Total_Ad_Spend,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,

    ROUND(Total_Ad_Spend, 2)
        AS Total_Ad_Spend,

    Total_Installs,

    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install

FROM Campaign_Performance

ORDER BY
    CASE WHEN Total_Installs = 0 THEN 1 ELSE 0 END,
    Cost_Per_Install ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Ad_Spend:
How much the campaign spent on advertising.

Total_Installs:
How many app installs the campaign generated.

Cost_Per_Install:
Advertising spend divided by total installs.

Lower CPI = Less money spent per install.
Higher CPI = More money spent per install.

NULLIF prevents division by zero.

A campaign with zero installs receives NULL CPI,
meaning its CPI is undefined, not zero.

IMPORTANT:
CPI measures acquisition cost efficiency,
not customer quality, revenue or profitability.
*/


-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.4 — Calculate Cost per Registration
-- Business question: How much advertising money did each Midnight Arcade campaign spend per attributed registration?
-- Task: Calculate campaign-level cost per registration (CPR).
-- (Find how much advertising money each registration costs.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Ad_Spend) AS Total_Ad_Spend,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,

    ROUND(Total_Ad_Spend, 2)
        AS Total_Ad_Spend,

    Total_Registrations,

    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Campaign_Performance

ORDER BY
    CASE WHEN Total_Registrations = 0 THEN 1 ELSE 0 END,
    Cost_Per_Registration ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Ad_Spend:
The campaign's total advertising expenditure.

Total_Registrations:
The campaign's attributed registrations.

Cost_Per_Registration:
Advertising spend divided by registrations.

Lower CPR = Lower advertising cost per registration.
Higher CPR = Higher advertising cost per registration.

NULLIF prevents division by zero.

Campaigns with zero registrations receive NULL CPR.

ORDER BY places campaigns with valid CPR first
and campaigns with undefined CPR last.

IMPORTANT:
CPR measures registration acquisition cost.
It does not measure customer lifetime value,
profitability or registration quality.
*/

-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.5 — Compare Acquisition Efficiency Across Campaigns
-- Business question: Which campaigns achieve lower acquisition costs than the overall CPI and CPR benchmarks?
-- Task: Compare campaign CPI and CPR against overall benchmarks.
-- (Compare each campaign's costs with the business averages.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Ad_Spend) AS Total_Ad_Spend,
        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Benchmarks AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Ad_Spend,
        Total_Installs,
        Total_Registrations,

        SUM(Total_Ad_Spend) OVER ()
            AS All_Ad_Spend,

        SUM(Total_Installs) OVER ()
            AS All_Installs,

        SUM(Total_Registrations) OVER ()
            AS All_Registrations

    FROM Campaign_Performance
)

SELECT
    Campaign_ID,
    Campaign_Name,

    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2)
        AS Campaign_CPI,

    ROUND(All_Ad_Spend / NULLIF(All_Installs, 0), 2)
        AS Overall_CPI,

    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2)
        AS Campaign_CPR,

    ROUND(All_Ad_Spend / NULLIF(All_Registrations, 0), 2)
        AS Overall_CPR

FROM Campaign_Benchmarks

ORDER BY
    CASE WHEN Total_Registrations = 0 THEN 1 ELSE 0 END,
    Campaign_CPR ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Campaign_CPI:
The campaign's advertising cost per install.

Overall_CPI:
The business-wide advertising cost per install.

Campaign_CPR:
The campaign's advertising cost per registration.

Overall_CPR:
The business-wide advertising cost per registration.

Lower campaign costs than the overall benchmarks
indicate better relative acquisition efficiency.

The benchmarks use total spend divided by
total acquisitions, NOT average campaign costs.

Campaigns with zero acquisitions return NULL
for the corresponding acquisition cost.

IMPORTANT:
Low CPI or CPR does not automatically mean
high profitability or strong customer quality.
*/



-- 5.5 — Financial Analysis / Acquisition Efficiency
-- 5.5.6 — Identify Efficient and Inefficient Advertising Investments
-- Business question: Which campaigns acquire installs and registrations below the overall cost benchmarks, and which require further investigation?
-- Task: Classify campaigns using their CPI and CPR.
-- (Label campaigns according to their acquisition costs.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Ad_Spend) AS Total_Ad_Spend,
        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Costs AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        Total_Registrations,

        Total_Ad_Spend / NULLIF(Total_Installs, 0)
            AS Campaign_CPI,

        Total_Ad_Spend / NULLIF(Total_Registrations, 0)
            AS Campaign_CPR,

        SUM(Total_Ad_Spend) OVER ()
            / NULLIF(SUM(Total_Installs) OVER (), 0)
            AS Overall_CPI,

        SUM(Total_Ad_Spend) OVER ()
            / NULLIF(SUM(Total_Registrations) OVER (), 0)
            AS Overall_CPR

    FROM Campaign_Performance
)

SELECT
    Campaign_ID,
    Campaign_Name,

    ROUND(Campaign_CPI, 2) AS Campaign_CPI,
    ROUND(Overall_CPI, 2) AS Overall_CPI,

    ROUND(Campaign_CPR, 2) AS Campaign_CPR,
    ROUND(Overall_CPR, 2) AS Overall_CPR,

    CASE
        WHEN Total_Installs = 0 OR Total_Registrations = 0
            THEN 'Requires Investigation'

        WHEN Campaign_CPI < Overall_CPI
         AND Campaign_CPR < Overall_CPR
            THEN 'Efficient'

        WHEN Campaign_CPI > Overall_CPI
         AND Campaign_CPR > Overall_CPR
            THEN 'Inefficient'

        ELSE 'Mixed Efficiency'
    END AS Efficiency_Category

FROM Campaign_Costs

ORDER BY
    CASE
        WHEN Total_Installs = 0 OR Total_Registrations = 0
            THEN 1 ELSE 0
    END,
    Campaign_CPR ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Efficient:
Both CPI and CPR are below overall benchmarks.

Inefficient:
Both CPI and CPR are above overall benchmarks.

Mixed Efficiency:
The campaign does not meet either complete rule.

Requires Investigation:
At least one acquisition metric is undefined
because the campaign recorded zero acquisitions.

Comparisons use unrounded costs for accuracy.

IMPORTANT:
These are relative acquisition-cost categories.
They do not establish overall profitability.

A campaign focused on awareness or waitlist
signups may require different KPIs.
*/



-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.1 — Aggregate Performance by Campaign
-- Business question: What are the total installs, registrations and advertising spend for each marketing campaign, ready for performance ranking?
-- Task: Prepare campaign performance totals for ranking.
-- (Collect each campaign's important numbers together.)

SELECT
    f.Campaign_ID,
    c.Campaign_Name,

    SUM(f.Installs) AS Total_Installs,

    SUM(f.Attributed_Registrations)
        AS Total_Registrations,

    ROUND(SUM(f.Ad_Spend), 2)
        AS Total_Ad_Spend

FROM Fact_Marketing_Staging AS f

INNER JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID

GROUP BY
    f.Campaign_ID,
    c.Campaign_Name

ORDER BY Total_Installs DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Installs:
The number of app installs attributed to a campaign.

Total_Registrations:
The number of registrations attributed to a campaign.

Total_Ad_Spend:
The campaign's total advertising expenditure.

Together, these metrics prepare the dataset
for ranking campaigns by volume and cost efficiency.

IMPORTANT:
This query prepares the ranking inputs;
it does not assign ranks yet.

Expected:
15 campaigns.
7,887 installs.
5,652 registrations.
A$33,450.00 advertising spend.
*/




-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.2 — Rank Campaigns by Installs
-- Business question: How do Midnight Arcade's 15 marketing campaigns rank from highest to lowest based on total app installations?
-- Task: Rank campaigns by installation volume.
-- (Give each campaign a position based on its total installs.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    RANK() OVER (ORDER BY Total_Installs DESC)
        AS Install_Rank

FROM Campaign_Installs

ORDER BY
    Install_Rank,
    Campaign_ID;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Total_Installs:
The number of installs generated by the campaign.

Install_Rank:
The campaign's position based on total installs.

Rank 1 = Highest installation volume.

RANK() gives the same rank to campaigns
with equal installs and skips the next position.

The business can identify which campaigns
generate the largest installation volumes.

IMPORTANT:
This measures acquisition volume,
not advertising cost efficiency.

Expected:
15 campaigns.
Google Game Search = Rank 1.
Championship Interest List = Rank 15.
*/




-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.3 — Rank Campaigns by Cost Efficiency
-- Business question: How do marketing campaigns rank from most to least cost-efficient based on CPI?
-- Task: Rank campaigns by cost per install.
-- (Give the cheapest valid cost per install first place.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Ad_Spend) AS Total_Ad_Spend,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Costs AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        Total_Ad_Spend / NULLIF(Total_Installs, 0)
            AS Cost_Per_Install

    FROM Campaign_Performance
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    ROUND(Cost_Per_Install, 2)
        AS Cost_Per_Install,

    CASE
        WHEN Cost_Per_Install IS NULL THEN NULL

        ELSE RANK() OVER
        (
            ORDER BY
                CASE WHEN Cost_Per_Install IS NULL
                    THEN 1 ELSE 0 END,
                Cost_Per_Install ASC
        )
    END AS Efficiency_Rank

FROM Campaign_Costs
ORDER BY
    CASE WHEN Total_Installs = 0 THEN 1 ELSE 0 END,
    Cost_Per_Install ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Cost_Per_Install:
Advertising spend divided by installs.

Efficiency_Rank:
The campaign's position based on CPI.

Rank 1 = Lowest valid CPI.
Higher ranks = More expensive installs.

Campaigns with no installs have NULL CPI.
They are not assigned an efficiency rank.

Ranking uses unrounded CPI values
to avoid artificial ties caused by rounding.

IMPORTANT:
A NULL CPI does not mean free installs
or superior cost efficiency.

This ranking measures acquisition cost,
not profitability or customer quality.

Expected:
15 campaigns.
14 valid CPI rankings.
1 undefined CPI.
*/




-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.4 — Identify the Top Three Campaigns
-- Business question: Which three marketing campaigns generated the highest number of app installs?
-- Task: Identify the top three campaigns by installs.
-- (Find the three campaigns bringing in the most installs.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Rankings AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        RANK() OVER (ORDER BY Total_Installs DESC)
            AS Install_Rank

    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Install_Rank

FROM Campaign_Rankings

WHERE Install_Rank <= 3

ORDER BY
    Install_Rank,
    Campaign_ID;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE top-ranked campaign.

First CTE:
Calculates installs for all 15 campaigns.

Second CTE:
Ranks campaigns from highest to lowest installs.

Final SELECT:
Returns campaigns ranked 1, 2 or 3.

These campaigns generate the highest
installation volumes in the dataset.

IMPORTANT:
RANK() includes ties at qualifying ranks,
so more than three rows are possible.

High installation volume does not necessarily
mean low acquisition cost or high profitability.
*/


-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.5 — Identify the Bottom Three Campaigns
-- Business question: Which three marketing campaigns generated the fewest app installs?
-- Task: Identify the bottom three campaigns by installs.
-- (Find the three campaigns with the fewest installs.)

WITH Campaign_Installs AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Rankings AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        RANK() OVER (ORDER BY Total_Installs ASC)
            AS Bottom_Rank

    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Bottom_Rank

FROM Campaign_Rankings

WHERE Bottom_Rank <= 3

ORDER BY
    Bottom_Rank,
    Campaign_ID;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE bottom-ranked campaign.

First CTE:
Calculates installs for all campaigns.

Second CTE:
Ranks campaigns from FEWEST to MOST installs.

Final SELECT:
Returns the three lowest installation ranks.

Rank 1 = Fewest installs.
Rank 3 = Third-fewest installs.

IMPORTANT:
RANK() includes ties, potentially returning
more than three campaigns.

A low-install campaign is not automatically
unsuccessful if its actual objective was
awareness, waitlist signups or another KPI.
*/




-- 5.6 — Ranking Analysis / Campaign Performance
-- 5.6.6 — Compare Campaign Rankings Using Different Metrics
-- Business question: How do campaign rankings differ when measured by installation volume versus cost per install?
-- Task: Compare volume rankings against efficiency rankings.
-- (See how each campaign's position changes when we change the metric.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Installs) AS Total_Installs,
        SUM(f.Ad_Spend) AS Total_Ad_Spend

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
),

Campaign_Costs AS
(
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,

        Total_Ad_Spend / NULLIF(Total_Installs, 0)
            AS Cost_Per_Install

    FROM Campaign_Performance
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,

    RANK() OVER (ORDER BY Total_Installs DESC)
        AS Install_Rank,

    ROUND(Cost_Per_Install, 2)
        AS Cost_Per_Install,

    CASE
        WHEN Cost_Per_Install IS NULL THEN NULL
        ELSE RANK() OVER
        (
            ORDER BY
                CASE WHEN Cost_Per_Install IS NULL
                    THEN 1 ELSE 0 END,
                Cost_Per_Install ASC
        )
    END AS Efficiency_Rank

FROM Campaign_Costs

ORDER BY
    Total_Installs DESC,
    Campaign_ID;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

Install_Rank:
Rank 1 generates the MOST installs.

Efficiency_Rank:
Rank 1 has the LOWEST valid cost per install.

These rankings measure different things.

A campaign may generate many installs
without having the cheapest CPI.

A campaign may have few installs
but acquire each install at a low cost.

Campaigns with zero installs receive NULL CPI
and NULL efficiency rank.

IMPORTANT:
The rankings use unrounded CPI values.
The final ORDER BY uses installation volume
to avoid referencing a newly calculated alias.

Expected:
15 campaigns.
14 valid efficiency rankings.
1 NULL efficiency rank.
*/




-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.1 — Calculate Campaign Conversion Rates
-- Business question: Which campaigns convert impressions into clicks, clicks into installs, and installs into registrations most effectively?
-- Task: Calculate conversion rates for each campaign.
-- (Find where customers move successfully through the funnel.)

WITH Campaign_Performance AS
(
    SELECT
        f.Campaign_ID,
        c.Campaign_Name,

        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    GROUP BY
        f.Campaign_ID,
        c.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,

    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,

    ROUND(100.0 * Total_Clicks
        / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent,

    ROUND(100.0 * Total_Installs
        / NULLIF(Total_Clicks, 0), 2)
        AS Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations
        / NULLIF(Total_Installs, 0), 2)
        AS Registration_Rate_Percent

FROM Campaign_Performance

ORDER BY
    Install_Rate_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE marketing campaign.

CTR_Percent:
The percentage of impressions producing clicks.

Install_Rate_Percent:
The percentage of clicks producing installs.

Registration_Rate_Percent:
The ratio of registrations to installs.

These three measures describe different
stages of the marketing conversion funnel.

The business can identify campaigns with
strong engagement but weaker conversion,
or strong conversion despite fewer clicks.

NULLIF prevents division by zero.

IMPORTANT:
These are aggregate attributed funnel ratios,
not individual-user conversion probabilities.

Different campaign objectives may require
different performance benchmarks.

Expected:
15 campaigns.
Overall CTR = 2.24%.
Overall Install Rate = 16.86%.
Overall Registration Rate = 71.66%.
*/



-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.2 — Calculate City Conversion Rates
-- Business question: Which Australian cities convert impressions into clicks, clicks into installs, and installs into registrations most effectively?
-- Task: Calculate funnel conversion rates by city.
-- (Find how well advertising works in each city.)

WITH City_Performance AS
(
    SELECT
        g.City,

        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    GROUP BY
        g.City
)

SELECT
    City,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,

    ROUND(100.0 * Total_Clicks
        / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent,

    ROUND(100.0 * Total_Installs
        / NULLIF(Total_Clicks, 0), 2)
        AS Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations
        / NULLIF(Total_Installs, 0), 2)
        AS Registration_Rate_Percent

FROM City_Performance

ORDER BY
    Install_Rate_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE Australian city.

CTR_Percent:
Percentage of impressions resulting in clicks.

Install_Rate_Percent:
Percentage of clicks resulting in installs.

Registration_Rate_Percent:
Registrations divided by installs.

The business can compare marketing funnel
performance across different Australian cities.

A city with strong CTR but weak Install Rate
may require further investigation.

IMPORTANT:
High conversion rates do not automatically
mean high installation volume or profitability.

These are aggregate attributed funnel ratios.

Expected:
5 Australian cities.
Overall CTR = 2.24%.
Overall Install Rate = 16.86%.
Overall Registration Rate = 71.66%.
*/

-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.3 — Calculate Platform Conversion Rates
-- Business question: How do Android and iOS compare in converting impressions into clicks, clicks into installs, and installs into registrations?
-- Task: Calculate conversion rates for each platform.
-- (Find which platform moves users through the funnel better.)

WITH Platform_Performance AS
(
    SELECT
        p.Platform_Name,

        SUM(f.Impressions) AS Total_Impressions,
        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs,

        SUM(f.Attributed_Registrations)
            AS Total_Registrations

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Platform_Staging AS p
        ON f.Platform_ID = p.Platform_ID

    GROUP BY
        p.Platform_Name
)

SELECT
    Platform_Name,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,

    ROUND(100.0 * Total_Clicks
        / NULLIF(Total_Impressions, 0), 2)
        AS CTR_Percent,

    ROUND(100.0 * Total_Installs
        / NULLIF(Total_Clicks, 0), 2)
        AS Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations
        / NULLIF(Total_Installs, 0), 2)
        AS Registration_Rate_Percent

FROM Platform_Performance

ORDER BY
    Install_Rate_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE mobile platform.

CTR_Percent:
Percentage of impressions generating clicks.

Install_Rate_Percent:
Percentage of clicks generating installs.

Registration_Rate_Percent:
Registrations divided by installs.

The business can compare Android and iOS
at three different marketing funnel stages.

A platform may generate stronger engagement
but weaker installation or registration rates.

IMPORTANT:
These are aggregate attributed funnel ratios.

Differences between platforms do not
automatically establish their causes.

Expected:
2 platform rows: Android and iOS.

Combined totals:
Impressions = 2,085,345.
Clicks = 46,786.
Installs = 7,887.
Registrations = 5,652.
*/




-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.4 — Compare Each Group Against a Suitable Benchmark
-- Business question: Which Australian cities perform above or below the overall click-to-install conversion benchmark?
-- Task: Compare city installation rates against the business benchmark.
-- (Find which cities convert clicks into installs better than average.)

WITH City_Performance AS
(
    SELECT
        g.City,

        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    GROUP BY
        g.City
),

City_Benchmarks AS
(
    SELECT
        City,
        Total_Clicks,
        Total_Installs,

        100.0 * Total_Installs
            / NULLIF(Total_Clicks, 0)
            AS City_Install_Rate,

        100.0 * SUM(Total_Installs) OVER ()
            / NULLIF(SUM(Total_Clicks) OVER (), 0)
            AS Overall_Install_Rate

    FROM City_Performance
)

SELECT
    City,
    Total_Clicks,
    Total_Installs,

    ROUND(City_Install_Rate, 2)
        AS City_Install_Rate_Percent,

    ROUND(Overall_Install_Rate, 2)
        AS Overall_Install_Rate_Percent,

    CASE
        WHEN City_Install_Rate IS NULL
          OR Overall_Install_Rate IS NULL
            THEN 'Insufficient Data'

        WHEN City_Install_Rate > Overall_Install_Rate
            THEN 'Above Benchmark'

        WHEN City_Install_Rate < Overall_Install_Rate
            THEN 'Below Benchmark'

        ELSE 'At Benchmark'
    END AS Benchmark_Status

FROM City_Benchmarks

ORDER BY
    City_Install_Rate_Percent DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE Australian city.

City_Install_Rate:
The city's percentage of clicks producing installs.

Overall_Install_Rate:
The business-wide click-to-install percentage,
calculated using all clicks and installs.

Benchmark_Status:
Labels each city above or below that benchmark.

IMPORTANT:
We compare unrounded rates for accuracy.

The overall benchmark is weighted by total clicks,
not calculated by averaging city percentages.

Above or below benchmark does not establish
statistical significance or explain causation.

Expected:
5 Australian cities.
Overall installation rate = 16.86%.
*/


-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.5 — Identify Statistically Descriptive Performance Gaps
-- Business question: How far is each city's installation rate from the overall benchmark?
-- Task: Calculate conversion gaps in percentage points.
-- (Find how much better or worse each city converts.)

WITH City_Performance AS
(
    SELECT
        g.City,

        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    GROUP BY
        g.City
),

City_Benchmarks AS
(
    SELECT
        City,
        Total_Clicks,
        Total_Installs,

        100.0 * Total_Installs
            / NULLIF(Total_Clicks, 0)
            AS City_Install_Rate,

        100.0 * SUM(Total_Installs) OVER ()
            / NULLIF(SUM(Total_Clicks) OVER (), 0)
            AS Overall_Install_Rate

    FROM City_Performance
)

SELECT
    City,
    Total_Clicks,
    Total_Installs,

    ROUND(City_Install_Rate, 2)
        AS City_Install_Rate_Percent,

    ROUND(Overall_Install_Rate, 2)
        AS Overall_Install_Rate_Percent,

    ROUND(City_Install_Rate - Overall_Install_Rate, 2)
        AS Gap_Percentage_Points

FROM City_Benchmarks

ORDER BY Gap_Percentage_Points DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE Australian city.

City_Install_Rate:
The city's click-to-install conversion rate.

Overall_Install_Rate:
The business-wide conversion benchmark.

Gap_Percentage_Points:
The city's rate minus the overall benchmark.

Positive = City performs above benchmark.
Negative = City performs below benchmark.
Zero = City matches the benchmark.

IMPORTANT:
Percentage-point differences are not the same
as percentage growth rates.

These are descriptive performance gaps,
not statistical significance tests.

Expected:
5 cities.
Overall benchmark approximately 16.86%.
*/





SELECT DISTINCT
    g.City,

    SUM(f.Clicks) OVER (PARTITION BY g.City)
        AS Total_Clicks,

    SUM(f.Installs) OVER (PARTITION BY g.City)
        AS Total_Installs

FROM Fact_Marketing_Staging AS f

INNER JOIN Dim_Geography_Staging AS g
    ON f.Country_ID = g.Country_ID

ORDER BY g.City;




-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.6 — Flag Areas Requiring Further Investigation
-- Business question: Which cities fall below the overall click-to-install conversion benchmark?
-- Task: Flag cities requiring further investigation.
-- (Find which cities need a closer look.)

WITH City_Performance AS
(
    SELECT
        g.City,

        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    GROUP BY
        g.City
),

City_Benchmarks AS
(
    SELECT
        City,
        Total_Clicks,
        Total_Installs,

        100.0 * Total_Installs
            / NULLIF(Total_Clicks, 0)
            AS City_Install_Rate,

        100.0 * SUM(Total_Installs) OVER ()
            / NULLIF(SUM(Total_Clicks) OVER (), 0)
            AS Overall_Install_Rate

    FROM City_Performance
)

SELECT
    City,

    ROUND(City_Install_Rate, 2)
        AS City_Install_Rate_Percent,

    ROUND(Overall_Install_Rate, 2)
        AS Overall_Install_Rate_Percent,

    ROUND(City_Install_Rate - Overall_Install_Rate, 2)
        AS Gap_Percentage_Points,

    CASE
        WHEN City_Install_Rate IS NULL
          OR Overall_Install_Rate IS NULL
            THEN 'Insufficient Data'

        WHEN City_Install_Rate < Overall_Install_Rate
            THEN 'Requires Investigation'

        ELSE 'Meets Benchmark'
    END AS Investigation_Flag

FROM City_Benchmarks

ORDER BY
    City_Install_Rate ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE Australian city.

Gap_Percentage_Points:
How far each city's conversion rate is
above or below the overall benchmark.

Requires Investigation:
The city's conversion rate is below benchmark.

Meets Benchmark:
The city meets or exceeds the benchmark.

Insufficient Data:
The conversion rate cannot be calculated.

IMPORTANT:
These flags identify areas for further analysis.
They do not prove that a city has a marketing problem.

Differences may reflect audience characteristics,
campaign mix, platforms or other factors.
*/

-- 5.7 — Diagnostic Analysis / Conversion Problems
-- 5.7.6 — Flag Areas Requiring Further Investigation
-- Business question: Which cities fall below the overall click-to-install conversion benchmark?
-- Task: Flag cities requiring further investigation.
-- (Find which cities need a closer look.)

WITH City_Performance AS
(
    SELECT
        g.City,

        SUM(f.Clicks) AS Total_Clicks,
        SUM(f.Installs) AS Total_Installs

    FROM Fact_Marketing_Staging AS f

    INNER JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    GROUP BY
        g.City
),

City_Benchmarks AS
(
    SELECT
        City,
        Total_Clicks,
        Total_Installs,

        100.0 * Total_Installs
            / NULLIF(Total_Clicks, 0)
            AS City_Install_Rate,

        100.0 * SUM(Total_Installs) OVER ()
            / NULLIF(SUM(Total_Clicks) OVER (), 0)
            AS Overall_Install_Rate

    FROM City_Performance
)

SELECT
    City,

    ROUND(City_Install_Rate, 2)
        AS City_Install_Rate_Percent,

    ROUND(Overall_Install_Rate, 2)
        AS Overall_Install_Rate_Percent,

    ROUND(City_Install_Rate - Overall_Install_Rate, 2)
        AS Gap_Percentage_Points,

    CASE
        WHEN City_Install_Rate IS NULL
          OR Overall_Install_Rate IS NULL
            THEN 'Insufficient Data'

        WHEN City_Install_Rate < Overall_Install_Rate
            THEN 'Requires Investigation'

        ELSE 'Meets Benchmark'
    END AS Investigation_Flag

FROM City_Benchmarks

ORDER BY
    City_Install_Rate ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row represents ONE Australian city.

Gap_Percentage_Points:
How far each city's conversion rate is
above or below the overall benchmark.

Requires Investigation:
The city's conversion rate is below benchmark.

Meets Benchmark:
The city meets or exceeds the benchmark.

Insufficient Data:
The conversion rate cannot be calculated.

IMPORTANT:
These flags identify areas for further analysis.
They do not prove that a city has a marketing problem.

Differences may reflect audience characteristics,
campaign mix, platforms or other factors.
*/



-- 5.8 — Data-Quality Analysis / Business Reliability
-- 5.8.1 — Identify Unresolved NULL Values in Important Metrics
-- Business question: Are unresolved NULL values affecting our core marketing KPIs?
-- Task: Count missing values in important analytical columns.
-- (Check whether any important marketing numbers are missing.)

SELECT
    COUNT(*) AS Total_Observations,

    SUM(CASE WHEN Impressions IS NULL
        THEN 1 ELSE 0 END) AS Missing_Impressions,

    SUM(CASE WHEN Clicks IS NULL
        THEN 1 ELSE 0 END) AS Missing_Clicks,

    SUM(CASE WHEN Installs IS NULL
        THEN 1 ELSE 0 END) AS Missing_Installs,

    SUM(CASE WHEN Attributed_Registrations IS NULL
        THEN 1 ELSE 0 END) AS Missing_Registrations,

    SUM(CASE WHEN Ad_Spend IS NULL
        THEN 1 ELSE 0 END) AS Missing_Ad_Spend,

    SUM(CASE
        WHEN Impressions IS NULL
          OR Clicks IS NULL
          OR Installs IS NULL
          OR Attributed_Registrations IS NULL
          OR Ad_Spend IS NULL
        THEN 1 ELSE 0
    END) AS Observations_With_Missing_Metrics

FROM Fact_Marketing_Staging;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE summary row.

Each Missing_ column counts how many observations
have NULL in that specific marketing metric.

Observations_With_Missing_Metrics:
Counts records with at least one missing
important marketing metric.

A record with multiple missing metrics
is counted only once in this final column.

IMPORTANT:
NULL means the value is missing or unknown.
Zero is not the same as NULL.

SUM() can ignore NULL values, which means
missing data may distort reported KPIs.

Investigate missing values before deciding
whether to clean, exclude or retain records.
*/




-- 5.8 — Data-Quality Analysis / Business Reliability
-- 5.8.2 — Identify Invalid or Contradictory Business Values
-- Business question: Are any marketing metrics negative or logically inconsistent?
-- Task: Count invalid and contradictory marketing observations.
-- (Find numbers that break our basic marketing rules.)

SELECT
    COUNT(*) AS Total_Observations,

    SUM(CASE
        WHEN Impressions < 0 OR Clicks < 0
          OR Installs < 0
          OR Attributed_Registrations < 0
          OR Ad_Spend < 0
        THEN 1 ELSE 0
    END) AS Negative_Value_Records,

    SUM(CASE
        WHEN Clicks > Impressions
        THEN 1 ELSE 0
    END) AS Clicks_Exceed_Impressions,

    SUM(CASE
        WHEN Impressions = 0 AND Clicks > 0
        THEN 1 ELSE 0
    END) AS Clicks_Without_Impressions,

    SUM(CASE
        WHEN Clicks = 0 AND Installs > 0
        THEN 1 ELSE 0
    END) AS Installs_Without_Clicks,

    SUM(CASE
        WHEN Installs = 0
         AND Attributed_Registrations > 0
        THEN 1 ELSE 0
    END) AS Registrations_Without_Installs

FROM Fact_Marketing_Staging;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE summary row.

Negative_Value_Records:
Observations containing negative marketing metrics.

Clicks_Exceed_Impressions:
Observations with more clicks than impressions.

Clicks_Without_Impressions:
Clicks recorded despite zero impressions.

Installs_Without_Clicks:
Installs recorded despite zero clicks.

Registrations_Without_Installs:
Registrations recorded despite zero installs.

IMPORTANT:
These are diagnostic checks, not automatic
proof that each flagged record is erroneous.

Attribution timing, organic activity and
different measurement windows may explain
some apparent funnel contradictions.

Investigate flagged records before modifying data.
*/



-- 5.8 — Data-Quality Analysis / Business Reliability
-- 5.8.3 — Identify Remaining Duplicate or Relationship Exceptions
-- Business question: Are any marketing IDs duplicated or dimension relationships broken?
-- Task: Count duplicate IDs and unmatched foreign keys.
-- (Find repeated observation IDs or missing dimension matches.)

WITH Relationship_Check AS
(
    SELECT
        f.Marketing_Performance_ID,

        ROW_NUMBER() OVER
        (
            PARTITION BY f.Marketing_Performance_ID
            ORDER BY f.Marketing_Performance_ID
        ) AS Duplicate_Row_Number,

        CASE WHEN d.Date_ID IS NULL
            THEN 1 ELSE 0 END AS Date_Exception,

        CASE WHEN c.Campaign_ID IS NULL
            THEN 1 ELSE 0 END AS Campaign_Exception,

        CASE WHEN g.Country_ID IS NULL
            THEN 1 ELSE 0 END AS Geography_Exception,

        CASE WHEN p.Platform_ID IS NULL
            THEN 1 ELSE 0 END AS Platform_Exception,

        CASE WHEN s.CustomerSegment_ID IS NULL
            THEN 1 ELSE 0 END AS Segment_Exception

    FROM Fact_Marketing_Staging AS f

    LEFT JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    LEFT JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    LEFT JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    LEFT JOIN Dim_Platform_Staging AS p
        ON f.Platform_ID = p.Platform_ID

    LEFT JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
)

SELECT
    COUNT(*) AS Total_Observations,

    SUM(CASE WHEN Duplicate_Row_Number > 1
        THEN 1 ELSE 0 END) AS Duplicate_ID_Records,

    SUM(Date_Exception) AS Unmatched_Date_Records,
    SUM(Campaign_Exception) AS Unmatched_Campaign_Records,
    SUM(Geography_Exception) AS Unmatched_Geography_Records,
    SUM(Platform_Exception) AS Unmatched_Platform_Records,
    SUM(Segment_Exception) AS Unmatched_Segment_Records,

    SUM(CASE
        WHEN Date_Exception = 1
          OR Campaign_Exception = 1
          OR Geography_Exception = 1
          OR Platform_Exception = 1
          OR Segment_Exception = 1
        THEN 1 ELSE 0
    END) AS Observations_With_Broken_Relationships

FROM Relationship_Check;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE summary row.

Duplicate_ID_Records:
Counts additional observations sharing
the same Marketing_Performance_ID.

Unmatched_..._Records:
Counts observations without a matching
record in each dimension table.

Observations_With_Broken_Relationships:
Counts observations with at least ONE
unmatched dimension relationship.

An observation with several broken
relationships is counted only once here.

IMPORTANT:
LEFT JOIN preserves marketing observations
even if a dimension match is missing.

ROW_NUMBER() identifies repeated IDs.

This check assumes dimension keys are unique,
as established during earlier validation.

Expected:
10,000 observations.
Zero duplicate ID records.
Zero unmatched relationship records.
*/



-- 5.8 — Data-Quality Analysis / Business Reliability
-- 5.8.4 — Calculate the Number of Affected Records
-- Business question: How many marketing observations have at least one unresolved data-quality issue, and what percentage do they represent?
-- Task: Calculate total affected records and their percentage.
-- (Find how much of our marketing data has problems.)

WITH Quality_Check AS
(
    SELECT
        f.Marketing_Performance_ID,

        ROW_NUMBER() OVER
        (
            PARTITION BY f.Marketing_Performance_ID
            ORDER BY f.Marketing_Performance_ID
        ) AS Duplicate_Row_Number,

        CASE
            WHEN f.Impressions IS NULL
              OR f.Clicks IS NULL
              OR f.Installs IS NULL
              OR f.Attributed_Registrations IS NULL
              OR f.Ad_Spend IS NULL
              OR f.Impressions < 0
              OR f.Clicks < 0
              OR f.Installs < 0
              OR f.Attributed_Registrations < 0
              OR f.Ad_Spend < 0
              OR f.Clicks > f.Impressions
              OR f.Installs > f.Clicks
              OR f.Attributed_Registrations > f.Installs
              OR d.Date_ID IS NULL
              OR c.Campaign_ID IS NULL
              OR g.Country_ID IS NULL
              OR p.Platform_ID IS NULL
              OR s.CustomerSegment_ID IS NULL
            THEN 1 ELSE 0
        END AS Quality_Issue_Flag

    FROM Fact_Marketing_Staging AS f

    LEFT JOIN Dim_Date_Staging AS d
        ON f.Date_ID = d.Date_ID

    LEFT JOIN Dim_Campaign_Staging AS c
        ON f.Campaign_ID = c.Campaign_ID

    LEFT JOIN Dim_Geography_Staging AS g
        ON f.Country_ID = g.Country_ID

    LEFT JOIN Dim_Platform_Staging AS p
        ON f.Platform_ID = p.Platform_ID

    LEFT JOIN Dim_CustomerSegment_Staging AS s
        ON f.CustomerSegment_ID = s.CustomerSegment_ID
),

Affected_Records AS
(
    SELECT
        Marketing_Performance_ID,

        CASE
            WHEN Duplicate_Row_Number > 1
              OR Quality_Issue_Flag = 1
            THEN 1 ELSE 0
        END AS Is_Affected

    FROM Quality_Check
)

SELECT
    COUNT(*) AS Total_Observations,

    SUM(Is_Affected) AS Affected_Observations,

    COUNT(*) - SUM(Is_Affected)
        AS Unaffected_Observations,

    ROUND(100.0 * SUM(Is_Affected) / NULLIF(COUNT(*), 0), 2)
        AS Affected_Percent

FROM Affected_Records;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE summary row.

First CTE:
Checks for NULLs, invalid values,
duplicate IDs and broken relationships.

Second CTE:
Flags observations with any detected issue.

Final SELECT:
Counts affected and unaffected observations
and calculates the affected percentage.

An observation with several problems
is counted only once.

IMPORTANT:
This combines our previously established
data-quality screening rules.

It assumes dimension keys are unique.

A zero result means no issues were detected
by these checks, not that every possible
data-quality problem has been ruled out.
*/



-- 5.8 — Data-Quality Analysis / Business Reliability
-- 5.8.5 — Assess Which Exceptions Could Affect KPI Reliability
-- Business question: Do unresolved data-quality exceptions threaten the reliability of Midnight Arcade's core KPIs?
-- Task: Assess KPI reliability using data-quality results.
-- (Check whether missing or invalid numbers could affect our KPIs.)

WITH KPI_Quality AS
(
    SELECT
        COUNT(*) AS Total_Observations,

        SUM(CASE
            WHEN Impressions IS NULL OR Impressions < 0
            THEN 1 ELSE 0
        END) AS Impression_Issues,

        SUM(CASE
            WHEN Clicks IS NULL OR Clicks < 0
              OR Clicks > Impressions
            THEN 1 ELSE 0
        END) AS Click_Issues,

        SUM(CASE
            WHEN Installs IS NULL OR Installs < 0
              OR Installs > Clicks
            THEN 1 ELSE 0
        END) AS Install_Issues,

        SUM(CASE
            WHEN Attributed_Registrations IS NULL
              OR Attributed_Registrations < 0
              OR Attributed_Registrations > Installs
            THEN 1 ELSE 0
        END) AS Registration_Issues,

        SUM(CASE
            WHEN Ad_Spend IS NULL OR Ad_Spend < 0
            THEN 1 ELSE 0
        END) AS Ad_Spend_Issues

    FROM Fact_Marketing_Staging
)

SELECT
    Total_Observations,
    Impression_Issues,
    Click_Issues,
    Install_Issues,
    Registration_Issues,
    Ad_Spend_Issues,

    CASE
        WHEN Impression_Issues = 0
         AND Click_Issues = 0
         AND Install_Issues = 0
         AND Registration_Issues = 0
         AND Ad_Spend_Issues = 0
        THEN 'Passed Quality Checks'

        ELSE 'Requires KPI Investigation'
    END AS KPI_Reliability_Status

FROM KPI_Quality;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The result contains ONE summary row.

Each issue column identifies how many observations
have missing or invalid values affecting that KPI.

Passed Quality Checks:
All five metrics passed the specified checks.

Requires KPI Investigation:
At least one metric contains detected exceptions
that could undermine reported KPIs.

IMPORTANT:
This assessment is based on the tested rules.

Passing does not establish complete KPI accuracy,
attribution validity or external reconciliation.

Conversion rates also depend on the reliability
of their numerator and denominator metrics.
*/



/* WE FINISH WHAT WE STARTED */ 

-- 6.1 — CTE + Window Average / Overall Benchmark
-- 6.1.1 — Aggregate Campaign Installation Totals
-- Business question: How many total installs did each marketing campaign generate?
-- Task: Calculate total installs for each campaign using a CTE.
-- (Add up all installs belonging to each campaign.)

WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs
FROM Campaign_Installs
ORDER BY Total_Installs DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row shows the installation volume generated by one campaign.
The business can identify which campaigns delivered the most installs.

IMPORTANT:
This measures installation volume, not cost efficiency.
Confirm the result against the campaign dimension and fact totals.
*/



-- 6.1 — CTE + Window Average / Overall Benchmark
-- 6.1.2 — Calculate Overall Average Campaign Performance
-- Business question: What is the average installs per campaign?
-- Task: Compare campaign totals against the overall average.
-- (Find each campaign's installs and the average for all campaigns.)

WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
        AS Average_Campaign_Installs
FROM Campaign_Installs
ORDER BY Total_Installs DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row shows a campaign's total installations alongside
the overall average number of installs per campaign.

The business can identify which campaigns perform above
or below the benchmark by comparing the two values.

IMPORTANT:
The average is calculated across campaigns, not fact rows.
The benchmark includes all campaigns returned by the CTE.
*/



-- 6.1 — CTE + Window Average / Overall Benchmark
-- 6.1.3 — Calculate Campaign Deviation from Average
-- Business question: How far is each campaign from the average?
-- Task: Calculate the installation gap against the benchmark.
-- (Subtract average installs from each campaign's installs.)

WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
),

Campaign_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
            AS Average_Campaign_Installs
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Average_Campaign_Installs,
    ROUND(Total_Installs - Average_Campaign_Installs, 2)
        AS Installs_Deviation
FROM Campaign_Benchmark
ORDER BY Installs_Deviation DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows how many installs each campaign generated above
or below the overall campaign average.

Positive deviation = Above average.
Negative deviation = Below average.
Zero deviation = Exactly average.

IMPORTANT:
This measures installation volume, not cost efficiency.
*/

-- 6.1 — CTE + Window Average / Overall Benchmark
-- 6.1.3 — Calculate Campaign Deviation from Average
-- Business question: By how many installs does each Midnight 
--Arcade campaign exceed or fall below the overall campaign average?
-- Task: Calculate the installation gap against the benchmark.
-- (Subtract average installs from each campaign's installs.)

WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
),

Campaign_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
            AS Average_Campaign_Installs
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Average_Campaign_Installs,
    ROUND(Total_Installs - Average_Campaign_Installs, 2)
        AS Installs_Deviation
FROM Campaign_Benchmark
ORDER BY Installs_Deviation DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows how many installs each campaign generated above
or below the overall campaign average.
: Which Midnight Arcade campaigns generated more 
installs than the overall campaign average?

Positive deviation = Above average.
Negative deviation = Below average.
Zero deviation = Exactly average.

IMPORTANT:
This measures installation volume, not cost efficiency.
*/

-- 6.1 — CTE + Window Average / Overall Benchmark
-- 6.1.4 — Filter Above-Average Campaigns
-- Business question: Which campaigns exceed average installs?
-- Task: Return only campaigns above the overall benchmark.
-- (Keep campaigns with more installs than the average.)

WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
),

Campaign_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
            AS Average_Campaign_Installs
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Average_Campaign_Installs,
    ROUND(Total_Installs - Average_Campaign_Installs, 2)
        AS Installs_Deviation
FROM Campaign_Benchmark
WHERE Total_Installs > Average_Campaign_Installs
ORDER BY Installs_Deviation DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows only campaigns generating more installs than
the overall campaign average.

The deviation shows how many additional installs
each campaign delivered above the benchmark.

IMPORTANT:
Above-average installation volume does not
automatically indicate better cost efficiency.
*/






/*
===========================================================
KERNEL 6.1 — CTE + Window Average / Overall Benchmark
SUBLISTING 6.1.4 — Filter Above-Average Campaigns

BUSINESS QUESTION:
Which Midnight Arcade campaigns generated more installs
than the overall campaign average?

METHOD:
BUSINESS QUESTION → SQL SNIFF TEST → CODE CONSTRUCTION

GOLDEN RULE:
FIRST calculate → THEN benchmark → FINALLY compare.
===========================================================
*/


-- ========================================================
-- STEP 1 — BREAK THE BUSINESS QUESTION INTO SQL TASKS
-- ========================================================

-- QUESTION PHRASE: "Which campaigns?"
-- SQL: SELECT Campaign_ID, Campaign_Name
-- WHY: We need to identify the campaigns.

-- QUESTION PHRASE: "Generated installs"
-- SQL: SUM(Installs)
-- WHY: Add together installation records for each campaign.

-- QUESTION PHRASE: "Per campaign"
-- SQL: GROUP BY Campaign_ID, Campaign_Name
-- WHY: Each campaign must have its own installation total.

-- QUESTION PHRASE: "Overall campaign average"
-- SQL: AVG(Total_Installs) OVER()
-- WHY: Average the campaign totals, not individual fact rows.

-- QUESTION PHRASE: "More than the average"
-- SQL: WHERE Total_Installs > Average_Campaign_Installs
-- WHY: Keep only campaigns exceeding the benchmark.

-- QUESTION PHRASE: "Which campaigns performed best?"
-- SQL: ORDER BY Installs_Deviation DESC
-- WHY: Display the largest positive differences first.


-- ========================================================
-- STEP 2 — BUILD THE FIRST CALCULATION
-- ========================================================

-- BUSINESS PHRASE:
-- "How many installs did each campaign generate?"

-- THINK:
-- Campaign names come from Dim_Campaign_Staging.
-- Installation records come from Fact_Marketing_Staging.

-- SNIFF:
-- JOIN + SUM + GROUP BY

-- BUILD:

-- SELECT C.Campaign_ID, C.Campaign_Name
-- Add SUM(F.Installs) AS Total_Installs
-- FROM Fact_Marketing_Staging AS F
-- INNER JOIN Dim_Campaign_Staging AS C
--     ON F.Campaign_ID = C.Campaign_ID
-- GROUP BY C.Campaign_ID, C.Campaign_Name

-- RESULT:
-- One row per campaign with its total installs.

-- EXAMPLE:
-- Google_FY26_Game_Search = 1660 installs.


-- ========================================================
-- STEP 3 — SNIFF THE FIRST CTE
-- ========================================================

-- BUSINESS PHRASE:
-- "Calculate campaign totals BEFORE calculating an average."

-- ASK:
-- Do I need to calculate something FIRST,
-- then use that result to calculate something ELSE?

-- ANSWER: YES → USE A CTE.

-- STRUCTURE:

-- WITH Campaign_Installs AS (
--     SELECT
--         C.Campaign_ID,
--         C.Campaign_Name,
--         SUM(F.Installs) AS Total_Installs
--     FROM Fact_Marketing_Staging AS F
--     INNER JOIN Dim_Campaign_Staging AS C
--         ON F.Campaign_ID = C.Campaign_ID
--     GROUP BY C.Campaign_ID, C.Campaign_Name
-- )

-- RESULT:
-- Campaign_Installs temporarily holds campaign totals.

-- REMEMBER:
-- FIRST calculate → THEN use.


-- ========================================================
-- STEP 4 — CALCULATE THE OVERALL CAMPAIGN AVERAGE
-- ========================================================

-- BUSINESS PHRASE:
-- "What is the average installation volume per campaign?"

-- SNIFF:
-- AVG() OVER()

-- SQL EXPRESSION:
-- AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
--     AS Average_Campaign_Installs

-- CONSTRUCTION:

-- 1. Start with Total_Installs.
-- 2. CAST it as DECIMAL(18,2) to preserve fractions.
-- 3. Wrap the converted value inside AVG().
-- 4. Add OVER() to retain individual campaign rows.
-- 5. Give the calculated column a descriptive alias.

-- ACTUAL DATA:
-- Total installs across 15 campaigns = 7887.
-- Average campaign installs = 7887 / 15 = 525.80.

-- IMPORTANT:
-- This is NOT the average installs per marketing record.
-- It is the average of 15 campaign installation totals.


-- ========================================================
-- STEP 5 — SNIFF THE SECOND CTE
-- ========================================================

-- BUSINESS PHRASE:
-- "Find campaigns generating MORE installs than average."

-- WE NEED:
-- Total_Installs > Average_Campaign_Installs

-- PROBLEM:
-- SQL Server cannot filter a window calculation using
-- WHERE at the same SELECT level where it is calculated.

-- SOLUTION:
-- Store the calculated average inside another CTE.

-- STRUCTURE:

-- Campaign_Benchmark AS (
--     SELECT
--         Campaign_ID,
--         Campaign_Name,
--         Total_Installs,
--         AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER()
--             AS Average_Campaign_Installs
--     FROM Campaign_Installs
-- )

-- RESULT:
-- Each campaign now has its total installs and benchmark.

-- REMEMBER:
-- FIRST CTE = Campaign totals.
-- SECOND CTE = Campaign average.


-- ========================================================
-- STEP 6 — CONSTRUCT THE FINAL SELECT
-- ========================================================

-- BUSINESS PHRASE:
-- "Which campaigns generated MORE than the average?"

-- SNIFF:
-- SELECT + WHERE

-- SQL:
-- SELECT
--     Campaign_ID,
--     Campaign_Name,
--     Total_Installs,
--     Average_Campaign_Installs
-- FROM Campaign_Benchmark
-- WHERE Total_Installs > Average_Campaign_Installs

-- RESULT:
-- Only above-average campaigns remain.

-- EXPECTED:
-- 6 campaigns based on the verified 6.1.2 results.


-- ========================================================
-- STEP 7 — ADD BUSINESS INTERPRETATION
-- ========================================================

-- BUSINESS PHRASE:
-- "By how many installs did each campaign exceed average?"

-- SNIFF:
-- Subtraction + ROUND()

-- SQL:
-- ROUND(Total_Installs - Average_Campaign_Installs, 2)
--     AS Installs_Deviation

-- EXAMPLE:
-- Google Game Search = 1660 installs.
-- Campaign average = 525.80 installs.
-- Deviation = 1660 - 525.80 = +1134.20 installs.

-- POSITIVE = Above average.
-- NEGATIVE = Below average.
-- ZERO = Exactly average.


-- ========================================================
-- STEP 8 — SORT THE FINAL BUSINESS REPORT
-- ========================================================

-- BUSINESS PHRASE:
-- "Show the strongest campaigns first."

-- SNIFF:
-- ORDER BY DESC

-- SQL:
-- ORDER BY Installs_Deviation DESC, Campaign_ID ASC;

-- WHY:
-- Largest positive deviations appear first.
-- Campaign_ID provides consistent ordering for ties.


-- ========================================================
-- FINAL MENTAL FLOW — MEMORISE THIS
-- ========================================================

-- BUSINESS QUESTION
--     |
--     V
-- Which campaigns?
--     JOIN campaign names with marketing data
--     |
--     V
-- How many installs?
--     SUM(Installs) + GROUP BY Campaign
--     |
--     V
-- Need these totals for another calculation?
--     YES → CTE 1: Campaign_Installs
--     |
--     V
-- What is the overall campaign average?
--     AVG(Total_Installs) OVER()
--     |
--     V
-- Need to filter using this average?
--     YES → CTE 2: Campaign_Benchmark
--     |
--     V
-- Which campaigns exceed the average?
--     WHERE Total_Installs > Average_Campaign_Installs
--     |
--     V
-- By how much?
--     ROUND(Total_Installs - Average_Campaign_Installs, 2)
--     |
--     V
-- Show strongest first?
--     ORDER BY Installs_Deviation DESC
--     |
--     V
-- FINAL BUSINESS REPORT


/*
===========================================================
THE FIVE QUESTIONS TO ASK BEFORE WRITING SQL

1. WHAT?
   What does the business want to see?
   → SELECT

2. WHERE FROM?
   Which tables contain the required information?
   → FROM / JOIN

3. HOW?
   What calculations or grouping are required?
   → SUM / AVG / GROUP BY / OVER

4. FIRST OR SECOND?
   Must one result be calculated before another?
   → CTE

5. WHICH RESULTS?
   What must be filtered, compared and sorted?
   → WHERE / ROUND / ORDER BY


MASTER RULE:

READ THE QUESTION.
TRANSLATE EACH PHRASE INTO SQL.
BUILD EACH CALCULATION IN LOGICAL ORDER.
VERIFY THE RESULT.

FIRST → THEN → FINALLY.

HASBUNALLAHU WA NI'MAL WAKEEL.
WE MARCH!
===========================================================
*/




-- 6.2 — PARTITION BY / Channel Benchmark
-- 6.2.1 — Aggregate Installs by Campaign and Marketing Channel
-- Business question (full): How many total installs did each
-- campaign generate, and which marketing channel does it belong to?
-- Business question (short): Installs per campaign within each channel?
-- Task: Aggregate campaign installs with their marketing channels.
-- (Add each campaign's installs and show its channel.)

WITH Channel_Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs
FROM Channel_Campaign_Installs
ORDER BY Marketing_Channel ASC,
         Total_Installs DESC,
         Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each campaign's installation volume is displayed alongside
its marketing channel.

This allows the business to identify campaign performance
within different channels.

IMPORTANT:
The next sublisting will calculate the average campaign
installs separately within each marketing channel.
*/



-- 6.2 — PARTITION BY / Channel Benchmark
-- 6.2.2 — Average Campaign Installs Within Each Channel
-- Business question (full): Calculate total installs for each
-- campaign and average campaign installs separately per channel.
-- Business question (short): What is each channel's campaign average?
-- Task: Calculate channel-specific campaign benchmarks.
-- (Find each campaign's installs and its channel's average.)

WITH Channel_Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Channel_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2)))
            OVER(PARTITION BY Marketing_Channel)
            AS Average_Channel_Installs
    FROM Channel_Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Average_Channel_Installs
FROM Channel_Benchmark
ORDER BY Marketing_Channel ASC,
         Total_Installs DESC,
         Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each campaign is compared with the average installation
volume of campaigns belonging to its own marketing channel.

Unlike the overall campaign average, this benchmark is
calculated independently for each marketing channel.

IMPORTANT:
The benchmark represents average installs per campaign,
not average installs per individual marketing record.
*/




-- 6.2 — PARTITION BY / Channel Benchmark
-- 6.2.3 — Compare Campaign Performance Against Channel Average
-- Business question (full): For every campaign, display its
-- total installs, marketing channel and channel average, then
-- calculate how far above or below that average it performed.
-- Business question (short): How far is each campaign from
-- its own marketing channel's average installation total?
-- Task: Calculate each campaign's deviation from its channel average.
-- (Subtract the channel average from each campaign's installs.)

WITH Channel_Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Channel_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2)))
            OVER(PARTITION BY Marketing_Channel)
            AS Average_Channel_Installs
    FROM Channel_Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Average_Channel_Installs,
    ROUND(Total_Installs - Average_Channel_Installs, 2)
        AS Installs_Deviation
FROM Channel_Benchmark
ORDER BY Marketing_Channel ASC,
         Installs_Deviation DESC,
         Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each campaign's installation performance relative
to the average campaign within its own marketing channel.

Positive deviation = Above channel average.
Negative deviation = Below channel average.
Zero deviation = Equal to channel average.

IMPORTANT:
This is an installation-volume comparison, not a
measurement of cost efficiency or profitability.
*/


-- 6.2 — PARTITION BY / Channel Benchmark
-- 6.2.4 — Identify Campaigns Outperforming Their Peers
-- Business question (full): For each campaign, calculate
-- total installs and its channel's average campaign installs.
-- Return only campaigns above their channel average, showing
-- the campaign, channel, totals, benchmark and positive gap.
-- Business question (short): Which campaigns exceed their
-- own channel's average installs, and by how much?
-- Task: Filter above-average campaigns within each channel.
-- (Keep campaigns that beat their own channel's average.)

WITH Channel_Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Channel_Benchmark AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2)))
            OVER(PARTITION BY Marketing_Channel)
            AS Average_Channel_Installs
    FROM Channel_Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Average_Channel_Installs,
    ROUND(Total_Installs - Average_Channel_Installs, 2)
        AS Installs_Deviation
FROM Channel_Benchmark
WHERE Total_Installs > Average_Channel_Installs
ORDER BY Marketing_Channel ASC,
         Installs_Deviation DESC,
         Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows only the campaigns generating more installations
than the average campaign in their own marketing channel.

The positive deviation identifies how many additional
installs each qualifying campaign generated.

IMPORTANT:
This compares campaign installation volume, not
advertising efficiency, revenue or profitability.
*/


-- 6.3 — Sequential CTEs / Multi-Step Analysis
-- 6.3.1 — CTE 1: Calculate Campaign Totals
-- Business question (full): For each marketing campaign,
-- calculate total impressions, clicks, installs, registrations
-- and advertising spend, displaying one row per campaign.
-- Business question (short): What are the five campaign totals?
-- Task: Prepare campaign totals for subsequent calculations.
-- (Add up each campaign's marketing activity and spending.)

WITH Campaign_Totals AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend
FROM Campaign_Totals
ORDER BY Total_Installs DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row summarises the marketing activity and advertising
expenditure associated with one campaign.

The campaign totals provide the foundation for calculating
conversion rates and classifying campaign performance.

IMPORTANT:
This query calculates absolute totals, not conversion rates.
The next sublisting builds upon these aggregated results.
*/

-- 6.3 — Sequential CTEs / Multi-Step Analysis
-- 6.3.2 — CTE 2: Calculate Conversion Rates
-- Business question (full): For each marketing campaign,
-- calculate click-through, click-to-install and
-- install-to-registration rates using aggregated totals.
-- Business question (short): What are each campaign's
-- three marketing conversion rates?
-- Task: Calculate campaign-level percentage metrics.
-- (Divide each activity total by the previous funnel total.)

WITH Campaign_Totals AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name
),

Campaign_Conversion_Rates AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Impressions,
        Total_Clicks,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,

        ROUND(100.0 * Total_Clicks /
            NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,

        ROUND(100.0 * Total_Registrations /
            NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent

    FROM Campaign_Totals
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    CTR_Percent,
    Install_Rate_Percent,
    Registration_Rate_Percent
FROM Campaign_Conversion_Rates
ORDER BY Total_Installs DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows how effectively each campaign converts impressions
into clicks, clicks into installs, and installs into
attributed registrations.

These percentages help identify where campaigns
perform strongly or lose momentum in the marketing funnel.

IMPORTANT:
NULLIF protects calculations against division by zero.
A campaign with zero installs has an undefined
install-to-registration rate, represented by NULL.
*/




-- 6.3 — Sequential CTEs / Multi-Step Analysis
-- 6.3.3 — CTE 3: Apply Performance Classifications
-- Business question (full): Calculate campaign totals and
-- conversion rates, then classify each campaign's click-to-
-- install performance into high, moderate, low or no installs.
-- Business question (short): Which campaigns have high,
-- moderate or low install-conversion performance?
-- Task: Classify campaign performance using CASE.
-- (Give campaigns a label based on their install rate.)

WITH Campaign_Totals AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
),

Campaign_Conversion_Rates AS (
    SELECT
        *,
        ROUND(100.0 * Total_Clicks /
            NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,

        ROUND(100.0 * Total_Registrations /
            NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent
    FROM Campaign_Totals
),

Campaign_Classifications AS (
    SELECT
        *,
        CASE
            WHEN Total_Installs = 0 THEN 'No Installs'
            WHEN Install_Rate_Percent >= 20 THEN 'High'
            WHEN Install_Rate_Percent >= 10 THEN 'Moderate'
            ELSE 'Low'
        END AS Performance_Category
    FROM Campaign_Conversion_Rates
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    CTR_Percent,
    Install_Rate_Percent,
    Registration_Rate_Percent,
    Performance_Category
FROM Campaign_Classifications
ORDER BY Total_Installs DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each campaign's marketing performance and assigns
a category based on its click-to-install conversion rate.

High = 20% or above.
Moderate = 10% to below 20%.
Low = Below 10%, with installs.
No Installs = Zero installations.

IMPORTANT:
These thresholds are illustrative analytical rules,
not statistically validated industry benchmarks.
An awareness or waitlist campaign may have different goals.
*/



-- 6.3 — Sequential CTEs / Multi-Step Analysis
-- 6.3.4 — Final SELECT: Filter and Return Desired Records
-- Business question (full): Calculate campaign totals,
-- conversion rates and performance classifications.
-- Return only High campaigns with install rates >= 20%,
-- displaying their metrics from highest to lowest rate.
-- Business question (short): Which campaigns achieved
-- High install conversion, and which performed best?
-- Task: Filter High-performing campaigns in the outer query.
-- (Show only campaigns where at least 20% of clicks became installs.)

WITH Campaign_Totals AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY C.Campaign_ID, C.Campaign_Name
),

Campaign_Conversion_Rates AS (
    SELECT
        *,
        ROUND(100.0 * Total_Clicks /
            NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,

        ROUND(100.0 * Total_Registrations /
            NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent
    FROM Campaign_Totals
),

Campaign_Classifications AS (
    SELECT
        *,
        CASE
            WHEN Total_Installs = 0 THEN 'No Installs'
            WHEN Install_Rate_Percent >= 20 THEN 'High'
            WHEN Install_Rate_Percent >= 10 THEN 'Moderate'
            ELSE 'Low'
        END AS Performance_Category
    FROM Campaign_Conversion_Rates
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    CTR_Percent,
    Install_Rate_Percent,
    Registration_Rate_Percent,
    Performance_Category
FROM Campaign_Classifications
WHERE Performance_Category = 'High'
ORDER BY Install_Rate_Percent DESC, Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies campaigns with click-to-install conversion
rates of at least 20%, sorted by conversion performance.

These campaigns convert a relatively high proportion
of their clicks into installations.

IMPORTANT:
The 20% threshold is an illustrative analytical rule.
High conversion does not necessarily indicate
the highest volume, profitability or cost efficiency.
*/



-- 6.4 — Multiple CTEs / Monthly Efficiency
-- 6.4.1 — CTE 1: Aggregate Monthly Marketing Activity
-- Business question: What are the monthly marketing totals
-- across all campaigns, platforms and cities during 2026?
-- Task: Aggregate five performance measures by month.
-- (Add up marketing activity separately for each month.)

WITH Monthly_Marketing_Totals AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY D.Year, D.Month
)

SELECT
    Year,
    Month,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend
FROM Monthly_Marketing_Totals
ORDER BY Year ASC, Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows marketing activity and advertising expenditure
for each calendar month of 2026.

The monthly totals provide the foundation for calculating
conversion rates and acquisition costs.
*/



-- 6.4 — Multiple CTEs / Monthly Efficiency
-- 6.4.1 — CTE 1: Aggregate Monthly Marketing Activity

/*
BUSINESS QUESTION:

For each month of 2026, combine all Midnight Arcade
marketing performance records across every campaign,
platform and Australian city.

Calculate total impressions, clicks, installs,
attributed registrations and advertising spend
separately for each month.

Display one row per calendar month, ordered
chronologically from January to December.
*/

WITH Monthly_Marketing_Totals AS (       -- Store monthly calculations for later use
    SELECT                              -- "Calculate the following totals"
        D.Year,                         -- "Of 2026"
        D.Month,                        -- "For each month"
        SUM(F.Impressions)              -- "Total impressions"
            AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,  -- "Total clicks"
        SUM(F.Installs) AS Total_Installs, -- "Total installs"
        SUM(F.Attributed_Registrations) -- "Total attributed registrations"
            AS Total_Registrations,
        SUM(F.Ad_Spend)                 -- "Total advertising spend"
            AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F    -- "All marketing performance records"
    INNER JOIN Dim_Date_Staging AS D   -- "Combine with calendar information"
        ON F.Date_ID = D.Date_ID        -- "Match each record to its date"
    WHERE D.Year = 2026                -- "For 2026"
    GROUP BY D.Year, D.Month            -- "Separately for each month"
)

SELECT                                  -- "Display one row per calendar month"
    Year,                               -- "Year"
    Month,                              -- "Month"
    Total_Impressions,                  -- "Total impressions"
    Total_Clicks,                       -- "Total clicks"
    Total_Installs,                     -- "Total installs"
    Total_Registrations,                -- "Total attributed registrations"
    Total_Ad_Spend                      -- "Total advertising spend"
FROM Monthly_Marketing_Totals           -- "Use our calculated monthly totals"
ORDER BY Year ASC, Month ASC;           -- "January to December, chronologically"


 -- 6.4 — Multiple CTEs / Monthly Efficiency
-- 6.4.2 — CTE 2: Calculate Monthly Acquisition Rates and Costs
-- Business question (full): For each month of 2026,
-- calculate marketing totals, three funnel conversion rates,
-- cost per install and cost per registration, then display
-- all results in chronological order.
-- Business question (short): What are the monthly
-- conversion rates and acquisition costs?
-- Task: Calculate monthly marketing efficiency metrics.
-- (Use monthly totals to calculate percentages and costs.)

;WITH Monthly_Marketing_Totals AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Monthly_Efficiency AS (
    SELECT
        Year,
        Month,
        Total_Impressions,
        Total_Clicks,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,

        ROUND(100.0 * Total_Clicks /
            NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,

        ROUND(100.0 * Total_Registrations /
            NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Installs, 0), 2) AS Cost_Per_Install,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Registrations, 0), 2) AS Cost_Per_Registration

    FROM Monthly_Marketing_Totals
)

SELECT
    Year,
    Month,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    CTR_Percent,
    Install_Rate_Percent,
    Registration_Rate_Percent,
    Cost_Per_Install,
    Cost_Per_Registration
FROM Monthly_Efficiency
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows monthly marketing activity alongside conversion
rates and acquisition costs for Midnight Arcade.

Each row represents one calendar month of 2026.

The business can identify changes in conversion
performance and advertising cost efficiency.

IMPORTANT:
NULLIF prevents division by zero.
Conversion rates use monthly aggregated totals.
Cost per install = Total Ad Spend / Total Installs.
Cost per registration = Total Ad Spend / Total Registrations.
*/




-- 6.4 — Multiple CTEs / Monthly Efficiency
-- 6.4.3 — Compare Monthly Efficiency Against Annual Benchmark
-- Business question (full): For each month of 2026,
-- calculate monthly conversion rates and acquisition costs,
-- then compare them against annual benchmarks calculated
-- using the combined totals across all 12 months.
-- Business question (short): How does monthly efficiency
-- compare with the overall annual performance?
-- Task: Calculate monthly and annual efficiency benchmarks.
-- (Compare each month's performance with the whole year.)

;WITH Monthly_Marketing_Totals AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY D.Year, D.Month
),

Monthly_Efficiency AS (
    SELECT
        Year,
        Month,
        Total_Impressions,
        Total_Clicks,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2)
            AS Monthly_Install_Rate,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Installs, 0), 2)
            AS Monthly_Cost_Per_Install,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Registrations, 0), 2)
            AS Monthly_Cost_Per_Registration

    FROM Monthly_Marketing_Totals
),

Annual_Benchmark AS (
    SELECT
        Year,
        Month,
        Monthly_Install_Rate,
        Monthly_Cost_Per_Install,
        Monthly_Cost_Per_Registration,

        ROUND(100.0 * SUM(Total_Installs) OVER() /
            NULLIF(SUM(Total_Clicks) OVER(), 0), 2)
            AS Annual_Install_Rate,

        ROUND(SUM(Total_Ad_Spend) OVER() /
            NULLIF(SUM(Total_Installs) OVER(), 0), 2)
            AS Annual_Cost_Per_Install,

        ROUND(SUM(Total_Ad_Spend) OVER() /
            NULLIF(SUM(Total_Registrations) OVER(), 0), 2)
            AS Annual_Cost_Per_Registration

    FROM Monthly_Efficiency
)

SELECT
    Year,
    Month,
    Monthly_Install_Rate,
    Annual_Install_Rate,
    Monthly_Cost_Per_Install,
    Annual_Cost_Per_Install,
    Monthly_Cost_Per_Registration,
    Annual_Cost_Per_Registration
FROM Annual_Benchmark
ORDER BY Year ASC, Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row compares one month's installation conversion
and acquisition costs against the annual benchmarks.

Higher install conversion rates indicate more installs
per click.

Lower acquisition costs indicate less advertising spend
per attributed installation or registration.

IMPORTANT:
Annual rates use combined annual totals, NOT averages
of monthly percentages or monthly cost ratios.

The annual benchmarks are repeated for all 12 months.
This makes comparisons easier.

The next sublisting will calculate numerical differences.
*/



-- 6.4 — Multiple CTEs / Monthly Efficiency
-- 6.4.4 — Final SELECT: Return Monthly Performance Differences
-- Business question (full): For each month of 2026,
-- calculate monthly install rates and acquisition costs,
-- compare them against annual benchmarks, and calculate
-- the differences in percentage points and Australian dollars.
-- Business question (short): How far above or below
-- annual efficiency benchmarks did each month perform?
-- Task: Calculate monthly deviations from annual benchmarks.
-- (Subtract annual averages from monthly performance values.)

;WITH Monthly_Marketing_Totals AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations) AS Total_Registrations,
        SUM(F.Ad_Spend) AS Total_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY D.Year, D.Month
),

Monthly_Efficiency AS (
    SELECT
        Year,
        Month,
        Total_Clicks,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,

        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Clicks, 0), 2)
            AS Monthly_Install_Rate,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Installs, 0), 2)
            AS Monthly_Cost_Per_Install,

        ROUND(Total_Ad_Spend /
            NULLIF(Total_Registrations, 0), 2)
            AS Monthly_Cost_Per_Registration
    FROM Monthly_Marketing_Totals
),

Annual_Benchmark AS (
    SELECT
        Year,
        Month,
        Monthly_Install_Rate,
        Monthly_Cost_Per_Install,
        Monthly_Cost_Per_Registration,

        ROUND(100.0 * SUM(Total_Installs) OVER() /
            NULLIF(SUM(Total_Clicks) OVER(), 0), 2)
            AS Annual_Install_Rate,

        ROUND(SUM(Total_Ad_Spend) OVER() /
            NULLIF(SUM(Total_Installs) OVER(), 0), 2)
            AS Annual_Cost_Per_Install,

        ROUND(SUM(Total_Ad_Spend) OVER() /
            NULLIF(SUM(Total_Registrations) OVER(), 0), 2)
            AS Annual_Cost_Per_Registration
    FROM Monthly_Efficiency
)

SELECT
    Year,
    Month,

    Monthly_Install_Rate,
    Annual_Install_Rate,
    ROUND(Monthly_Install_Rate - Annual_Install_Rate, 2)
        AS Install_Rate_Gap_PP,

    Monthly_Cost_Per_Install,
    Annual_Cost_Per_Install,
    ROUND(Monthly_Cost_Per_Install - Annual_Cost_Per_Install, 2)
        AS Cost_Per_Install_Gap,

    Monthly_Cost_Per_Registration,
    Annual_Cost_Per_Registration,
    ROUND(Monthly_Cost_Per_Registration -
        Annual_Cost_Per_Registration, 2)
        AS Cost_Per_Registration_Gap

FROM Annual_Benchmark
ORDER BY Year ASC, Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each month is compared against the annual efficiency
benchmarks for installation conversion and acquisition costs.

Positive install-rate gap = Higher conversion than annual.
Negative install-rate gap = Lower conversion than annual.

Positive acquisition-cost gap = More expensive than annual.
Negative acquisition-cost gap = Less expensive than annual.

IMPORTANT:
Installation conversion gaps are percentage-point differences.
Acquisition-cost gaps are differences in Australian dollars.

Differences use metrics already rounded to two decimals.
*/





-- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.1 — Aggregate Campaign Installs by Platform
-- Business question (full): For each marketing campaign,
-- calculate its total installations separately on Android
-- and iOS, showing one row per campaign-platform combination.
-- Business question (short): How many installs did each
-- campaign generate on each mobile platform?
-- Task: Aggregate campaign installs separately by platform.
-- (Add up each campaign's Android and iOS installs separately.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs
FROM Campaign_Platform_Installs
ORDER BY
    Platform_Name ASC,
    Total_Installs DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row shows the installation volume generated
by one campaign on one mobile platform.

The business can compare how individual campaigns
perform on Android versus iOS.

IMPORTANT:
This query calculates campaign-platform totals only.

The next sublisting will calculate total installs
for each platform using SUM() OVER(PARTITION BY ...).
*/



-- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.2 — Calculate Platform-Wide Installs
-- Business question (full): Calculate each campaign's
-- installs separately on Android and iOS, then calculate
-- the total installs across all campaigns within each
-- platform while preserving individual campaign rows.
-- Business question (short): What are each campaign's
-- installs and its platform's total installs?
-- Task: Calculate platform totals using a window function.
-- (Show each campaign's installs beside its platform total.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Installs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        SUM(Total_Installs)
            OVER(PARTITION BY Platform_Name)
            AS Total_Platform_Installs
    FROM Campaign_Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Total_Platform_Installs
FROM Platform_Installs
ORDER BY
    Platform_Name ASC,
    Total_Installs DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Each row shows a campaign's installations alongside
the combined installation total of its platform.

Android and iOS totals are calculated independently,
without removing the individual campaign rows.

IMPORTANT:
Platform totals repeat across campaigns belonging
to the same platform.

The next sublisting calculates each campaign's
percentage contribution to its platform.
*/


-- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.3 — Calculate Each Campaign's Share of Platform Total
-- Business question (full): For each campaign on Android or
-- iOS, calculate its installs and combined platform installs.
-- Then calculate each campaign's percentage contribution
-- to its platform's total installations, ordered by platform
-- and highest percentage contribution.
-- Business question (short): What percentage of its
-- platform's total installs did each campaign contribute?
-- Task: Calculate each campaign's platform installation share.
-- (Find how much of the platform total belongs to each campaign.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Installs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        SUM(Total_Installs)
            OVER(PARTITION BY Platform_Name)
            AS Total_Platform_Installs
    FROM Campaign_Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Total_Platform_Installs,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Platform_Installs, 0), 2)
        AS Platform_Contribution_Percent

FROM Platform_Installs
ORDER BY
    Platform_Name ASC,
    Platform_Contribution_Percent DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows what percentage of Android's or iOS's total
installations was contributed by each marketing campaign.

A higher percentage means a campaign contributed
a larger share of its platform's installations.

IMPORTANT:
This measures installation contribution, not cost
efficiency or conversion quality.

Each platform's contribution percentages should
sum to approximately 100%, allowing for rounding.
*/




-- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.4 — Identify Dominant Campaigns Within Each Platform
-- Business question (full): Calculate campaign installs,
-- platform-wide installs and contribution percentages.
-- Return only campaigns contributing at least 10% of
-- their platform's installations, sorted by contribution.
-- Business question (short): Which campaigns contribute
-- at least 10% of Android or iOS installations?
-- Task: Identify dominant campaign-platform combinations.
-- (Keep campaigns responsible for 10% or more of installs.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Installs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        SUM(Total_Installs)
            OVER(PARTITION BY Platform_Name)
            AS Total_Platform_Installs
    FROM Campaign_Platform_Installs
),

Platform_Contribution AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        Total_Platform_Installs,
        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Platform_Installs, 0), 2)
            AS Platform_Contribution_Percent
    FROM Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Total_Platform_Installs,
    Platform_Contribution_Percent
FROM Platform_Contribution
WHERE Platform_Contribution_Percent >= 10
ORDER BY
    Platform_Name ASC,
    Platform_Contribution_Percent DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies campaigns responsible for at least 10%
of the installations generated on their platform.

These campaigns represent substantial contributors
to Android or iOS installation volume.

IMPORTANT:
The 10% threshold is an illustrative business rule,
not an established industry benchmark.

A high contribution percentage does not necessarily
indicate superior conversion or cost efficiency.
*/

 -- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.4 — Identify Dominant Campaigns Within Each Platform
-- Business question (full): For each Midnight Arcade marketing
-- campaign operating on Android or iOS, calculate its total
-- installs and the combined installs generated by all campaigns
-- on that platform. Next, calculate each campaign's percentage
-- contribution to its platform's installations. Identify and
-- display only campaigns contributing at least 10% of their
-- respective platform's total installs, showing the campaign
-- identifier, name, platform, installation total, platform-wide
-- total and contribution percentage. Sort by platform and
-- highest contribution percentage.
-- Business question (short): Which campaigns contribute
-- at least 10% of Android or iOS installations?
-- Task: Identify dominant campaign-platform combinations.
-- (Keep campaigns responsible for 10% or more of installs.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Installs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        SUM(Total_Installs)
            OVER(PARTITION BY Platform_Name)
            AS Total_Platform_Installs
    FROM Campaign_Platform_Installs
),

Platform_Contribution AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        Total_Platform_Installs,
        ROUND(100.0 * Total_Installs /
            NULLIF(Total_Platform_Installs, 0), 2)
            AS Platform_Contribution_Percent
    FROM Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Total_Platform_Installs,
    Platform_Contribution_Percent
FROM Platform_Contribution
WHERE Platform_Contribution_Percent >= 10
ORDER BY
    Platform_Name ASC,
    Platform_Contribution_Percent DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies campaigns responsible for at least 10%
of the installations generated on their platform.

These campaigns represent substantial contributors
to Android or iOS installation volume.

IMPORTANT:
The 10% threshold is an illustrative business rule,
not an established industry benchmark.

A high contribution percentage does not necessarily
indicate superior conversion or cost efficiency.
*/


-- 6.5 — Window Aggregation / Platform Contribution
-- 6.5.4 — Identify Dominant Campaigns Within Each Platform

/*
Business question (full): For each Midnight Arcade marketing
campaign operating on Android or iOS, calculate its total
installs and the combined installs generated by all campaigns
on that platform. Next, calculate each campaign's percentage
contribution to its platform's installations. Identify and
display only campaigns contributing at least 10% of their
respective platform's total installs, showing the campaign
identifier, name, platform, installation total, platform-wide
total and contribution percentage. Sort by platform and
highest contribution percentage.
*/

;WITH Campaign_Platform_Installs AS (         -- FIRST: Calculate campaign-platform installs
    SELECT                                   -- "For each marketing campaign"
        C.Campaign_ID,                       -- "Campaign identifier"
        C.Campaign_Name,                     -- "Campaign name"
        P.Platform_Name,                     -- "Operating on Android or iOS"
        SUM(F.Installs) AS Total_Installs     -- "Calculate its total installs"
    FROM Fact_Marketing_Staging AS F         -- Marketing performance records
    INNER JOIN Dim_Campaign_Staging AS C     -- Retrieve campaign information
        ON F.Campaign_ID = C.Campaign_ID     -- Match records to their campaigns
    INNER JOIN Dim_Platform_Staging AS P     -- Retrieve Android/iOS information
        ON F.Platform_ID = P.Platform_ID     -- Match records to their platforms
    GROUP BY                                 -- "For each campaign on each platform"
        C.Campaign_ID,                       -- Separate campaign identifiers
        C.Campaign_Name,                     -- Separate campaign names
        P.Platform_Name                      -- Separate Android and iOS
),

Platform_Installs AS (                       -- THEN: Calculate platform-wide installs
    SELECT                                   -- Preserve individual campaign rows
        Campaign_ID,                         -- Keep campaign identifier
        Campaign_Name,                       -- Keep campaign name
        Platform_Name,                       -- Keep platform information
        Total_Installs,                      -- "Each campaign's total installs"
        SUM(Total_Installs)                  -- "Combined installs generated by all campaigns"
            OVER(PARTITION BY Platform_Name) -- "On that platform"
            AS Total_Platform_Installs       -- Name the platform-wide total
    FROM Campaign_Platform_Installs          -- Use FIRST CTE's campaign-platform totals
),

Platform_Contribution AS (                   -- NEXT: Calculate percentage contributions
    SELECT                                   -- Retain campaign and platform information
        Campaign_ID,                         -- "Campaign identifier"
        Campaign_Name,                       -- "Campaign name"
        Platform_Name,                       -- "Platform"
        Total_Installs,                      -- "Installation total"
        Total_Platform_Installs,             -- "Platform-wide total"
        ROUND(100.0 * Total_Installs /        -- "Calculate each campaign's percentage"
            NULLIF(Total_Platform_Installs, 0), 2) -- Divide by platform total safely
            AS Platform_Contribution_Percent -- "Percentage contribution"
    FROM Platform_Installs                   -- Use SECOND CTE's totals
)

SELECT                                       -- FINALLY: Display qualifying campaigns
    Campaign_ID,                             -- "Campaign identifier"
    Campaign_Name,                           -- "Campaign name"
    Platform_Name,                           -- "Platform"
    Total_Installs,                          -- "Installation total"
    Total_Platform_Installs,                 -- "Platform-wide total"
    Platform_Contribution_Percent            -- "Percentage contribution"
FROM Platform_Contribution                   -- Use calculated percentage results
WHERE Platform_Contribution_Percent >= 10    -- "Only campaigns contributing at least 10%"
ORDER BY                                     -- "Sort by platform and highest contribution"
    Platform_Name ASC,                       -- "By platform"
    Platform_Contribution_Percent DESC,      -- "Highest contribution percentage first"
    Campaign_ID ASC;                         -- Consistent ordering when values tie



    /*

    where in the full question is this stated?

Odysseus, the clue is in the very first sentence of the full business question:

    "For each Midnight Arcade marketing campaign operating on Android or iOS, calculate its total installs..."

Break it down:

    "For each marketing campaign" → GROUP BY C.Campaign_ID, C.Campaign_Name

    "Operating on Android or iOS" → GROUP BY P.Platform_Name

    "Calculate its total installs" → SUM(F.Installs)

Together, these instructions mean calculate a separate installation total for each campaign on each platform.

GROUP BY
    C.Campaign_ID,
    C.Campaign_Name,
    P.Platform_Name

The phrase "for each campaign on each platform" is my interpretation of the original wording, not an exact quotation.

Your observation is valid: I should make the business question more explicit by saying "Calculate total installs separately for each campaign-platform combination (one total per campaign on Android and another on iOS)."

That wording makes the GROUP BY requirement immediately recognisable. ⚔️ */



-- 6.6 — Ranking Functions / Group-Level Performance
-- 6.6.2 — Apply ROW_NUMBER()
-- Business question (full): For each of Midnight Arcade's 15
-- marketing campaigns, combine all marketing performance records
-- belonging to that campaign and calculate its total installations.
-- Identify each campaign by its unique identifier, name and
-- marketing channel. Using these campaign-level installation
-- totals, assign a unique sequential ranking number across all
-- 15 campaigns, starting with 1 for the campaign generating the
-- highest total installs and ending with 15 for the campaign
-- generating the lowest total installs. If two campaigns have
-- identical installation totals, assign the lower ranking number
-- to the campaign with the smaller Campaign_ID. Display one row
-- per campaign, showing its identifier, name, marketing channel,
-- total installs and ranking number, ordered from rank 1 to rank 15.
-- Business question (short): How can we assign a unique
-- installation ranking to all 15 Midnight Arcade campaigns,
-- from highest to lowest installs?
-- Task: Assign unique installation rankings across campaigns.
-- (Give each campaign a number based on its total installs.)

;WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        ROW_NUMBER() OVER(
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Campaign_Row_Number
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Campaign_Row_Number
FROM Campaign_Ranking
ORDER BY Campaign_Row_Number ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Ranks every marketing campaign by installation volume.

A unique ranking number is assigned to each campaign,
from the highest installs to the lowest.

IMPORTANT:
ROW_NUMBER() always produces unique ranking numbers.
Campaign_ID resolves ties deterministically.

This is an overall campaign ranking, not a separate
ranking within each marketing channel.
*/




-- 6.6 — Ranking Functions / Group-Level Performance
-- 6.6.3 — Apply RANK()
-- Business question (full): For each of Midnight Arcade's 15
-- marketing campaigns, combine all marketing performance
-- records belonging to the same campaign and calculate
-- its total installations. Identify each campaign by its
-- unique identifier, name and marketing channel. Using
-- these campaign-level installation totals, assign a
-- ranking across all campaigns from highest to lowest
-- installs, starting at rank 1. If two or more campaigns
-- generate identical installation totals, assign them
-- the same rank and leave the appropriate gap in
-- subsequent ranking numbers. Display one row per
-- campaign showing its identifier, name, marketing
-- channel, total installations and assigned rank,
-- ordered by rank and then campaign identifier.
-- Business question (short): How can we rank all Midnight
-- Arcade campaigns by total installations while assigning
-- equal ranks to campaigns with identical installation totals?
-- Task: Rank campaigns using RANK().
-- (Campaigns with equal installs share the same rank.)

;WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        RANK() OVER(
            ORDER BY Total_Installs DESC
        ) AS Campaign_Rank
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Campaign_Rank
FROM Campaign_Ranking
ORDER BY
    Campaign_Rank ASC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Ranks all marketing campaigns by installation volume.

Campaigns with identical installation totals receive
the same rank.

Subsequent ranking numbers may contain gaps.

IMPORTANT:
Unlike ROW_NUMBER(), RANK() does not assign a
unique rank to campaigns with identical totals.

Campaign_ID is used only to sort the final results,
not to determine the ranking itself.
*/



-- 6.6 — Ranking Functions / Group-Level Performance
-- 6.6.4 — Apply DENSE_RANK()
-- Business question (full): For each of Midnight Arcade's 15
-- marketing campaigns, combine all marketing performance
-- records belonging to the same campaign and calculate
-- its total installations. Identify each campaign by its
-- unique identifier, name and marketing channel. Using
-- these campaign-level installation totals, assign a
-- ranking across all 15 campaigns from highest to lowest
-- installs, starting at rank 1. If two or more campaigns
-- generate identical installation totals, assign them the
-- same ranking number, but unlike RANK(), do not leave
-- gaps in subsequent ranking numbers. Display one row per
-- campaign showing its identifier, name, marketing channel,
-- total installations and dense ranking number, ordered
-- by ranking number and then campaign identifier.
-- Business question (short): How can we rank all Midnight
-- Arcade campaigns by installations, giving tied campaigns
-- the same rank without skipping subsequent ranking numbers?
-- Task: Rank campaigns using DENSE_RANK().
-- (Equal installs share a rank, and no ranking numbers are skipped.)

;WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        DENSE_RANK() OVER(
            ORDER BY Total_Installs DESC
        ) AS Campaign_Dense_Rank
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Campaign_Dense_Rank
FROM Campaign_Ranking
ORDER BY
    Campaign_Dense_Rank ASC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Ranks all marketing campaigns by installation volume.

Campaigns with identical installation totals receive
the same ranking number.

Unlike RANK(), subsequent ranking numbers contain
no gaps after ties.

IMPORTANT:
DENSE_RANK() is calculated using Total_Installs only.

Campaign_ID determines the display order of tied
campaigns, not their ranking numbers.

The ranking is across all campaigns, not separately
within marketing channels.
*/



-- 6.6 — Ranking Functions / Group-Level Performance
-- 6.6.5 — Compare Handling of Tied Results
-- Business question (full): Midnight Arcade wants to understand
-- how three SQL ranking functions behave when marketing campaigns
-- generate identical installation totals. Using a small illustrative
-- dataset containing five campaigns, including two campaigns with
-- 500 installations and two campaigns with 300 installations,
-- assign three separate ranking columns across all five campaigns
-- based on total installations from highest to lowest. Use
-- ROW_NUMBER() to assign a unique sequential number to each
-- campaign, with Campaign_ID resolving ties; use RANK() to assign
-- equal ranking numbers to campaigns with identical installations
-- while leaving gaps afterward; and use DENSE_RANK() to assign
-- equal ranking numbers without leaving gaps. Display one row
-- per campaign showing its identifier, name, installation total
-- and all three ranking numbers side by side, ordered by highest
-- installations and then campaign identifier.
-- Business question (short): How do ROW_NUMBER(), RANK() and
-- DENSE_RANK() produce different results when campaigns
-- have identical installation totals?
-- Task: Compare how ranking functions handle identical totals.
-- (See which rankings share numbers and which skip numbers.)

;WITH Sample_Campaign_Installs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs
    FROM (VALUES
        (101, 'Campaign_A', 800),
        (102, 'Campaign_B', 500),
        (103, 'Campaign_C', 500),
        (104, 'Campaign_D', 300),
        (105, 'Campaign_E', 300)
    ) AS S(Campaign_ID, Campaign_Name, Total_Installs)
),

Ranking_Comparison AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        ROW_NUMBER() OVER(
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Row_Number_Rank,
        RANK() OVER(
            ORDER BY Total_Installs DESC
        ) AS Standard_Rank,
        DENSE_RANK() OVER(
            ORDER BY Total_Installs DESC
        ) AS Dense_Rank
    FROM Sample_Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    Row_Number_Rank,
    Standard_Rank,
    Dense_Rank
FROM Ranking_Comparison
ORDER BY
    Total_Installs DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Demonstrates how three ranking functions behave
when multiple campaigns have identical installs.

ROW_NUMBER(): Every campaign receives a unique number.
RANK():       Tied campaigns share ranks; gaps follow.
DENSE_RANK(): Tied campaigns share ranks; no gaps follow.

IMPORTANT:
These five campaigns and installation totals are
illustrative, not actual Midnight Arcade performance.

No database tables are created or modified.
*/





-- 6.6 — Ranking Functions / Group-Level Performance
-- 6.6.6 — Rank Campaigns Independently Within Each Channel
-- Business question (full): For each Midnight Arcade marketing
-- campaign, combine all marketing performance records belonging
-- to that campaign and calculate its total installations.
-- Identify each campaign by its unique identifier, name and
-- marketing channel, and produce one summary row per campaign.
-- Next, separate these campaign-level results into their
-- respective marketing channels, such as Paid Search, Paid
-- Social, Paid Video and Creator Partnerships. Within each
-- marketing channel independently, assign a unique sequential
-- ranking number to its campaigns, starting with rank 1 for
-- the campaign generating the most installations in that
-- channel and continuing to the lowest-performing campaign
-- in that same channel. If two campaigns within a channel
-- have identical installation totals, assign the lower
-- ranking number to the campaign with the smaller Campaign_ID.
-- Restart the ranking at 1 whenever the marketing channel
-- changes. Display each campaign's identifier, name,
-- marketing channel, total installations and channel-specific
-- ranking number, ordered by marketing channel and then
-- ranking number.
-- Business question (short): Which campaigns rank highest
-- within each marketing channel when installation rankings
-- restart at 1 for every channel?
-- Task: Rank campaigns separately within marketing channels.
-- (Give campaigns a ranking inside their own channel.)

;WITH Campaign_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
),

Channel_Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        ROW_NUMBER() OVER(
            PARTITION BY Marketing_Channel
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Channel_Campaign_Rank
    FROM Campaign_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Channel_Campaign_Rank
FROM Channel_Campaign_Ranking
ORDER BY
    Marketing_Channel ASC,
    Channel_Campaign_Rank ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Ranks campaigns based on their installation volume,
but compares each campaign only against others
belonging to the same marketing channel.

Every marketing channel starts its own rankings at 1.

IMPORTANT:
PARTITION BY Marketing_Channel restarts the rankings
for each channel without combining or removing rows.

ROW_NUMBER() assigns unique positions. Campaign_ID
breaks ties in installation totals.

This is a within-channel ranking, not an overall
ranking across all Midnight Arcade campaigns.
*/







-- 6.7 — Running Totals / Advertising Spend
-- 6.7.1 — Calculate Advertising Spend by Month
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, combine all marketing records
-- belonging to the same calendar month and calculate the
-- total advertising expenditure incurred during that month
-- across all marketing campaigns, platforms, cities and
-- customer segments. Use the marketing record's Date_ID
-- to identify its corresponding calendar year and month
-- from the date dimension. Produce one summary row for
-- each of the 12 months of 2026, showing the calendar year,
-- month number and total advertising spend for that month.
-- Display the results in chronological order from January
-- through December so the business can see how much it
-- spent on advertising during each individual month.
-- Business question (short): How much did Midnight Arcade
-- spend on advertising in each month of 2026?
-- Task: Calculate total advertising spend by calendar month.
-- (Add together every advertising cost in the same month.)

SELECT
    D.Year,
    D.Month,
    ROUND(SUM(F.Ad_Spend), 2) AS Monthly_Ad_Spend
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Date_Staging AS D
    ON F.Date_ID = D.Date_ID
WHERE D.Year = 2026
GROUP BY
    D.Year,
    D.Month
ORDER BY
    D.Year ASC,
    D.Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the total advertising expenditure incurred
during each calendar month of 2026.

Every campaign, platform, city and customer segment
contributes to its corresponding monthly total.

IMPORTANT:
Each monthly figure represents expenditure during
that month only, not cumulative expenditure.

The cumulative running total will be calculated
in sublisting 6.7.2 using a window function.
*/




-- 6.7 — Running Totals / Advertising Spend
-- 6.7.2 — Calculate Cumulative Advertising Spend
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all marketing records belonging to the
-- same calendar month and calculate the total advertising
-- expenditure for each of the 12 months, across all campaigns,
-- platforms, cities and customer segments. Use each marketing
-- record's Date_ID to retrieve its calendar year and month
-- from the date dimension, and produce one summary row per
-- calendar month. Next, arrange these monthly totals
-- chronologically from January through December and calculate
-- a cumulative advertising expenditure for each month by
-- adding that month's advertising spend to the combined
-- advertising spend of every preceding month in 2026,
-- including the current month. Display the calendar year,
-- month number, individual monthly advertising expenditure
-- and cumulative advertising expenditure, ensuring January's
-- cumulative spend equals January's monthly spend and
-- December's cumulative spend equals the total annual
-- advertising expenditure.
-- Business question (short): How much has Midnight Arcade
-- spent on advertising cumulatively by the end of each
-- month in 2026?
-- Task: Calculate monthly and cumulative advertising spend.
-- (Keep adding each month's spend to the previous total.)

;WITH Monthly_Ad_Spend AS (
    SELECT
        D.Year,
        D.Month,
        ROUND(SUM(F.Ad_Spend), 2) AS Monthly_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Cumulative_Ad_Spend AS (
    SELECT
        Year,
        Month,
        Monthly_Ad_Spend,
        SUM(Monthly_Ad_Spend) OVER(
            ORDER BY Year ASC, Month ASC
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS Cumulative_Ad_Spend
    FROM Monthly_Ad_Spend
)

SELECT
    Year,
    Month,
    Monthly_Ad_Spend,
    Cumulative_Ad_Spend
FROM Cumulative_Ad_Spend
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the advertising expenditure for each month and
the total amount spent from January through that month.

Monthly_Ad_Spend measures expenditure in one month.

Cumulative_Ad_Spend measures all expenditure incurred
from the beginning of the year through that month.

IMPORTANT:
UNBOUNDED PRECEDING starts the calculation at January.
CURRENT ROW includes the month currently being calculated.

The December cumulative total should equal A$33,450.00.
*/




-- 6.7 — Running Totals / Advertising Spend
-- 6.7.3 — Compare Monthly and Cumulative Expenditure
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, combine all marketing records
-- belonging to the same calendar month and calculate total
-- advertising expenditure separately for each of the 12
-- months, across all campaigns, platforms, cities and
-- customer segments. Use each marketing record's Date_ID
-- to retrieve the corresponding year and month from the date
-- dimension, and produce one summary row per calendar month.
-- Next, calculate the cumulative advertising expenditure for
-- each month by adding its monthly spend to the expenditure
-- of all preceding months in 2026, including the current month.
-- Using these monthly and cumulative totals, calculate what
-- percentage of the cumulative expenditure was incurred during
-- that individual month, dividing monthly spend by cumulative
-- spend and multiplying by 100, rounded to two decimal places.
-- Display the calendar year, month number, monthly advertising
-- spend, cumulative advertising spend and monthly percentage
-- of cumulative spend, ordered chronologically from January
-- through December.
-- Business question (short): How much did Midnight Arcade
-- spend each month, how much had it spent cumulatively, and
-- what percentage of that cumulative total came from the
-- current month?
-- Task: Compare each month's spend against its running total.
-- (Find what portion of the money spent so far came from this month.)

;WITH Monthly_Ad_Spend AS (
    SELECT
        D.Year,
        D.Month,
        ROUND(SUM(F.Ad_Spend), 2) AS Monthly_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Cumulative_Ad_Spend AS (
    SELECT
        Year,
        Month,
        Monthly_Ad_Spend,
        SUM(Monthly_Ad_Spend) OVER(
            ORDER BY Year ASC, Month ASC
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS Cumulative_Ad_Spend
    FROM Monthly_Ad_Spend
)

SELECT
    Year,
    Month,
    Monthly_Ad_Spend,
    Cumulative_Ad_Spend,
    ROUND(100.0 * Monthly_Ad_Spend /
        NULLIF(Cumulative_Ad_Spend, 0), 2)
        AS Monthly_Share_Of_Cumulative_Percent
FROM Cumulative_Ad_Spend
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Compares the advertising expenditure incurred in each
month against the total expenditure accumulated so far.

Monthly_Ad_Spend:
The money spent during the individual month.

Cumulative_Ad_Spend:
All money spent from January through that month.

Monthly_Share_Of_Cumulative_Percent:
How much of the cumulative spending occurred
during the current month.

IMPORTANT:
This percentage is NOT the month's share of the
entire annual budget. Its denominator changes
every month as cumulative expenditure increases.

January should equal 100% because no earlier
2026 expenditure has accumulated.

December's cumulative spend should equal A$33,450.00.
*/



-- 6.7 — Running Totals / Advertising Spend
-- 6.7.4 — Identify Periods With Substantial Increases in Spend
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all advertising expenditure records
-- belonging to the same calendar month and calculate total
-- advertising spend separately for each of the 12 months,
-- across all marketing campaigns, platforms, cities and
-- customer segments. Use each record's Date_ID to retrieve
-- its calendar year and month from the date dimension,
-- producing one summary row per calendar month. Next,
-- arrange the monthly totals chronologically from January
-- through December and retrieve the immediately preceding
-- month's advertising spend for each month. Compare each
-- month's expenditure against the previous month's expenditure
-- to calculate the monetary difference and percentage change,
-- dividing the difference by the previous month's spend and
-- multiplying by 100, rounded to two decimal places.
-- Classify months with an expenditure increase of at least 10%
-- compared with the previous month as SUBSTANTIAL INCREASE,
-- months with smaller positive increases as SMALL INCREASE,
-- months with decreased expenditure as DECREASE, and months
-- with unchanged expenditure as NO CHANGE. Label January as
-- BASELINE, since no preceding month exists within the
-- reporting year, and label any month whose preceding
-- month's spend is zero as NO COMPARABLE BASELINE. Display
-- the year, month, current monthly advertising spend,
-- previous monthly advertising spend, monetary difference,
-- percentage change and expenditure classification, ordered
-- chronologically from January through December.
-- Business question (short): Which months experienced
-- advertising spending increases of at least 10%
-- compared with the previous month?
-- Task: Identify substantial month-over-month spending increases.
-- (Compare each month with the one before it.)

;WITH Monthly_Ad_Spend AS (
    SELECT
        D.Year,
        D.Month,
        ROUND(SUM(F.Ad_Spend), 2) AS Monthly_Ad_Spend
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Previous_Month_Spend AS (
    SELECT
        Year,
        Month,
        Monthly_Ad_Spend,
        LAG(Monthly_Ad_Spend) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Previous_Month_Ad_Spend
    FROM Monthly_Ad_Spend
),

Monthly_Spend_Change AS (
    SELECT
        Year,
        Month,
        Monthly_Ad_Spend,
        Previous_Month_Ad_Spend,
        Monthly_Ad_Spend - Previous_Month_Ad_Spend
            AS Spend_Difference,
        ROUND(100.0 * (
            Monthly_Ad_Spend - Previous_Month_Ad_Spend
        ) / NULLIF(Previous_Month_Ad_Spend, 0), 2)
            AS Spend_Change_Percent
    FROM Previous_Month_Spend
)

SELECT
    Year,
    Month,
    Monthly_Ad_Spend,
    Previous_Month_Ad_Spend,
    Spend_Difference,
    Spend_Change_Percent,
    CASE
        WHEN Previous_Month_Ad_Spend IS NULL
            THEN 'BASELINE'
        WHEN Previous_Month_Ad_Spend = 0
            THEN 'NO COMPARABLE BASELINE'
        WHEN Spend_Change_Percent >= 10
            THEN 'SUBSTANTIAL INCREASE'
        WHEN Spend_Change_Percent > 0
            THEN 'SMALL INCREASE'
        WHEN Spend_Change_Percent < 0
            THEN 'DECREASE'
        ELSE 'NO CHANGE'
    END AS Spend_Change_Category
FROM Monthly_Spend_Change
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies when monthly advertising spending increased
or decreased relative to the preceding month.

Months with spending increases of at least 10% are
classified as substantial increases.

IMPORTANT:
January has no preceding month within the reporting year,
so its comparison values are NULL.

A previous-month spend of zero prevents a meaningful
percentage-change calculation.

This query measures changes in expenditure, not whether
the additional advertising spend generated better results.
*/




-- 6.8 — Rolling Averages / Registration Trends
-- 6.8.1 — Aggregate Registrations by Month
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, examine all marketing observation
-- records and calculate the total number of attributed
-- registrations generated during each calendar month. Use
-- each marketing record's Date_ID to retrieve its corresponding
-- calendar year and month from the date dimension. Combine
-- registration counts from every marketing campaign, platform,
-- city and customer segment belonging to the same month,
-- without separating the results by those individual dimensions.
-- Produce exactly one summary row per calendar month of 2026,
-- showing the calendar year, month number and total attributed
-- registrations generated during that month. Display the 12
-- monthly results in chronological order from January through
-- December, so the business can examine registration volume
-- over time and subsequently calculate a three-month moving
-- average.
-- Business question (short): How many attributed registrations
-- did Midnight Arcade generate during each month of 2026?
-- Task: Calculate monthly attributed registrations.
-- (Add together all registrations belonging to the same month.)

SELECT
    D.Year,
    D.Month,
    SUM(F.Attributed_Registrations) AS Monthly_Registrations
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Date_Staging AS D
    ON F.Date_ID = D.Date_ID
WHERE D.Year = 2026
GROUP BY
    D.Year,
    D.Month
ORDER BY
    D.Year ASC,
    D.Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the total attributed registrations generated
during each month of 2026.

All campaigns, platforms, cities and customer segments
contribute to their corresponding monthly total.

IMPORTANT:
This query calculates monthly registrations only.

It does not yet calculate a rolling average.
That analysis begins in sublisting 6.8.2.
*/



-- 6.8 — Rolling Averages / Registration Trends
-- 6.8.2 — Apply a Three-Row Rolling Window
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all marketing observation records belonging
-- to the same calendar month and calculate the total attributed
-- registrations generated during each of the 12 months. Use each
-- marketing record's Date_ID to retrieve its calendar year and
-- month from the date dimension, and produce one summary row per
-- month. Next, arrange these monthly registration totals
-- chronologically from January through December and establish
-- a rolling window consisting of the current month and up to
-- two immediately preceding months. For each month, count how
-- many monthly rows are included in that rolling window and
-- calculate the combined registrations generated within those
-- included months. Display the calendar year, month number,
-- individual monthly registrations, number of months included
-- in the window and total registrations across the rolling
-- window, ordered from January through December. Allow January
-- and February to use partial windows because fewer than three
-- months of 2026 data are available at the beginning of the year.
-- Business question (short): How can Midnight Arcade examine
-- registrations within a moving three-month window, including
-- partial windows at the beginning of the year?
-- Task: Establish a three-row rolling registration window.
-- (Look at this month and the two months before it.)

;WITH Monthly_Registrations AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Attributed_Registrations)
            AS Monthly_Registrations
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Rolling_Registration_Window AS (
    SELECT
        Year,
        Month,
        Monthly_Registrations,
        COUNT(*) OVER(
            ORDER BY Year ASC, Month ASC
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS Months_In_Window,
        SUM(Monthly_Registrations) OVER(
            ORDER BY Year ASC, Month ASC
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS Rolling_Three_Month_Registrations
    FROM Monthly_Registrations
)

SELECT
    Year,
    Month,
    Monthly_Registrations,
    Months_In_Window,
    Rolling_Three_Month_Registrations
FROM Rolling_Registration_Window
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the number of registrations generated during
the current month and up to two preceding months.

The window moves forward one month at a time.

January includes 1 month.
February includes 2 months.
March onward includes 3 months.

IMPORTANT:
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
defines the moving window.

COUNT(*) shows how many monthly rows are included.
SUM() adds registrations across those rows.

This assumes one row exists for every calendar month.

The moving AVERAGE will be introduced in 6.8.3.
*/




-- 6.8 — Rolling Averages / Registration Trends
-- 6.8.3 — Calculate the Three-Month Moving Average
-- Business question (full): For Midnight Arcade's 2026 marketing performance, combine all marketing observation records belonging to the same calendar month and calculate the total attributed registrations separately for each of the 12 months. Use each marketing record's Date_ID to retrieve its corresponding calendar year and month from the date dimension, producing exactly one summary row per calendar month across all marketing campaigns, platforms, cities and customer segments. Next, arrange the monthly registration totals in chronological order from January through December and establish a moving window containing the current month and up to two immediately preceding months. For each month, calculate the average monthly registrations across the months included in that window using AVG(), rounded to two decimal places. Allow January's average to use only January, February's average to use January and February, and March onward to use three consecutive months. Display the calendar year, month number, monthly registrations and three-month moving average, ordered chronologically from January through December, so Midnight Arcade can observe the underlying registration trend rather than relying exclusively on individual monthly fluctuations.
-- Business question (short): What is Midnight Arcade's
-- three-month moving average of attributed registrations
-- for each month of 2026?
-- Task: Calculate the three-month moving average.
-- (Average this month's registrations and up to two earlier months.)

;WITH Monthly_Registrations AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Attributed_Registrations)
            AS Monthly_Registrations
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Registration_Moving_Average AS (
    SELECT
        Year,
        Month,
        Monthly_Registrations,
        ROUND(
            AVG(CAST(Monthly_Registrations AS DECIMAL(18,2)))
            OVER(
                ORDER BY Year ASC, Month ASC
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ), 2
        ) AS Three_Month_Moving_Average
    FROM Monthly_Registrations
)

SELECT
    Year,
    Month,
    Monthly_Registrations,
    Three_Month_Moving_Average
FROM Registration_Moving_Average
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows monthly attributed registrations alongside
their three-month moving average.

The moving average smooths short-term fluctuations
and helps reveal the underlying registration trend.

IMPORTANT:
January uses one month and February uses two months,
because the reporting year begins in January.

CAST(... AS DECIMAL(18,2)) prevents integer-only
averaging and preserves fractional results.

March onward uses the current month plus the two
preceding months, assuming every month is present.
*/



-- 6.8 — Rolling Averages / Registration Trends
-- 6.8.4 — Compare Actual Registrations Against the Moving Average
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all marketing observation records
-- belonging to the same calendar month and calculate the
-- total attributed registrations separately for each of the
-- 12 months. Use each marketing record's Date_ID to retrieve
-- its corresponding calendar year and month from the date
-- dimension, producing exactly one summary row per month
-- across all marketing campaigns, platforms, cities and
-- customer segments. Next, arrange these monthly registration
-- totals chronologically from January through December and
-- calculate a three-month moving average using the current
-- month and up to two immediately preceding months, rounded
-- to two decimal places. For each month, compare its actual
-- registrations against its three-month moving average by
-- subtracting the moving average from the actual registrations,
-- then calculate the percentage deviation relative to the
-- moving average, rounded to two decimal places. Classify
-- months with actual registrations greater than the moving
-- average as ABOVE AVERAGE, months with fewer registrations
-- as BELOW AVERAGE, and months with equal registrations as
-- ON AVERAGE. Display the calendar year, month number,
-- actual monthly registrations, three-month moving average,
-- numerical deviation, percentage deviation and performance
-- classification, ordered chronologically from January
-- through December.
-- Business question (short): Which months generated
-- registrations above or below their three-month moving
-- average, and by how much?
-- Task: Compare actual registrations with the moving average.
-- (Find how far each month is above or below its recent average.)

;WITH Monthly_Registrations AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Attributed_Registrations)
            AS Monthly_Registrations
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Registration_Moving_Average AS (
    SELECT
        Year,
        Month,
        Monthly_Registrations,
        ROUND(
            AVG(CAST(Monthly_Registrations AS DECIMAL(18,2)))
            OVER(
                ORDER BY Year ASC, Month ASC
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ), 2
        ) AS Three_Month_Moving_Average
    FROM Monthly_Registrations
),

Registration_Deviation AS (
    SELECT
        Year,
        Month,
        Monthly_Registrations,
        Three_Month_Moving_Average,
        Monthly_Registrations - Three_Month_Moving_Average
            AS Registration_Deviation,
        ROUND(100.0 * (
            Monthly_Registrations - Three_Month_Moving_Average
        ) / NULLIF(Three_Month_Moving_Average, 0), 2)
            AS Registration_Deviation_Percent
    FROM Registration_Moving_Average
)

SELECT
    Year,
    Month,
    Monthly_Registrations,
    Three_Month_Moving_Average,
    Registration_Deviation,
    Registration_Deviation_Percent,
    CASE
        WHEN Registration_Deviation > 0 THEN 'ABOVE AVERAGE'
        WHEN Registration_Deviation < 0 THEN 'BELOW AVERAGE'
        ELSE 'ON AVERAGE'
    END AS Registration_Performance
FROM Registration_Deviation
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies months with more or fewer registrations
than their recent three-month moving average.

Positive deviation = above the moving average.
Negative deviation = below the moving average.
Zero deviation = equal to the moving average.

IMPORTANT:
January uses a one-month window, so its deviation
should be zero.

February uses a two-month window.
March onward uses three months.

The moving average includes the current month.

Above or below average does not automatically mean
the campaign strategy succeeded or failed.
*/




-- 6.8 — Rolling Averages / Registration Trends
-- 6.8.5 — Interpret Underlying Trends and Fluctuations
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, combine all marketing observation
-- records belonging to the same calendar month and calculate
-- total attributed registrations separately for each of the
-- 12 months. Use each marketing record's Date_ID to retrieve
-- its calendar year and month from the date dimension,
-- producing one summary row per month across all campaigns,
-- platforms, cities and customer segments. Next, calculate
-- the three-month moving average of registrations for each
-- month, using the current month and up to two preceding
-- months, and compare actual monthly registrations against
-- that moving average. Using these monthly results, produce
-- one consolidated summary row for 2026 showing the total
-- annual registrations, the highest monthly registration
-- count, the highest three-month moving average, the number
-- of months above the moving average, the number of months
-- below the moving average, and the number of months exactly
-- on the moving average. Finally, compare January's moving
-- average with December's moving average to calculate the
-- overall numerical and percentage change between the
-- beginning and end of the reporting year, rounded to two
-- decimal places, so the business can interpret the underlying
-- registration trend and fluctuations without examining every
-- monthly record individually.
-- Business question (short): What does Midnight Arcade's
-- 2026 registration performance reveal about its underlying
-- trend and monthly fluctuations?
-- Task: Summarise annual registration trends and deviations.
-- (Turn twelve monthly results into one business summary.)

;WITH Monthly_Registrations AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Attributed_Registrations)
            AS Monthly_Registrations
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Registration_Moving_Average AS (
    SELECT
        Year,
        Month,
        Monthly_Registrations,
        ROUND(
            AVG(CAST(Monthly_Registrations AS DECIMAL(18,2)))
            OVER(
                ORDER BY Year ASC, Month ASC
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ), 2
        ) AS Three_Month_Moving_Average
    FROM Monthly_Registrations
),

Registration_Trend_Summary AS (
    SELECT
        Year,
        SUM(Monthly_Registrations)
            AS Annual_Registrations,
        MAX(Monthly_Registrations)
            AS Highest_Monthly_Registrations,
        MAX(Three_Month_Moving_Average)
            AS Highest_Moving_Average,
        SUM(CASE
            WHEN Monthly_Registrations > Three_Month_Moving_Average
            THEN 1 ELSE 0 END) AS Months_Above_Average,
        SUM(CASE
            WHEN Monthly_Registrations < Three_Month_Moving_Average
            THEN 1 ELSE 0 END) AS Months_Below_Average,
        SUM(CASE
            WHEN Monthly_Registrations = Three_Month_Moving_Average
            THEN 1 ELSE 0 END) AS Months_On_Average,
        MAX(CASE WHEN Month = 1
            THEN Three_Month_Moving_Average END)
            AS January_Moving_Average,
        MAX(CASE WHEN Month = 12
            THEN Three_Month_Moving_Average END)
            AS December_Moving_Average
    FROM Registration_Moving_Average
    GROUP BY Year
)

SELECT
    Year,
    Annual_Registrations,
    Highest_Monthly_Registrations,
    Highest_Moving_Average,
    Months_Above_Average,
    Months_Below_Average,
    Months_On_Average,
    January_Moving_Average,
    December_Moving_Average,
    December_Moving_Average - January_Moving_Average
        AS Moving_Average_Change,
    ROUND(100.0 * (
        December_Moving_Average - January_Moving_Average
    ) / NULLIF(January_Moving_Average, 0), 2)
        AS Moving_Average_Change_Percent
FROM Registration_Trend_Summary
ORDER BY Year ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Summarises the entire year of registration activity
into a single business-level performance report.

Shows annual registrations, peak registration volume,
highest moving average and counts of months performing
above, below or exactly on their moving average.

Compares the beginning and ending moving averages
to describe the broad direction of registration activity.

IMPORTANT:
January's moving average uses only January's data,
while December's uses October through December.

Therefore, the beginning-to-end comparison is
directional and uses unequal window lengths.

A positive change indicates a higher ending moving
average, not necessarily continuous monthly growth.
*/ 


-- 6.9 — LAG / LEAD / Period Comparisons
-- 6.9.1 — Retrieve Previous-Month Installs Using LAG()
-- Business question (full): For Midnight Arcade's 2026 marketing performance, examine all marketing observation records and calculate the total number of installations generated separately during each calendar month. Use each marketing record's Date_ID to retrieve its corresponding calendar year and month from the date dimension, combining installation counts from all marketing campaigns, platforms, cities and customer segments into one summary row per month. Next, arrange these monthly installation totals chronologically from January through December and retrieve the immediately preceding month's total installations for each month using the LAG() window function. Display the calendar year, month number, current month's total installations and previous month's total installations, ordered from January through December. Return NULL for January's previous-month installations because December 2025 is outside the reporting period.
-- Business question (short): How many installs did Midnight
-- Arcade generate each month, and how many were generated
-- in the immediately preceding month?
-- Task: Retrieve previous-month installations using LAG().
-- (Show each month's installs beside the month before it.)

;WITH Monthly_Installs AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Installs) AS Monthly_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Previous_Month_Installs AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        LAG(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Previous_Month_Installs
    FROM Monthly_Installs
)

SELECT
    Year,
    Month,
    Monthly_Installs,
    Previous_Month_Installs
FROM Previous_Month_Installs
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each month's installations alongside the
installations generated in the preceding month.

LAG() retrieves a value from an earlier row without
requiring a self-join.

IMPORTANT:
January returns NULL because there is no earlier
monthly row within the selected 2026 reporting period.

LAG() looks at the preceding row in the specified
order, so this works as a previous-calendar-month
comparison when all 12 months are present.

This query retrieves previous-month values only.
The actual growth calculations come in 6.9.3.
*/



-- 6.9 — LAG / LEAD / Period Comparisons
-- 6.9.2 — Retrieve Next-Month Installs Using LEAD()
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, examine all marketing observation records and
-- calculate the total number of installations generated separately
-- during each calendar month. Use each marketing record's Date_ID
-- to retrieve its corresponding calendar year and month from the
-- date dimension, combining installation counts from all marketing
-- campaigns, platforms, cities and customer segments into one
-- summary row per month. Next, arrange these monthly installation
-- totals chronologically from January through December and retrieve
-- the immediately following month's total installations for each
-- month using the LEAD() window function. Display the calendar year,
-- month number, current month's total installations and next month's
-- total installations, ordered from January through December.
-- Return NULL for December's next-month installations because
-- January 2027 is outside the reporting period.
-- Business question (short): How many installs did Midnight
-- Arcade generate each month, and how many were generated
-- in the immediately following month?
-- Task: Retrieve next-month installations using LEAD().
-- (Show each month's installs beside the month after it.)

;WITH Monthly_Installs AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Installs) AS Monthly_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Next_Month_Installs AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        LEAD(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Next_Month_Installs
    FROM Monthly_Installs
)

SELECT
    Year,
    Month,
    Monthly_Installs,
    Next_Month_Installs
FROM Next_Month_Installs
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each month's installations alongside the
installations generated in the following month.

LEAD() retrieves a value from a later row without
requiring a self-join.

IMPORTANT:
December returns NULL because there is no next
monthly row within the selected 2026 reporting period.

LEAD() looks at the following row in the specified
order, so this works as a next-calendar-month comparison
when all 12 months are present.

This query retrieves next-month values only.
Installation differences are calculated in 6.9.3.
*/



-- 6.9 — LAG / LEAD / Period Comparisons
-- 6.9.3 — Calculate Differences Between Periods
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, combine all marketing observation
-- records belonging to the same calendar month and calculate
-- total installations separately for each of the 12 months,
-- across all marketing campaigns, platforms, cities and
-- customer segments. Use each marketing record's Date_ID to
-- retrieve its calendar year and month from the date
-- dimension, producing exactly one summary row per calendar
-- month. Next, arrange these monthly installation totals
-- chronologically from January through December. For each
-- month, retrieve the immediately preceding month's
-- installations using LAG() and the immediately following
-- month's installations using LEAD(). Calculate the difference
-- between the current month and the previous month by
-- subtracting previous-month installations from current-month
-- installations. Also calculate the difference between the
-- next month and the current month by subtracting current-month
-- installations from next-month installations. Display the
-- calendar year, month number, current-month installs,
-- previous-month installs, next-month installs and both
-- installation differences, ordered chronologically from
-- January through December. Preserve NULL for January's
-- previous-month difference and December's next-month
-- difference because those comparison periods fall outside 2026.
-- Business question (short): How many more or fewer installations
-- did Midnight Arcade generate compared with the preceding month,
-- and how much did installations change in the following month?
-- Task: Calculate installation differences between adjacent months.
-- (Subtract one month's installs from the next month's installs.)

;WITH Monthly_Installs AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Installs) AS Monthly_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Adjacent_Month_Installs AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        LAG(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Previous_Month_Installs,
        LEAD(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Next_Month_Installs
    FROM Monthly_Installs
)

SELECT
    Year,
    Month,
    Monthly_Installs,
    Previous_Month_Installs,
    Next_Month_Installs,
    Monthly_Installs - Previous_Month_Installs
        AS Previous_Month_Difference,
    Next_Month_Installs - Monthly_Installs
        AS Next_Month_Difference
FROM Adjacent_Month_Installs
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows how installation volume changes between
consecutive calendar months.

Previous_Month_Difference:
Current month minus the immediately preceding month.

Next_Month_Difference:
Immediately following month minus the current month.

Positive differences indicate an increase.
Negative differences indicate a decrease.
Zero indicates unchanged installation volume.

IMPORTANT:
January's previous-month comparison is NULL.
December's next-month comparison is NULL.

These represent missing comparison periods,
not zero installation differences.

This query calculates numerical differences only.
Growth and contraction classifications follow in 6.9.4.
*/




-- 6.9 — LAG / LEAD / Period Comparisons
-- 6.9.4 — Identify Growth and Contraction
-- Business question (full): For Midnight Arcade's 2026 marketing performance, combine all marketing observation records belonging to the same calendar month and calculate the total installations generated separately during each of the 12 months, across all marketing campaigns, platforms, cities and customer segments. Use each marketing record's Date_ID to retrieve its corresponding calendar year and month from the date dimension, producing one summary row per calendar month. Next, arrange these monthly installation totals chronologically from January through December and retrieve the immediately preceding month's total installations for each month using LAG(). For each month with an available previous-month value, calculate the numerical difference by subtracting previous-month installations from current-month installations, and calculate the percentage change by dividing this difference by previous-month installations and multiplying by 100, rounded to two decimal places. Classify each month as GROWTH when current-month installations exceed previous-month installations, CONTRACTION when installations decrease, or NO CHANGE when installation totals are identical. Classify January as BASELINE because no previous month exists within 2026, and use NO COMPARABLE BASELINE if the preceding month's installation total is zero. Display the calendar year, month number, current monthly installations, previous-month installations, numerical difference, percentage change and performance classification, ordered chronologically from January through December.
-- Business question (short): Which months experienced installation
-- growth or contraction compared with the previous month,
-- and what was the percentage change?
-- Task: Classify monthly installation growth and contraction.
-- (Compare this month with last month and label the result.)

;WITH Monthly_Installs AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Installs) AS Monthly_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Previous_Month_Installs AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        LAG(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Previous_Month_Installs
    FROM Monthly_Installs
),

Installation_Change AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        Previous_Month_Installs,
        Monthly_Installs - Previous_Month_Installs
            AS Install_Difference,
        ROUND(100.0 * (
            Monthly_Installs - Previous_Month_Installs
        ) / NULLIF(Previous_Month_Installs, 0), 2)
            AS Install_Change_Percent
    FROM Previous_Month_Installs
)

SELECT
    Year,
    Month,
    Monthly_Installs,
    Previous_Month_Installs,
    Install_Difference,
    Install_Change_Percent,
    CASE
        WHEN Previous_Month_Installs IS NULL
            THEN 'BASELINE'
        WHEN Previous_Month_Installs = 0
            THEN 'NO COMPARABLE BASELINE'
        WHEN Install_Difference > 0
            THEN 'GROWTH'
        WHEN Install_Difference < 0
            THEN 'CONTRACTION'
        ELSE 'NO CHANGE'
    END AS Install_Change_Category
FROM Installation_Change
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies months when installation volume increased,
decreased or remained unchanged versus the previous month.

GROWTH:       Current installs exceed previous installs.
CONTRACTION:  Current installs are lower.
NO CHANGE:    Installation totals are equal.

IMPORTANT:
January is BASELINE because the previous month
falls outside the selected reporting period.

A zero previous-month total is classified separately
because percentage growth cannot be calculated
using a zero denominator.

Installation growth does not necessarily imply
higher advertising efficiency or profitability.
*/




-- 6.9 — LAG / LEAD / Period Comparisons
-- 6.9.5 — Handle First-Month and Last-Month NULL Values Appropriately
-- Business question (full): For Midnight Arcade's 2026 marketing performance, combine all marketing observation records belonging to the same calendar month and calculate total installations separately for each of the 12 months, across all marketing campaigns, platforms, cities and customer segments. Use each marketing record's Date_ID to retrieve its corresponding calendar year and month from the date dimension, producing one summary row per calendar month. Next, arrange these monthly installation totals chronologically from January through December and retrieve both the immediately preceding month's installations using LAG() and the immediately following month's installations using LEAD(). Preserve the original NULL values when a preceding or following month does not exist within the 2026 reporting period, rather than incorrectly replacing missing comparisons with zero installations. For each month, create a previous-month comparison status showing NO PREVIOUS MONTH when the preceding value is NULL and AVAILABLE otherwise, and a next-month comparison status showing NO NEXT MONTH when the following value is NULL and AVAILABLE otherwise. Display the calendar year, month number, monthly installations, previous-month installations, previous-month status, next-month installations and next-month status, ordered chronologically from January through December.
-- Business question (short): How can Midnight Arcade identify
-- and clearly label missing previous-month and next-month
-- comparisons without changing the underlying installation values?
-- Task: Preserve missing comparisons and label their availability.
-- (Show when there is no earlier or later month to compare.)

;WITH Monthly_Installs AS (
    SELECT
        D.Year,
        D.Month,
        SUM(F.Installs) AS Monthly_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Year = 2026
    GROUP BY
        D.Year,
        D.Month
),

Adjacent_Month_Installs AS (
    SELECT
        Year,
        Month,
        Monthly_Installs,
        LAG(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Previous_Month_Installs,
        LEAD(Monthly_Installs) OVER(
            ORDER BY Year ASC, Month ASC
        ) AS Next_Month_Installs
    FROM Monthly_Installs
)

SELECT
    Year,
    Month,
    Monthly_Installs,
    Previous_Month_Installs,
    CASE
        WHEN Previous_Month_Installs IS NULL
            THEN 'NO PREVIOUS MONTH'
        ELSE 'AVAILABLE'
    END AS Previous_Month_Status,
    Next_Month_Installs,
    CASE
        WHEN Next_Month_Installs IS NULL
            THEN 'NO NEXT MONTH'
        ELSE 'AVAILABLE'
    END AS Next_Month_Status
FROM Adjacent_Month_Installs
ORDER BY
    Year ASC,
    Month ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the availability of previous-month and
next-month installation comparisons.

January has no previous month within the report.
December has no next month within the report.

All other months have both comparisons available.

IMPORTANT:
NULL means the comparison period is unavailable.
It does not mean zero installations occurred.

The original numeric NULL values are preserved,
while separate CASE expressions add readable labels.

This assumes all 12 months exist in the monthly
summary, as verified in earlier sublistings.
*/


-- 6.10 — Multiple CTEs / Top Three per Platform
-- 6.10.1 — Aggregate Installs by Campaign and Platform
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, examine all marketing observation
-- records and calculate the total number of installations
-- generated separately by each marketing campaign on each
-- mobile platform. Use each observation's Campaign_ID to
-- retrieve its campaign identifier and campaign name from
-- the campaign dimension, and use its Platform_ID to
-- retrieve the corresponding platform name from the
-- platform dimension. Combine all installation records
-- belonging to the same unique campaign-platform
-- combination into one summary row, ensuring that a
-- campaign operating on both Android and iOS receives
-- a separate installation total for each platform.
-- Include campaigns with zero installations, and do not
-- combine Android and iOS installation totals into a
-- single campaign total. Display the campaign identifier,
-- campaign name, platform name and total installations,
-- ordered alphabetically by platform and then from highest
-- to lowest installations within each platform, using
-- campaign identifier as a consistent tie-breaker. This
-- aggregated dataset will form the foundation for ranking
-- and selecting the top three campaigns independently
-- on Android and iOS.
-- Business question (short): How many installations did
-- each Midnight Arcade campaign generate separately
-- on Android and iOS?
-- Task: Aggregate installation totals by campaign and platform.
-- (Give each campaign a separate Android and iOS total.)

SELECT
    C.Campaign_ID,
    C.Campaign_Name,
    P.Platform_Name,
    SUM(F.Installs) AS Total_Installs
FROM Fact_Marketing_Staging AS F
INNER JOIN Dim_Campaign_Staging AS C
    ON F.Campaign_ID = C.Campaign_ID
INNER JOIN Dim_Platform_Staging AS P
    ON F.Platform_ID = P.Platform_ID
GROUP BY
    C.Campaign_ID,
    C.Campaign_Name,
    P.Platform_Name
ORDER BY
    P.Platform_Name ASC,
    Total_Installs DESC,
    C.Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows how many installs each marketing campaign
generated separately on Android and iOS.

Each campaign-platform combination has one row.

IMPORTANT:
A campaign with zero installs remains included
if it has matching marketing observation records.

A campaign with no records on a platform does
not receive an artificial zero-install row.

This aggregation prepares the data for
platform-specific rankings in 6.10.2.
*/


-- 6.10 — Multiple CTEs / Top Three per Platform
-- 6.10.2 — Apply ROW_NUMBER() Partitioned by Platform
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all marketing observation records belonging
-- to each unique campaign-platform combination and calculate the
-- total installations generated by each campaign separately on
-- Android and iOS. Use each marketing record's Campaign_ID to
-- retrieve the campaign identifier and name from the campaign
-- dimension, and its Platform_ID to retrieve the platform name
-- from the platform dimension. Produce one summary row per
-- campaign-platform combination, including campaigns with zero
-- installations where marketing records exist. Next, divide
-- these aggregated campaign results into separate Android and
-- iOS ranking groups using the platform name. Within each
-- platform independently, assign a unique sequential ranking
-- number to every campaign, starting with rank 1 for the
-- campaign generating the highest installations and continuing
-- to the lowest. If two campaigns on the same platform have
-- identical installation totals, assign the lower ranking
-- number to the campaign with the smaller Campaign_ID. Restart
-- the ranking at 1 for each platform without combining Android
-- and iOS rankings. Display the campaign identifier, campaign
-- name, platform, total installations and platform-specific
-- ranking number for every campaign-platform combination,
-- ordered alphabetically by platform and then by ranking
-- number. Retain all ranked campaigns without filtering to
-- the top three yet.
-- Business question (short): How can Midnight Arcade assign
-- unique installation rankings to campaigns separately
-- on Android and iOS?
-- Task: Rank every campaign independently on each platform.
-- (Give Android and iOS their own ranking lists.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        ROW_NUMBER() OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Platform_Campaign_Rank
    FROM Campaign_Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Platform_Campaign_Rank
FROM Platform_Campaign_Ranking
ORDER BY
    Platform_Name ASC,
    Platform_Campaign_Rank ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each campaign's installation ranking within
its own mobile platform.

Android and iOS maintain separate ranking lists,
each starting with rank 1.

IMPORTANT:
PARTITION BY Platform_Name restarts the rankings
for each platform without removing campaign rows.

ROW_NUMBER() produces unique ranking numbers.
Campaign_ID resolves ties deterministically.

All 29 campaign-platform combinations remain
in the output, including zero-install campaigns.

The top-three filter will be applied in 6.10.3.
*/



-- 6.10 — Multiple CTEs / Top Three per Platform
-- 6.10.3 — Final SELECT: Return Ranks 1–3
-- Business question (full): For Midnight Arcade's 2026
-- marketing performance, combine all marketing observation
-- records belonging to each unique campaign-platform
-- combination and calculate total installations generated
-- by each campaign separately on Android and iOS. Use each
-- observation's Campaign_ID to retrieve the campaign
-- identifier and name from the campaign dimension, and its
-- Platform_ID to retrieve the platform name from the platform
-- dimension. Produce one summary row per campaign-platform
-- combination, keeping Android and iOS installation totals
-- separate. Next, divide these campaign-level results into
-- separate Android and iOS ranking groups and assign a unique
-- sequential ranking number to every campaign within its own
-- platform, starting with 1 for the highest installation
-- total. Resolve tied installation totals by assigning the
-- lower ranking number to the campaign with the smaller
-- Campaign_ID. Finally, select only campaigns ranked 1, 2
-- or 3 within each platform, excluding all campaigns ranked
-- 4 or lower. Display the campaign identifier, campaign name,
-- platform name, total installations and platform-specific
-- ranking number, ordered alphabetically by platform and
-- then from rank 1 to rank 3. Return exactly three campaigns
-- per platform, producing six rows in total.
-- Business question (short): Which three campaigns generated
-- the most installations on Android and which three generated
-- the most on iOS?
-- Task: Return the top three campaigns within each platform.
-- (Keep only ranking numbers 1, 2 and 3 for Android and iOS.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        ROW_NUMBER() OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Platform_Campaign_Rank
    FROM Campaign_Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Platform_Campaign_Rank
FROM Platform_Campaign_Ranking
WHERE Platform_Campaign_Rank BETWEEN 1 AND 3
ORDER BY
    Platform_Name ASC,
    Platform_Campaign_Rank ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies the three highest-installation campaigns
on Android and the three highest on iOS.

Each platform has its own independent rankings.

IMPORTANT:
ROW_NUMBER() assigns unique ranks and uses Campaign_ID
to break ties consistently.

The top-three filter is applied AFTER the window
ranking has been calculated in the second CTE.

Ranking by installs identifies installation leaders,
not necessarily the most cost-efficient campaigns.
*/






-- 6.10 — Multiple CTEs / Top Three per Platform
-- 6.10.4 — Verify Rankings and Define Tie-Breaking Rules
-- Business question (full): For Midnight Arcade's 2026 marketing
-- performance, combine all marketing observation records belonging
-- to each unique campaign-platform combination and calculate the
-- total installations generated separately by each campaign on
-- Android and iOS. Retrieve each campaign's identifier and name
-- from the campaign dimension and its platform name from the
-- platform dimension, producing one summary row per campaign-platform
-- combination. Next, rank campaigns independently within each
-- platform from highest to lowest installations using ROW_NUMBER(),
-- assigning the lower ranking number to the smaller Campaign_ID
-- whenever installation totals are identical. Also calculate a
-- separate RANK() based only on total installations to identify
-- campaigns that share the same installation performance ranking.
-- Retrieve the installation total of the next-ranked campaign
-- within each platform using LEAD(), so the business can detect
-- whether the third-ranked campaign is tied with the fourth-ranked
-- campaign at the Top Three selection boundary. Finally, display
-- only the top three campaigns on each platform, showing their
-- identifier, name, platform, total installations, unique ranking
-- number, shared installation ranking, next-ranked campaign's
-- installations and a status indicating whether a tie exists
-- at the third-place cutoff. Order the results by platform and
-- unique ranking number, returning exactly six campaign-platform
-- rows.
-- Business question (short): Are Midnight Arcade's Top Three
-- platform rankings consistent, and would tied installations
-- affect which campaigns enter the Top Three?
-- Task: Verify platform rankings and detect third-place ties.
-- (Check whether any campaign shares the third-place total.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Ranking_Verification AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,

        ROW_NUMBER() OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Platform_Campaign_Rank,

        RANK() OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC
        ) AS Shared_Install_Rank,

        LEAD(Total_Installs) OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Next_Campaign_Installs

    FROM Campaign_Platform_Installs
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Platform_Name,
    Total_Installs,
    Platform_Campaign_Rank,
    Shared_Install_Rank,
    Next_Campaign_Installs,
    CASE
        WHEN Platform_Campaign_Rank = 3
             AND Total_Installs = Next_Campaign_Installs
            THEN 'TIE AT CUTOFF'
        WHEN Platform_Campaign_Rank = 3
            THEN 'NO TIE AT CUTOFF'
        ELSE 'NOT CUTOFF POSITION'
    END AS Top_Three_Tie_Status
FROM Platform_Ranking_Verification
WHERE Platform_Campaign_Rank BETWEEN 1 AND 3
ORDER BY
    Platform_Name ASC,
    Platform_Campaign_Rank ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Verifies the Top Three installation rankings for
Android and iOS and checks whether the third-place
campaign ties with the fourth-place campaign.

ROW_NUMBER(): Assigns unique deterministic positions.

RANK(): Reveals shared installation rankings.

LEAD(): Retrieves the next-ranked campaign's installs.

IMPORTANT:
Campaign_ID breaks installation ties consistently,
but it does not make a tied campaign perform better.

When a tie occurs at third place, ROW_NUMBER() still
selects exactly three campaigns per platform.

The tie status highlights when the excluded fourth
campaign has the same installation total as third place.
*/




-- 6.10 — Multiple CTEs / Top Three per Platform
-- 6.10.5 — Compare the Strongest Campaigns Across Android and iOS
-- Business question (full): For Midnight Arcade's 2026 marketing performance, combine all marketing observation records belonging to each unique campaign-platform combination and calculate total installations generated by each marketing campaign separately on Android and iOS. Retrieve each campaign's identifier and name from the campaign dimension and its platform name from the platform dimension, producing one summary row per campaign-platform combination. Next, rank campaigns independently within Android and iOS by their total installations from highest to lowest, assigning unique sequential ranking numbers using ROW_NUMBER() and resolving tied installation totals with the smaller Campaign_ID. Using these rankings, identify every campaign that achieved a Top Three ranking on at least one of the two platforms. For each qualifying campaign, place its Android installations and Android ranking beside its iOS installations and iOS ranking in a single summary row, including the campaign's combined installations across both platforms. Retain the actual installation totals and rankings on both platforms even when a campaign ranks outside the Top Three on one platform. Use NULL where a campaign has no observations on a platform rather than inventing zero installations. Display the campaign identifier, campaign name, Android installations, Android ranking, iOS installations, iOS ranking and combined installations, ordered from highest to lowest combined installations, using campaign identifier to break ties.
-- Business question (short): Which campaigns reached the Top
-- Three on Android or iOS, and how do their installations
-- and rankings compare across both platforms?
-- Task: Compare leading campaigns between Android and iOS.
-- (Put each leading campaign's two platform results side by side.)

;WITH Campaign_Platform_Installs AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name,
        SUM(F.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS F
    INNER JOIN Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    INNER JOIN Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        P.Platform_Name
),

Platform_Campaign_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Platform_Name,
        Total_Installs,
        ROW_NUMBER() OVER(
            PARTITION BY Platform_Name
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Platform_Campaign_Rank
    FROM Campaign_Platform_Installs
),

Cross_Platform_Comparison AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        MAX(CASE WHEN Platform_Name = 'Android'
            THEN Total_Installs END) AS Android_Installs,
        MAX(CASE WHEN Platform_Name = 'Android'
            THEN Platform_Campaign_Rank END) AS Android_Rank,
        MAX(CASE WHEN Platform_Name = 'iOS'
            THEN Total_Installs END) AS iOS_Installs,
        MAX(CASE WHEN Platform_Name = 'iOS'
            THEN Platform_Campaign_Rank END) AS iOS_Rank,
        SUM(Total_Installs) AS Combined_Installs
    FROM Platform_Campaign_Ranking
    GROUP BY
        Campaign_ID,
        Campaign_Name
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Android_Installs,
    Android_Rank,
    iOS_Installs,
    iOS_Rank,
    Combined_Installs
FROM Cross_Platform_Comparison
WHERE Android_Rank BETWEEN 1 AND 3
   OR iOS_Rank BETWEEN 1 AND 3
ORDER BY
    Combined_Installs DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Identifies campaigns ranking in the Top Three
on at least one mobile platform.

Compares their Android and iOS installation
totals and rankings side by side.

A campaign may rank highly on one platform
while occupying a lower position on another.

IMPORTANT:
The Top Three qualification applies to either
platform, not necessarily both platforms.

Actual platform rankings are preserved even
when they exceed rank 3.

NULL indicates no campaign-platform observation
exists. It must not be confused with zero installs.

Combined_Installs includes both platforms,
including any platform where the rank exceeds 3.
*/








-- 7.1 — Final Data Quality Certification
-- 7.1.1 — Verify Final Table Row Counts
-- Business question (full): Before Midnight Arcade's marketing analytics data is approved for final reporting and delivery, verify that all six cleaned staging tables in the sweeps_db2 database contain their expected numbers of records. For each staging table, retrieve its actual row count using COUNT(*) and compare it against the previously established expected row count. Calculate the numerical difference between actual and expected records for each table, and classify the result as PASS when the counts match exactly or FAIL when they differ. Display one validation row per staging table, showing the table name, expected row count, actual row count, numerical difference and validation status, so the business can confirm that all required marketing data remains intact before final publication.
-- Business question (short): Do all six cleaned staging
-- tables contain the expected number of records?
-- Task: Certify final row counts across all staging tables.
-- (Check that every table still has the right number of rows.)

USE sweeps_db2;
GO

;WITH Expected_Row_Counts AS (
    SELECT 'Fact_Marketing_Staging' AS Table_Name,
           10000 AS Expected_Rows
    UNION ALL
    SELECT 'Dim_Date_Staging', 365
    UNION ALL
    SELECT 'Dim_Campaign_Staging', 15
    UNION ALL
    SELECT 'Dim_Geography_Staging', 5
    UNION ALL
    SELECT 'Dim_Platform_Staging', 2
    UNION ALL
    SELECT 'Dim_CustomerSegment_Staging', 61
),

Actual_Row_Counts AS (
    SELECT 'Fact_Marketing_Staging' AS Table_Name,
           COUNT(*) AS Actual_Rows
    FROM dbo.Fact_Marketing_Staging

    UNION ALL
    SELECT 'Dim_Date_Staging', COUNT(*)
    FROM dbo.Dim_Date_Staging

    UNION ALL
    SELECT 'Dim_Campaign_Staging', COUNT(*)
    FROM dbo.Dim_Campaign_Staging

    UNION ALL
    SELECT 'Dim_Geography_Staging', COUNT(*)
    FROM dbo.Dim_Geography_Staging

    UNION ALL
    SELECT 'Dim_Platform_Staging', COUNT(*)
    FROM dbo.Dim_Platform_Staging

    UNION ALL
    SELECT 'Dim_CustomerSegment_Staging', COUNT(*)
    FROM dbo.Dim_CustomerSegment_Staging
),

Row_Count_Validation AS (
    SELECT
        E.Table_Name,
        E.Expected_Rows,
        A.Actual_Rows,
        A.Actual_Rows - E.Expected_Rows AS Difference,
        CASE
            WHEN A.Actual_Rows = E.Expected_Rows
                THEN 'PASS'
            ELSE 'FAIL'
        END AS Validation_Status
    FROM Expected_Row_Counts AS E
    INNER JOIN Actual_Row_Counts AS A
        ON E.Table_Name = A.Table_Name
)

SELECT
    Table_Name,
    Expected_Rows,
    Actual_Rows,
    Difference,
    Validation_Status
FROM Row_Count_Validation
ORDER BY Table_Name ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Confirms whether all six cleaned staging tables
retain their expected number of records.

PASS = Actual row count matches expected count.
FAIL = Actual row count differs from expected count.

IMPORTANT:
All six tables must pass before certification.

Row count validation alone does not prove that
the underlying data values are correct.

The CustomerSegment expected count is 61 based
on the earlier staging-table validation baseline.
*/



-- 7.1 — Final Data Quality Certification
-- 7.1.2 — Verify Marketing Observation ID Uniqueness
-- Business question (full): Before Midnight Arcade's cleaned
-- marketing data is approved for final reporting, verify that
-- every record in the Fact_Marketing_Staging table has a valid
-- and unique Marketing_Performance_ID. Examine all 10,000
-- marketing observations and calculate the total number of
-- records, the number of records with a NULL marketing
-- performance identifier, and the number of distinct non-NULL
-- marketing performance identifiers. Determine whether any
-- identifier appears more than once by grouping records by
-- Marketing_Performance_ID, counting the occurrences of each
-- identifier and identifying any repeated values. Produce one
-- consolidated validation row showing the total records,
-- distinct identifiers, NULL identifiers, repeated identifier
-- values and validation status. Classify the result as PASS
-- only when every record has a non-NULL identifier and no
-- identifier is repeated; otherwise classify it as FAIL,
-- so the business can confirm that every marketing observation
-- is uniquely identifiable before reporting.
-- Business question (short): Does every marketing observation
-- have a unique, non-NULL Marketing_Performance_ID?
-- Task: Verify marketing observation identifier uniqueness.
-- (Make sure every marketing record has its own ID.)

USE sweeps_db2;
GO

;WITH Identifier_Summary AS (
    SELECT
        COUNT(*) AS Total_Records,
        COUNT(DISTINCT Marketing_Performance_ID)
            AS Distinct_Identifiers,
        SUM(CASE
            WHEN Marketing_Performance_ID IS NULL
            THEN 1 ELSE 0
        END) AS Null_Identifiers
    FROM dbo.Fact_Marketing_Staging
),

Duplicate_Identifiers AS (
    SELECT
        Marketing_Performance_ID,
        COUNT(*) AS ID_Occurrences
    FROM dbo.Fact_Marketing_Staging
    WHERE Marketing_Performance_ID IS NOT NULL
    GROUP BY Marketing_Performance_ID
    HAVING COUNT(*) > 1
),

Duplicate_Summary AS (
    SELECT
        COUNT(*) AS Repeated_Identifier_Values
    FROM Duplicate_Identifiers
)

SELECT
    I.Total_Records,
    I.Distinct_Identifiers,
    I.Null_Identifiers,
    D.Repeated_Identifier_Values,
    CASE
        WHEN I.Null_Identifiers = 0
         AND D.Repeated_Identifier_Values = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM Identifier_Summary AS I
CROSS JOIN Duplicate_Summary AS D;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Confirms whether every marketing observation
has its own non-NULL unique identifier.

PASS: Every ID exists and is unique.
FAIL: At least one ID is missing or repeated.

IMPORTANT:
COUNT(DISTINCT ...) ignores NULL values.

HAVING COUNT(*) > 1 identifies IDs that appear
more than once in the fact table.

This validation does not modify any records.
*/


-- 7.1 — Final Data Quality Certification
-- 7.1.3 — Verify Foreign Key Referential Integrity
-- Business question (full): Before Midnight Arcade's 2026
-- marketing dataset is approved for final reporting, examine
-- all 10,000 records in Fact_Marketing_Staging and verify that
-- every foreign key correctly references an existing record
-- in its corresponding cleaned dimension table. Separately
-- check Campaign_ID, Date_ID, Country_ID, Platform_ID and
-- CustomerSegment_ID against their respective dimension tables.
-- For each foreign key, identify marketing observations whose
-- reference is either NULL or does not match any identifier
-- in the corresponding dimension table, and count the number
-- of invalid references. Produce one validation row per foreign
-- key, showing the foreign key name, corresponding dimension
-- table, number of invalid references and validation status.
-- Classify a foreign key as PASS when it has zero invalid
-- references and FAIL otherwise, so the business can establish
-- that marketing observations will not lose their dimensional
-- relationships during reporting.
-- Business question (short): Do all five foreign keys in
-- Midnight Arcade's marketing fact table correctly reference
-- their dimension tables?
-- Task: Verify all five fact-to-dimension relationships.
-- (Make sure every marketing record points to a valid dimension.)

USE sweeps_db2;
GO

;WITH Foreign_Key_Checks AS (
    SELECT
        'Campaign_ID' AS Foreign_Key,
        'Dim_Campaign_Staging' AS Dimension_Table,
        COUNT(*) AS Invalid_References
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Campaign_Staging AS D
        ON F.Campaign_ID = D.Campaign_ID
    WHERE D.Campaign_ID IS NULL

    UNION ALL

    SELECT
        'Date_ID',
        'Dim_Date_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Date_ID IS NULL

    UNION ALL

    SELECT
        'Country_ID',
        'Dim_Geography_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Geography_Staging AS D
        ON F.Country_ID = D.Country_ID
    WHERE D.Country_ID IS NULL

    UNION ALL

    SELECT
        'Platform_ID',
        'Dim_Platform_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Platform_Staging AS D
        ON F.Platform_ID = D.Platform_ID
    WHERE D.Platform_ID IS NULL

    UNION ALL

    SELECT
        'CustomerSegment_ID',
        'Dim_CustomerSegment_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_CustomerSegment_Staging AS D
        ON F.CustomerSegment_ID = D.CustomerSegment_ID
    WHERE D.CustomerSegment_ID IS NULL
)

SELECT
    Foreign_Key,
    Dimension_Table,
    Invalid_References,
    CASE
        WHEN Invalid_References = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM Foreign_Key_Checks
ORDER BY Foreign_Key ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Checks that every marketing observation references
valid records in all five dimension tables.

PASS = Zero unmatched or NULL foreign key references.
FAIL = One or more invalid foreign key references.

IMPORTANT:
LEFT JOIN preserves fact records when a matching
dimension record cannot be found.

WHERE D.ID IS NULL identifies these unmatched records,
including NULL foreign keys.

This verifies the existence of matching dimension keys.
Dimension key uniqueness is a separate validation.
*/


USE sweeps_db2;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Fact_Marketing_Staging',
    'Dim_Geography_Staging'
)
AND (
    COLUMN_NAME LIKE '%Geo%'
    OR COLUMN_NAME LIKE '%City%'
    OR COLUMN_NAME LIKE '%Location%'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;


USE sweeps_db2;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Fact_Marketing_Staging',
    'Dim_Geography_Staging'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;




-- 7.1 — Final Data Quality Certification
-- 7.1.3 — Verify Foreign Key Referential Integrity
-- Business question (full): Before Midnight Arcade's 2026
-- marketing dataset is approved for final reporting, examine
-- all 10,000 records in Fact_Marketing_Staging and verify that
-- every foreign key correctly references an existing record
-- in its corresponding cleaned dimension table. Separately
-- check Campaign_ID, Date_ID, Country_ID, Platform_ID and
-- CustomerSegment_ID against their respective dimension tables.
-- For each foreign key, identify marketing observations whose
-- reference is either NULL or does not match any identifier
-- in the corresponding dimension table, and count the number
-- of invalid references. Produce one validation row per foreign
-- key, showing the foreign key name, corresponding dimension
-- table, number of invalid references and validation status.
-- Classify a foreign key as PASS when it has zero invalid
-- references and FAIL otherwise, so the business can establish
-- that marketing observations will not lose their dimensional
-- relationships during reporting.
-- Business question (short): Do all five foreign keys in
-- Midnight Arcade's fact table correctly reference
-- their dimension tables?
-- Task: Verify all five fact-to-dimension relationships.
-- (Check that every marketing record has valid dimension keys.)

USE sweeps_db2;
GO

;WITH Foreign_Key_Checks AS (
    SELECT
        'Campaign_ID' AS Foreign_Key,
        'Dim_Campaign_Staging' AS Dimension_Table,
        COUNT(*) AS Invalid_References
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Campaign_Staging AS D
        ON F.Campaign_ID = D.Campaign_ID
    WHERE D.Campaign_ID IS NULL

    UNION ALL

    SELECT
        'Date_ID',
        'Dim_Date_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Date_Staging AS D
        ON F.Date_ID = D.Date_ID
    WHERE D.Date_ID IS NULL

    UNION ALL

    SELECT
        'Country_ID',
        'Dim_Geography_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Geography_Staging AS D
        ON F.Country_ID = D.Country_ID
    WHERE D.Country_ID IS NULL

    UNION ALL

    SELECT
        'Platform_ID',
        'Dim_Platform_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Platform_Staging AS D
        ON F.Platform_ID = D.Platform_ID
    WHERE D.Platform_ID IS NULL

    UNION ALL

    SELECT
        'CustomerSegment_ID',
        'Dim_CustomerSegment_Staging',
        COUNT(*)
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_CustomerSegment_Staging AS D
        ON F.CustomerSegment_ID = D.CustomerSegment_ID
    WHERE D.CustomerSegment_ID IS NULL
)

SELECT
    Foreign_Key,
    Dimension_Table,
    Invalid_References,
    CASE
        WHEN Invalid_References = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM Foreign_Key_Checks
ORDER BY Foreign_Key ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Checks whether every marketing observation references
existing records in all five dimension tables.

PASS = No missing or unmatched foreign key references.
FAIL = At least one invalid foreign key reference.

IMPORTANT:
The geography relationship uses Country_ID,
not Geography_ID, as verified against the schema.

LEFT JOIN preserves unmatched fact records.
WHERE D.ID IS NULL identifies invalid relationships.

Dimension key uniqueness is checked separately.
*/



-- 7.1 — Final Data Quality Certification
-- 7.1.4 — Verify Dimension Primary Key Uniqueness
-- Business question (full): Before Midnight Arcade's cleaned
-- marketing dataset is approved for final reporting, examine
-- all five dimension tables in the sweeps_db2 database and
-- verify that each dimension contains unique, non-NULL
-- identifier values. Separately examine Campaign_ID in
-- Dim_Campaign_Staging, Date_ID in Dim_Date_Staging,
-- Country_ID in Dim_Geography_Staging, Platform_ID in
-- Dim_Platform_Staging and CustomerSegment_ID in
-- Dim_CustomerSegment_Staging. For each dimension, calculate
-- the total number of records, the number of distinct non-NULL
-- identifiers and the number of NULL identifiers. Calculate
-- the difference between the total record count and distinct
-- identifier count to identify records that cannot be accounted
-- for by unique, non-NULL identifiers. Produce one validation
-- row per dimension table showing its name, key column, total
-- records, distinct identifiers, NULL identifiers, numerical
-- difference and validation status. Classify each dimension
-- as PASS only when its identifiers are all non-NULL and unique;
-- otherwise classify it as FAIL, ensuring that joining the
-- marketing fact table to these dimensions cannot multiply
-- fact records because of duplicate dimension identifiers.
-- Business question (short): Do all five cleaned dimension
-- tables contain unique, non-NULL identifiers suitable for
-- reliable fact-to-dimension joins?
-- Task: Verify uniqueness and completeness of dimension keys.
-- (Make sure every dimension record has its own unique ID.)

USE sweeps_db2;
GO

;WITH Dimension_Key_Summary AS (
    SELECT
        'Dim_Campaign_Staging' AS Dimension_Table,
        'Campaign_ID' AS Key_Column,
        COUNT(*) AS Total_Records,
        COUNT(DISTINCT Campaign_ID) AS Distinct_Identifiers,
        COUNT(*) - COUNT(Campaign_ID) AS Null_Identifiers
    FROM dbo.Dim_Campaign_Staging

    UNION ALL

    SELECT
        'Dim_Date_Staging',
        'Date_ID',
        COUNT(*),
        COUNT(DISTINCT Date_ID),
        COUNT(*) - COUNT(Date_ID)
    FROM dbo.Dim_Date_Staging

    UNION ALL

    SELECT
        'Dim_Geography_Staging',
        'Country_ID',
        COUNT(*),
        COUNT(DISTINCT Country_ID),
        COUNT(*) - COUNT(Country_ID)
    FROM dbo.Dim_Geography_Staging

    UNION ALL

    SELECT
        'Dim_Platform_Staging',
        'Platform_ID',
        COUNT(*),
        COUNT(DISTINCT Platform_ID),
        COUNT(*) - COUNT(Platform_ID)
    FROM dbo.Dim_Platform_Staging

    UNION ALL

    SELECT
        'Dim_CustomerSegment_Staging',
        'CustomerSegment_ID',
        COUNT(*),
        COUNT(DISTINCT CustomerSegment_ID),
        COUNT(*) - COUNT(CustomerSegment_ID)
    FROM dbo.Dim_CustomerSegment_Staging
),

Dimension_Key_Validation AS (
    SELECT
        Dimension_Table,
        Key_Column,
        Total_Records,
        Distinct_Identifiers,
        Null_Identifiers,
        Total_Records - Distinct_Identifiers
            AS Identifier_Difference,
        CASE
            WHEN Total_Records = Distinct_Identifiers
             AND Null_Identifiers = 0
                THEN 'PASS'
            ELSE 'FAIL'
        END AS Validation_Status
    FROM Dimension_Key_Summary
)

SELECT
    Dimension_Table,
    Key_Column,
    Total_Records,
    Distinct_Identifiers,
    Null_Identifiers,
    Identifier_Difference,
    Validation_Status
FROM Dimension_Key_Validation
ORDER BY Dimension_Table ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Checks whether each dimension table has one unique,
non-NULL identifier for every record.

PASS = All dimension identifiers are present and unique.
FAIL = At least one identifier is NULL or repeated.

IMPORTANT:
COUNT(DISTINCT Key) excludes NULL values.

Identifier_Difference counts records not represented
by a distinct, non-NULL identifier. It can reflect
both NULL identifiers and repeated identifiers.

This validates key values but does not create
database PRIMARY KEY constraints.

Clean dimension keys are essential for preserving
fact-table grain when dimensions are joined.
*/



-- 7.1 — Final Data Quality Certification
-- 7.1.5 — Verify Final Numeric Metric Integrity
-- Business question (full): Before Midnight Arcade's cleaned
-- marketing dataset is approved for final reporting, examine
-- all 10,000 observations in Fact_Marketing_Staging and validate
-- the six core numerical marketing metrics: impressions, clicks,
-- installs, attributed registrations, waitlist signups and
-- advertising spend. For each metric separately, count the
-- total marketing records examined, identify how many records
-- contain NULL values, and count how many records contain
-- negative numerical values. Treat zero as a valid value
-- because a marketing observation may legitimately generate
-- no activity or incur no advertising expenditure. Produce
-- one validation row per metric, showing its name, records
-- examined, NULL value count, negative value count and
-- validation status. Classify a metric as PASS when no NULL
-- or negative values exist, and FAIL otherwise, so the
-- business can determine whether these six metrics are
-- sufficiently complete and nonnegative for final reporting.
-- Business question (short): Are Midnight Arcade's six core
-- marketing metrics free from NULL and negative values?
-- Task: Check numeric metrics for NULL and negative values.
-- (Make sure core marketing numbers are present and not negative.)

USE sweeps_db2;
GO

;WITH Metric_Quality_Checks AS (
    SELECT
        'Impressions' AS Metric_Name,
        COUNT(*) AS Records_Examined,
        SUM(CASE WHEN Impressions IS NULL
            THEN 1 ELSE 0 END) AS Null_Values,
        SUM(CASE WHEN Impressions < 0
            THEN 1 ELSE 0 END) AS Negative_Values
    FROM dbo.Fact_Marketing_Staging

    UNION ALL

    SELECT
        'Clicks',
        COUNT(*),
        SUM(CASE WHEN Clicks IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN Clicks < 0 THEN 1 ELSE 0 END)
    FROM dbo.Fact_Marketing_Staging

    UNION ALL

    SELECT
        'Installs',
        COUNT(*),
        SUM(CASE WHEN Installs IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN Installs < 0 THEN 1 ELSE 0 END)
    FROM dbo.Fact_Marketing_Staging

    UNION ALL

    SELECT
        'Attributed_Registrations',
        COUNT(*),
        SUM(CASE WHEN Attributed_Registrations IS NULL
            THEN 1 ELSE 0 END),
        SUM(CASE WHEN Attributed_Registrations < 0
            THEN 1 ELSE 0 END)
    FROM dbo.Fact_Marketing_Staging

    UNION ALL

    SELECT
        'Waitlist_Signups',
        COUNT(*),
        SUM(CASE WHEN Waitlist_Signups IS NULL
            THEN 1 ELSE 0 END),
        SUM(CASE WHEN Waitlist_Signups < 0
            THEN 1 ELSE 0 END)
    FROM dbo.Fact_Marketing_Staging

    UNION ALL

    SELECT
        'Ad_Spend',
        COUNT(*),
        SUM(CASE WHEN Ad_Spend IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN Ad_Spend < 0 THEN 1 ELSE 0 END)
    FROM dbo.Fact_Marketing_Staging
)

SELECT
    Metric_Name,
    Records_Examined,
    Null_Values,
    Negative_Values,
    CASE
        WHEN Null_Values = 0 AND Negative_Values = 0
            THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM Metric_Quality_Checks
ORDER BY Metric_Name ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Checks the completeness and nonnegative values
of six core marketing reporting metrics.

PASS = No NULL or negative values.
FAIL = At least one NULL or negative value.

IMPORTANT:
Zero is valid and does not cause failure.

This check does not test conversion-funnel
relationships or unusual statistical outliers.

Any failure requires investigation before
final data-quality certification.
*/

-- 7.1 — Final Data Quality Certification
-- 7.1.6 — Final Business Logic Validation
-- Business question (full): Before Midnight Arcade's cleaned
-- 2026 marketing dataset is approved for final reporting,
-- examine all 10,000 marketing observations in
-- Fact_Marketing_Staging and verify that their conversion-funnel
-- metrics follow the expected business relationships. For each
-- observation, confirm that the number of clicks does not exceed
-- impressions, installations do not exceed clicks, and attributed
-- registrations do not exceed installations. Separately count
-- observations violating each of these three relationships.
-- Also count the number of observations where all three
-- relationships hold simultaneously, and the number containing
-- at least one violation, ensuring observations violating multiple
-- rules are counted only once in the overall failed-record total.
-- Produce one consolidated validation row displaying the total
-- records examined, violations of each funnel relationship,
-- records passing all rules, records failing at least one rule
-- and the final validation status. Classify the dataset as PASS
-- only when no observation violates any of the three
-- relationships; otherwise classify it as FAIL, so the business
-- can determine whether the marketing conversion funnel is
-- logically consistent before publishing its final reports.
-- Business question (short): Do all 10,000 marketing observations
-- follow the expected conversion sequence from impressions
-- to clicks to installs to attributed registrations?
-- Task: Validate the three conversion-funnel relationships.
-- (Each later funnel stage must not exceed the stage before it.)

USE sweeps_db2;
GO

;WITH Funnel_Rule_Checks AS (
    SELECT
        Marketing_Performance_ID,
        CASE
            WHEN Clicks > Impressions THEN 1 ELSE 0
        END AS Click_Impression_Violation,
        CASE
            WHEN Installs > Clicks THEN 1 ELSE 0
        END AS Install_Click_Violation,
        CASE
            WHEN Attributed_Registrations > Installs THEN 1 ELSE 0
        END AS Registration_Install_Violation
    FROM dbo.Fact_Marketing_Staging
),

Funnel_Validation_Summary AS (
    SELECT
        COUNT(*) AS Total_Records,
        SUM(Click_Impression_Violation)
            AS Click_Impression_Violations,
        SUM(Install_Click_Violation)
            AS Install_Click_Violations,
        SUM(Registration_Install_Violation)
            AS Registration_Install_Violations,
        SUM(CASE
            WHEN Click_Impression_Violation = 0
             AND Install_Click_Violation = 0
             AND Registration_Install_Violation = 0
            THEN 1 ELSE 0
        END) AS Records_Passing_All_Rules,
        SUM(CASE
            WHEN Click_Impression_Violation = 1
              OR Install_Click_Violation = 1
              OR Registration_Install_Violation = 1
            THEN 1 ELSE 0
        END) AS Records_With_Violations
    FROM Funnel_Rule_Checks
)

SELECT
    Total_Records,
    Click_Impression_Violations,
    Install_Click_Violations,
    Registration_Install_Violations,
    Records_Passing_All_Rules,
    Records_With_Violations,
    CASE
        WHEN Records_With_Violations = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS Validation_Status
FROM Funnel_Validation_Summary;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Verifies that marketing observations follow the
expected progression through the conversion funnel.

Impressions >= Clicks >= Installs >= Registrations.

A record that violates several relationships is
counted only once in Records_With_Violations.

IMPORTANT:
All six core numerical metrics were checked for
NULL and negative values in 7.1.5.

These rules assume the metrics represent a nested
conversion funnel within the same observation.

If Midnight Arcade uses different attribution
definitions, those assumptions require review.

This query does not modify the underlying data.
*/



-- 7.1 — Final Data Quality Certification
-- 7.1.7 — Final Data Quality Certification Summary
-- Business question (full): Before Midnight Arcade's cleaned
-- 2026 marketing dataset is approved for final reporting,
-- consolidate the results of the six data-quality validation
-- checks from sublistings 7.1.1 through 7.1.6, recalculated live. Include final table row counts, marketing
-- observation identifier uniqueness, foreign key referential
-- integrity, dimension identifier uniqueness, numerical metric
-- integrity and conversion-funnel business logic. For each
-- validation category, record the number of individual checks
-- performed, the number of checks that passed and the number
-- of checks that failed, using live results from the staging tables. Calculate a separate PASS or
-- FAIL status for each category. Next, calculate the total
-- number of checks performed, passed and failed across all
-- six categories, and assign an overall certification status
-- of CERTIFIED only when every individual check has passed;
-- otherwise assign NOT CERTIFIED. Display one summary row per
-- validation category, including its check counts, category
-- status, overall check totals and overall certification status,
-- ordered by the original validation sequence.
-- Business question (short): Did all six final data-quality
-- validation categories pass, allowing Midnight Arcade's
-- dataset to receive final quality certification?
-- Task: Run all 24 data-quality checks in one report.
-- (Turn our six validations into one final report.)

USE sweeps_db2;
GO

;WITH Check_Results AS (
    -- 1. Row counts (6 checks)
    SELECT 1 AS Validation_Sequence, 'Table Row Counts' AS Validation_Category,
           CASE WHEN COUNT(*) = 10000 THEN 0 ELSE 1 END AS Is_Failed
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 1, 'Table Row Counts',
           CASE WHEN COUNT(*) = 15 THEN 0 ELSE 1 END
    FROM dbo.Dim_Campaign_Staging
    UNION ALL
    SELECT 1, 'Table Row Counts',
           CASE WHEN COUNT(*) = 365 THEN 0 ELSE 1 END
    FROM dbo.Dim_Date_Staging
    UNION ALL
    SELECT 1, 'Table Row Counts',
           CASE WHEN COUNT(*) = 5 THEN 0 ELSE 1 END
    FROM dbo.Dim_Geography_Staging
    UNION ALL
    SELECT 1, 'Table Row Counts',
           CASE WHEN COUNT(*) = 2 THEN 0 ELSE 1 END
    FROM dbo.Dim_Platform_Staging
    UNION ALL
    SELECT 1, 'Table Row Counts',
           CASE WHEN COUNT(*) = 61 THEN 0 ELSE 1 END
    FROM dbo.Dim_CustomerSegment_Staging
    UNION ALL
    -- 2. Fact ID is unique and never NULL (1 check)
    SELECT 2, 'Fact ID Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT Marketing_Performance_ID) THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    -- 3. Every fact ID exists in its dimension (5 checks)
    SELECT 3, 'Foreign Key Integrity',
           CASE WHEN COUNT(*) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Campaign_Staging AS D ON F.Campaign_ID = D.Campaign_ID
    WHERE D.Campaign_ID IS NULL
    UNION ALL
    SELECT 3, 'Foreign Key Integrity',
           CASE WHEN COUNT(*) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Date_Staging AS D ON F.Date_ID = D.Date_ID
    WHERE D.Date_ID IS NULL
    UNION ALL
    SELECT 3, 'Foreign Key Integrity',
           CASE WHEN COUNT(*) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Geography_Staging AS D ON F.Country_ID = D.Country_ID
    WHERE D.Country_ID IS NULL
    UNION ALL
    SELECT 3, 'Foreign Key Integrity',
           CASE WHEN COUNT(*) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_Platform_Staging AS D ON F.Platform_ID = D.Platform_ID
    WHERE D.Platform_ID IS NULL
    UNION ALL
    SELECT 3, 'Foreign Key Integrity',
           CASE WHEN COUNT(*) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging AS F
    LEFT JOIN dbo.Dim_CustomerSegment_Staging AS D ON F.CustomerSegment_ID = D.CustomerSegment_ID
    WHERE D.CustomerSegment_ID IS NULL
    UNION ALL
    -- 4. Dimension IDs are unique and never NULL (5 checks)
    SELECT 4, 'Dimension Key Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT Campaign_ID) THEN 0 ELSE 1 END
    FROM dbo.Dim_Campaign_Staging
    UNION ALL
    SELECT 4, 'Dimension Key Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT Date_ID) THEN 0 ELSE 1 END
    FROM dbo.Dim_Date_Staging
    UNION ALL
    SELECT 4, 'Dimension Key Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT Country_ID) THEN 0 ELSE 1 END
    FROM dbo.Dim_Geography_Staging
    UNION ALL
    SELECT 4, 'Dimension Key Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT Platform_ID) THEN 0 ELSE 1 END
    FROM dbo.Dim_Platform_Staging
    UNION ALL
    SELECT 4, 'Dimension Key Uniqueness',
           CASE WHEN COUNT(*) = COUNT(DISTINCT CustomerSegment_ID) THEN 0 ELSE 1 END
    FROM dbo.Dim_CustomerSegment_Staging
    UNION ALL
    -- 5. No NULL or negative numbers (6 checks)
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Impressions IS NULL OR Impressions < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Clicks IS NULL OR Clicks < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Installs IS NULL OR Installs < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Attributed_Registrations IS NULL OR Attributed_Registrations < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Waitlist_Signups IS NULL OR Waitlist_Signups < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    SELECT 5, 'Numeric Metric Integrity',
           CASE WHEN SUM(CASE WHEN Ad_Spend IS NULL OR Ad_Spend < 0 THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
    UNION ALL
    -- 6. Impressions >= Clicks >= Installs >= Registrations (1 check)
    SELECT 6, 'Business Logic',
           CASE WHEN SUM(CASE WHEN Clicks > Impressions
                               OR Installs > Clicks
                               OR Attributed_Registrations > Installs
                              THEN 1 ELSE 0 END) = 0 THEN 0 ELSE 1 END
    FROM dbo.Fact_Marketing_Staging
),

Validation_Evidence AS (
    SELECT
        Validation_Sequence,
        Validation_Category,
        COUNT(*) AS Checks_Performed,
        SUM(CASE WHEN Is_Failed = 0 THEN 1 ELSE 0 END) AS Checks_Passed,
        SUM(Is_Failed) AS Checks_Failed
    FROM Check_Results
    GROUP BY
        Validation_Sequence,
        Validation_Category
),

Certification_Summary AS (
    SELECT
        Validation_Sequence,
        Validation_Category,
        Checks_Performed,
        Checks_Passed,
        Checks_Failed,
        CASE
            WHEN Checks_Failed = 0
             AND Checks_Passed = Checks_Performed
                THEN 'PASS'
            ELSE 'FAIL'
        END AS Category_Status,
        SUM(Checks_Performed) OVER()
            AS Total_Checks,
        SUM(Checks_Passed) OVER()
            AS Total_Passed,
        SUM(Checks_Failed) OVER()
            AS Total_Failed
    FROM Validation_Evidence
)

SELECT
    Validation_Category,
    Checks_Performed,
    Checks_Passed,
    Checks_Failed,
    Category_Status,
    Total_Checks,
    Total_Passed,
    Total_Failed,
    CASE
        WHEN Total_Failed = 0
         AND Total_Passed = Total_Checks
            THEN 'CERTIFIED'
        ELSE 'NOT CERTIFIED'
    END AS Overall_Certification
FROM Certification_Summary
ORDER BY Validation_Sequence ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Consolidates the six verified quality-control categories
into one final certification report.

Individual checks:
6 + 1 + 5 + 5 + 6 + 1 = 24 checks.

CERTIFIED means all 24 recorded checks passed.

IMPORTANT:
All 24 checks are calculated live from the staging tables.

If source data changes, run this query again and
the result updates by itself.

This certifies the defined checks, not every possible
data-quality or production-readiness requirement.
*/

-- (vw_Executive_KPIs is created in 7.2.1 below, so it is first read there.)


-- 7.2 — Final Reporting Tables and Views
-- 7.2.1 — Executive KPI Reporting View
-- Task: Create the missing view and verify its KPIs.
-- (Save the executive summary query as a reusable view.)
-- Business question: Can Midnight Arcade retrieve its
-- major marketing KPIs from one reusable reporting view?

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_Executive_KPIs AS

WITH Executive_Totals AS (
    SELECT
        COUNT(*) AS Total_Observations,
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Attributed_Registrations) AS Total_Registrations,
        ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging
)

SELECT
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Executive_Totals;
GO

-- Verify that the view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_Executive_KPIs';

-- Retrieve the executive KPI results.
SELECT *
FROM dbo.vw_Executive_KPIs;




-- 7.2 — Final Reporting Tables and Views
-- 7.2.2 — Campaign Performance Reporting View
-- Business question (full): For Midnight Arcade's cleaned 2026 marketing dataset in sweeps_db2, create a reusable SQL Server reporting view named dbo.vw_Campaign_Performance that summarises marketing performance separately for each unique campaign. Join every marketing observation in Fact_Marketing_Staging to its corresponding campaign in Dim_Campaign_Staging using Campaign_ID, and combine all observations belonging to the same campaign into one summary row, regardless of platform, city, customer segment or reporting date. Identify each campaign by its identifier, name and marketing channel. For each campaign, calculate total impressions, clicks, installations, attributed registrations and advertising spend. Using these campaign-level totals, calculate the click-through rate as clicks divided by impressions, click-to-install rate as installations divided by clicks, install-to-registration rate as registrations divided by installations, cost per installation as advertising spend divided by installations, and cost per registration as advertising spend divided by registrations. Multiply conversion rates by 100, round all calculated rates and costs to two decimal places, and protect divisions using NULLIF(). Preserve campaigns with zero installations or registrations when matching observation records exist. Finally, retrieve the view and display one row per campaign, showing all reporting metrics, ordered from highest to lowest total installations, using Campaign_ID to resolve installation ties.
-- Business question (short): Can Midnight Arcade retrieve
-- the performance, conversion rates and acquisition costs
-- of all marketing campaigns from one reusable SQL view?
-- Task: Create and verify the campaign reporting view.
-- (Summarise every campaign in one reusable report.)

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_Campaign_Performance AS

WITH Campaign_Totals AS (
    SELECT
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations)
            AS Total_Registrations,
        ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging AS F
    INNER JOIN dbo.Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Campaign_ID,
        C.Campaign_Name,
        C.Marketing_Channel
)

SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Campaign_Totals;
GO

-- Verify that the reporting view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_Campaign_Performance';

-- Retrieve all campaign performance results.
SELECT *
FROM dbo.vw_Campaign_Performance
ORDER BY
    Total_Installs DESC,
    Campaign_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows each campaign's installation volume,
registration performance, conversion efficiency
and advertising acquisition costs.

Each campaign appears once, combining its
performance across all marketing observations.

IMPORTANT:
The view calculates conversion rates using
aggregated campaign totals, not averages of
individual observation-level conversion rates.

NULLIF prevents division by zero.

Campaigns with zero installations or registrations
remain in the report if fact records exist.

CREATE OR ALTER VIEW stores the query definition.
It does not modify the cleaned staging tables.

The final ORDER BY applies when retrieving the view,
rather than inside the view definition.
*/


-- 7.2 — Final Reporting Tables and Views
-- 7.2.3 — Marketing Channel Performance Reporting View
-- Business question (full): For Midnight Arcade's cleaned 2026 marketing dataset in sweeps_db2, create a reusable SQL Server reporting view named dbo.vw_Channel_Performance that summarises marketing performance separately for each unique marketing channel. Join every marketing observation in Fact_Marketing_Staging to its corresponding campaign in Dim_Campaign_Staging using Campaign_ID, and use the campaign's Marketing_Channel to combine observations belonging to the same channel into one summary row, regardless of individual campaign, platform, city, customer segment or reporting date. For each marketing channel, calculate the number of distinct campaigns, total impressions, total clicks, total installations, total attributed registrations and total advertising spend. Using these channel-level totals, calculate the click-through rate as clicks divided by impressions, click-to-install rate as installations divided by clicks, install-to-registration rate as registrations divided by installations, cost per installation as advertising spend divided by installations, and cost per registration as advertising spend divided by registrations. Multiply conversion rates by 100, round all calculated rates and costs to two decimal places, and protect divisions against zero denominators using NULLIF(). Finally, retrieve the reporting view and display one row per marketing channel, showing all performance measures, ordered from highest to lowest total installations, using the marketing channel name to resolve installation ties.
-- Business question (short): How do Midnight Arcade's
-- marketing channels compare in installation volume,
-- conversion rates and acquisition costs?
-- Task: Create and verify a channel performance reporting view.
-- (Combine campaign results into their marketing channels.)

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_Channel_Performance AS

WITH Channel_Totals AS (
    SELECT
        C.Marketing_Channel,
        COUNT(DISTINCT C.Campaign_ID) AS Total_Campaigns,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations)
            AS Total_Registrations,
        ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging AS F
    INNER JOIN dbo.Dim_Campaign_Staging AS C
        ON F.Campaign_ID = C.Campaign_ID
    GROUP BY
        C.Marketing_Channel
)

SELECT
    Marketing_Channel,
    Total_Campaigns,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Channel_Totals;
GO

-- Verify that the reporting view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_Channel_Performance';

-- Retrieve channel performance results.
SELECT *
FROM dbo.vw_Channel_Performance
ORDER BY
    Total_Installs DESC,
    Marketing_Channel ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows the relative performance of the four
marketing channels.

Each channel combines results from all
campaigns belonging to that channel.

The report measures installation volume,
conversion efficiency and acquisition costs.

IMPORTANT:
COUNT(DISTINCT Campaign_ID) prevents repeated
marketing observations from inflating the
number of campaigns.

GROUP BY Marketing_Channel produces one row
per channel, not one row per campaign.

Conversion rates are calculated using channel
totals, rather than averaging campaign rates.

The view does not modify the staging tables.
*/



-- 7.2 — Final Reporting Tables and Views
-- 7.2.4 — Geography Performance Reporting View
-- Business question (full): For Midnight Arcade's cleaned 2026
-- marketing dataset in sweeps_db2, create a reusable SQL Server
-- reporting view named dbo.vw_Geography_Performance that summarises
-- marketing performance separately for each Australian city.
-- Join marketing observations in Fact_Marketing_Staging to
-- Dim_Geography_Staging using the shared Country_ID column,
-- and retrieve each city's name and region. Combine all
-- marketing observations belonging to the same unique geography
-- into one summary row, regardless of campaign, platform,
-- customer segment or reporting date. For each geography,
-- calculate total impressions, clicks, installations, attributed
-- registrations and advertising spend. Using these geographic
-- totals, calculate the click-through rate as clicks divided
-- by impressions, the click-to-install rate as installations
-- divided by clicks, the install-to-registration rate as
-- registrations divided by installations, the cost per
-- installation as advertising spend divided by installations,
-- and the cost per registration as advertising spend divided
-- by registrations. Multiply conversion rates by 100, round
-- calculated rates and costs to two decimal places, and
-- protect division against zero using NULLIF(). Finally,
-- retrieve the reporting view and display one row per geography
-- showing its identifier, city, region, marketing totals,
-- conversion rates and acquisition costs, ordered from
-- highest to lowest installations, with Country_ID resolving ties.
-- Business question (short): How do Midnight Arcade's five
-- Australian markets compare in installations, conversion
-- efficiency and advertising costs?
-- Task: Create and verify the geography performance view.
-- (Summarise marketing performance separately for each city.)

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_Geography_Performance AS

WITH Geography_Totals AS (
    SELECT
        G.Country_ID,
        G.City,
        G.Region,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations)
            AS Total_Registrations,
        ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging AS F
    INNER JOIN dbo.Dim_Geography_Staging AS G
        ON F.Country_ID = G.Country_ID
    GROUP BY
        G.Country_ID,
        G.City,
        G.Region
)

SELECT
    Country_ID,
    City,
    Region,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Geography_Totals;
GO

-- Verify that the reporting view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_Geography_Performance';

-- Retrieve geographic performance results.
SELECT *
FROM dbo.vw_Geography_Performance
ORDER BY
    Total_Installs DESC,
    Country_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Compares marketing performance across
Midnight Arcade's five Australian cities.

Each geography has one reporting row containing
its marketing totals and acquisition costs.

IMPORTANT:
The verified geographic relationship uses
Country_ID, not Geography_ID.

GROUP BY Country_ID, City, Region preserves one
summary row per unique geography identifier.

Conversion rates are calculated from aggregated
totals rather than averaged observation rates.

The view does not modify the staging tables.
*/



-- 7.2 — Final Reporting Tables and Views
-- 7.2.5 — Platform Performance Reporting View
-- Business question (full): For Midnight Arcade's cleaned 2026
-- marketing dataset in sweeps_db2, create a reusable SQL Server
-- reporting view named dbo.vw_Platform_Performance that summarises
-- marketing performance separately for Android and iOS. Join all
-- marketing observations in Fact_Marketing_Staging to their
-- corresponding records in Dim_Platform_Staging using Platform_ID,
-- and retrieve each platform's name. Combine all marketing
-- observations belonging to the same unique platform into one
-- summary row, regardless of campaign, city, customer segment
-- or reporting date. For each platform, calculate the number
-- of marketing observations, total impressions, clicks,
-- installations, attributed registrations and advertising spend.
-- Using these platform-level totals, calculate the click-through
-- rate as clicks divided by impressions, click-to-install rate
-- as installations divided by clicks, install-to-registration
-- rate as registrations divided by installations, cost per
-- installation as advertising spend divided by installations,
-- and cost per registration as advertising spend divided by
-- registrations. Multiply conversion rates by 100, round
-- calculated rates and costs to two decimal places, and protect
-- divisions against zero using NULLIF(). Finally, retrieve the
-- reporting view and display one row per platform, showing its
-- identifier, name, marketing totals, conversion rates and
-- acquisition costs, ordered from highest to lowest installations,
-- using Platform_ID to resolve ties.
-- Business question (short): How do Android and iOS compare
-- in installation volume, conversion performance and
-- advertising acquisition costs?
-- Task: Create and verify the platform performance reporting view.
-- (Summarise Android and iOS separately in one reusable report.)

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_Platform_Performance AS

WITH Platform_Totals AS (
    SELECT
        P.Platform_ID,
        P.Platform_Name,
        COUNT(*) AS Total_Observations,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations)
            AS Total_Registrations,
        ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging AS F
    INNER JOIN dbo.Dim_Platform_Staging AS P
        ON F.Platform_ID = P.Platform_ID
    GROUP BY
        P.Platform_ID,
        P.Platform_Name
)

SELECT
    Platform_ID,
    Platform_Name,
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM Platform_Totals;
GO

-- Verify that the reporting view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_Platform_Performance';

-- Retrieve platform performance results.
SELECT *
FROM dbo.vw_Platform_Performance
ORDER BY
    Total_Installs DESC,
    Platform_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Compares Midnight Arcade's Android and iOS
marketing performance and acquisition costs.

Each platform has one reporting row containing
its aggregated marketing results.

IMPORTANT:
GROUP BY Platform_ID, Platform_Name creates
one summary row per unique platform.

Conversion rates and acquisition costs are
calculated using aggregated platform totals.

The view stores a reusable SQL definition.
It does not modify the cleaned staging tables.
*/



-- 7.2 — Final Reporting Tables and Views
-- 7.2.6 — Customer Segment Performance Reporting View
-- Business question (full): For Midnight Arcade's cleaned 2026
-- marketing dataset in sweeps_db2, create a reusable SQL Server
-- reporting view named dbo.vw_CustomerSegment_Performance that
-- summarises marketing performance separately for each unique
-- customer segment identifier in the cleaned staging data.
-- Join every marketing observation in Fact_Marketing_Staging
-- to its corresponding record in Dim_CustomerSegment_Staging
-- using the shared CustomerSegment_ID. Combine all marketing
-- observations belonging to the same unique customer segment
-- identifier into one summary row, regardless of campaign,
-- platform, geography or reporting date. For each customer
-- segment identifier, calculate the number of marketing
-- observations, total impressions, clicks, installations,
-- attributed registrations and advertising spend. Using
-- these aggregated totals, calculate the click-through rate
-- as clicks divided by impressions, the click-to-install
-- rate as installations divided by clicks, the install-to-
-- registration rate as registrations divided by installations,
-- the cost per installation as advertising spend divided by
-- installations, and the cost per registration as advertising
-- spend divided by registrations. Multiply conversion rates
-- by 100, round calculated rates and costs to two decimal
-- places, and protect divisions against zero using NULLIF().
-- Finally, retrieve the reporting view and display one row
-- per unique customer segment identifier, showing its
-- identifier, marketing totals, conversion rates and
-- acquisition costs, ordered from highest to lowest
-- attributed registrations, with CustomerSegment_ID
-- resolving ties.
-- Business question (short): How does marketing performance
-- differ across Midnight Arcade's customer segment identifiers?
-- Task: Create a customer segment performance reporting view.
-- (Summarise marketing results for each unique segment ID.)

USE sweeps_db2;
GO

CREATE OR ALTER VIEW dbo.vw_CustomerSegment_Performance AS

WITH CustomerSegment_Totals AS (
    SELECT
        S.CustomerSegment_ID,
        COUNT(*) AS Total_Observations,
        SUM(F.Impressions) AS Total_Impressions,
        SUM(F.Clicks) AS Total_Clicks,
        SUM(F.Installs) AS Total_Installs,
        SUM(F.Attributed_Registrations)
            AS Total_Registrations,
        ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
    FROM dbo.Fact_Marketing_Staging AS F
    INNER JOIN dbo.Dim_CustomerSegment_Staging AS S
        ON F.CustomerSegment_ID = S.CustomerSegment_ID
    GROUP BY
        S.CustomerSegment_ID
)

SELECT
    CustomerSegment_ID,
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,

    ROUND(100.0 * Total_Clicks /
        NULLIF(Total_Impressions, 0), 2)
        AS Click_Through_Rate_Percent,

    ROUND(100.0 * Total_Installs /
        NULLIF(Total_Clicks, 0), 2)
        AS Click_To_Install_Rate_Percent,

    ROUND(100.0 * Total_Registrations /
        NULLIF(Total_Installs, 0), 2)
        AS Install_To_Registration_Rate_Percent,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Installs, 0), 2)
        AS Cost_Per_Install,

    ROUND(Total_Ad_Spend /
        NULLIF(Total_Registrations, 0), 2)
        AS Cost_Per_Registration

FROM CustomerSegment_Totals;
GO

-- Verify that the reporting view exists.
SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE name = 'vw_CustomerSegment_Performance';

-- Verify number of segment identifiers and reconciliation.
SELECT
    COUNT(*) AS Segment_ID_Count,
    SUM(Total_Observations) AS Total_Observations,
    SUM(Total_Impressions) AS Total_Impressions,
    SUM(Total_Clicks) AS Total_Clicks,
    SUM(Total_Installs) AS Total_Installs,
    SUM(Total_Registrations) AS Total_Registrations,
    SUM(Total_Ad_Spend) AS Total_Ad_Spend
FROM dbo.vw_CustomerSegment_Performance;

-- Retrieve segment-level reporting results.
SELECT *
FROM dbo.vw_CustomerSegment_Performance
ORDER BY
    Total_Registrations DESC,
    CustomerSegment_ID ASC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Shows marketing volume, conversion performance and
acquisition efficiency separately for each customer
segment identifier represented in the fact table.

IMPORTANT:
CustomerSegment_ID is the validated relationship key.

The staging dimension contains 61 distinct IDs,
but that does not establish 61 business segment
categories or guarantee all IDs occur in the fact.

This view reports identifier-level performance.
A descriptive category-level view requires the
verified segment attribute columns and mapping.

Conversion rates are calculated from segment totals.
No underlying staging records are modified.
*/


-- KERNEL 7.3 — Master Stored Procedure & Execution Control
-- Sublisting 7.3.1 — Create the Analytics Execution Log
-- Task: Create a reusable pipeline execution log.
-- (Keep a diary of every future analytics pipeline run.)
--
-- Business question (full): Can Midnight Arcade create a
-- permanent execution log in sweeps_db2 that records each
-- run of its marketing analytics pipeline, including which
-- process was executed, when it started, when it finished,
-- whether it succeeded or failed, and any relevant error
-- message, so that future stored procedures can be monitored,
-- troubleshot and audited without changing the underlying
-- marketing data?
--
-- Business question (short): Can we track whether each
-- analytics pipeline execution succeeds or fails?

USE sweeps_db2;
GO

IF OBJECT_ID('dbo.Analytics_Execution_Log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Analytics_Execution_Log (
        Execution_ID INT IDENTITY(1,1) PRIMARY KEY,
        Process_Name VARCHAR(150) NOT NULL,
        Start_Time DATETIME2(0) NOT NULL
            DEFAULT SYSDATETIME(),
        End_Time DATETIME2(0) NULL,
        Execution_Status VARCHAR(20) NOT NULL
            DEFAULT 'RUNNING',
        Error_Message NVARCHAR(4000) NULL
    );
END;
GO

-- Verify the execution log exists.
SELECT
    TABLE_NAME AS Table_Name,
    TABLE_TYPE AS Object_Type
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Analytics_Execution_Log';

-- Verify its columns and data types.
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Analytics_Execution_Log'
ORDER BY ORDINAL_POSITION;

-- Check existing execution records.
SELECT *
FROM dbo.Analytics_Execution_Log;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The table will record when analytics processes
run, how they finish, and why they might fail.

IMPORTANT:
This sublisting creates the log structure only.
It does not execute the analytics pipeline or
insert any fabricated execution records.

IF OBJECT_ID prevents recreating an existing
table and accidentally losing prior log entries.

Future stored procedures will write log records.
*/


-- KERNEL 7.3 — Master Stored Procedure & Execution Control
-- Sublisting 7.3.2 — Create the Master Reporting Execution Procedure
-- Task: Create and test a reusable reporting control procedure.
-- (Run reporting checks and record whether they work.)
--
-- Business question (full): Can Midnight Arcade create a
-- reusable stored procedure named dbo.usp_Run_Analytics_Reporting
-- that records the start of a reporting execution in
-- dbo.Analytics_Execution_Log, checks that all six reporting
-- views exist, retrieves the executive KPI report, and records
-- whether the execution succeeded or failed, including its
-- finish time and any SQL Server error message?
--
-- Business question (short): Can one stored procedure
-- execute and monitor our reporting checks?

USE sweeps_db2;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Run_Analytics_Reporting
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Execution_ID INT;

    BEGIN TRY

        INSERT INTO dbo.Analytics_Execution_Log
            (Process_Name, Execution_Status)
        VALUES
            ('Analytics Reporting', 'RUNNING');

        SET @Execution_ID = SCOPE_IDENTITY();

        -- Verify that all six reporting views exist.
        IF (
            SELECT COUNT(*)
            FROM sys.views
            WHERE schema_id = SCHEMA_ID('dbo')
              AND name IN (
                  'vw_Executive_KPIs',
                  'vw_Campaign_Performance',
                  'vw_Channel_Performance',
                  'vw_Geography_Performance',
                  'vw_Platform_Performance',
                  'vw_CustomerSegment_Performance'
              )
        ) <> 6
        BEGIN
            THROW 51001, 'One or more reporting views are missing.', 1;
        END;

        -- Retrieve the executive KPI report.
        SELECT *
        FROM dbo.vw_Executive_KPIs;

        -- Record successful execution.
        UPDATE dbo.Analytics_Execution_Log
        SET
            End_Time = SYSDATETIME(),
            Execution_Status = 'SUCCESS'
        WHERE Execution_ID = @Execution_ID;

    END TRY

    BEGIN CATCH

        -- Record the failure before raising the error.
        IF @Execution_ID IS NOT NULL
        BEGIN
            UPDATE dbo.Analytics_Execution_Log
            SET
                End_Time = SYSDATETIME(),
                Execution_Status = 'FAILED',
                Error_Message = ERROR_MESSAGE()
            WHERE Execution_ID = @Execution_ID;
        END;

        THROW;

    END CATCH;
END;
GO

-- Verify the stored procedure exists.
SELECT
    name AS Procedure_Name,
    type_desc AS Object_Type
FROM sys.procedures
WHERE name = 'usp_Run_Analytics_Reporting'
  AND schema_id = SCHEMA_ID('dbo');

-- Execute the reporting procedure.
EXEC dbo.usp_Run_Analytics_Reporting;

-- Verify the latest execution log.
SELECT TOP (5)
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM dbo.Analytics_Execution_Log
ORDER BY Execution_ID DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The execution log shows whether a reporting run
completed successfully or encountered an error.

IMPORTANT:
This procedure checks reporting-view availability
and retrieves executive KPIs.

It does NOT reload source files, clean data,
or refresh underlying staging tables.

The failure handler can log errors after the
initial RUNNING record has been inserted.
*/


-- KERNEL 7.3 — Master Stored Procedure & Execution Control
-- Sublisting 7.3.3 — Verify Repeatable Execution and Logging
-- Task: Test repeated executions, log accuracy and KPI stability.
-- (Run the same report twice and check its diary.)
--
-- Business question (full): Can Midnight Arcade execute
-- dbo.usp_Run_Analytics_Reporting multiple times without
-- recreating reporting objects or modifying marketing data,
-- and verify that every execution generates a unique log
-- entry marked SUCCESS, with a recorded start time, finish
-- time and no error message, while the executive KPIs
-- remain unchanged?
--
-- Business question (short): Can our reporting procedure
-- run repeatedly and maintain an accurate execution history?

USE sweeps_db2;
GO

-- FIRST: Execute the existing procedure twice.
EXEC dbo.usp_Run_Analytics_Reporting;
EXEC dbo.usp_Run_Analytics_Reporting;

-- SECOND: Inspect the latest execution records.
SELECT TOP (5)
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM dbo.Analytics_Execution_Log
ORDER BY Execution_ID DESC;

-- Verify all recorded reporting executions.
SELECT
    COUNT(*) AS Total_Executions,
    COUNT(DISTINCT Execution_ID) AS Unique_Executions,
    SUM(CASE WHEN Execution_Status = 'SUCCESS'
             THEN 1 ELSE 0 END) AS Successful_Executions,
    SUM(CASE WHEN Execution_Status = 'FAILED'
             THEN 1 ELSE 0 END) AS Failed_Executions,
    SUM(CASE WHEN End_Time IS NULL
                  OR End_Time < Start_Time
                  OR Execution_Status <> 'SUCCESS'
                  OR Error_Message IS NOT NULL
             THEN 1 ELSE 0 END) AS Invalid_Execution_Records
FROM dbo.Analytics_Execution_Log
WHERE Process_Name = 'Analytics Reporting';

-- FINALLY: Verify the original KPI baseline.
SELECT
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend
FROM dbo.vw_Executive_KPIs;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Repeated reporting executions should create
separate log entries without changing KPI values.

IMPORTANT:
The procedure is intentionally executed twice,
so two additional log records are expected.

This verifies repeatability and successful logging.
It does not yet test the error-handling path.
*/



-- KERNEL 7.3 — Master Stored Procedure & Execution Control
-- Sublisting 7.3.4 — Test Failure Handling and Recovery
-- Task: Simulate a failure, verify logging, and retest success.
-- (Make sure our reporting system can record problems.)
--
-- Business question (full): Can Midnight Arcade safely
-- simulate a reporting failure inside
-- dbo.usp_Run_Analytics_Reporting, verify that the
-- execution log records a FAILED status with its finish
-- time and error message, and then execute the reporting
-- procedure successfully again without changing the
-- underlying marketing data or reporting views?
--
-- Business question (short): Does our reporting procedure
-- correctly record failures and recover on the next execution?

USE sweeps_db2;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Run_Analytics_Reporting
    @Simulate_Failure BIT = 0
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Execution_ID INT;

    BEGIN TRY

        INSERT INTO dbo.Analytics_Execution_Log
            (Process_Name, Execution_Status)
        VALUES
            ('Analytics Reporting', 'RUNNING');

        SET @Execution_ID = SCOPE_IDENTITY();

        -- Verify all six reporting views exist.
        IF (
            SELECT COUNT(*)
            FROM sys.views
            WHERE schema_id = SCHEMA_ID('dbo')
              AND name IN (
                  'vw_Executive_KPIs',
                  'vw_Campaign_Performance',
                  'vw_Channel_Performance',
                  'vw_Geography_Performance',
                  'vw_Platform_Performance',
                  'vw_CustomerSegment_Performance'
              )
        ) <> 6
        BEGIN
            THROW 51001, 'One or more reporting views are missing.', 1;
        END;

        -- Controlled failure for testing only.
        IF @Simulate_Failure = 1
        BEGIN
            THROW 51002, 'TEST ONLY: simulated reporting failure.', 1;
        END;

        -- Execute the normal reporting query.
        SELECT *
        FROM dbo.vw_Executive_KPIs;

        UPDATE dbo.Analytics_Execution_Log
        SET
            End_Time = SYSDATETIME(),
            Execution_Status = 'SUCCESS'
        WHERE Execution_ID = @Execution_ID;

    END TRY

    BEGIN CATCH

        IF @Execution_ID IS NOT NULL
        BEGIN
            UPDATE dbo.Analytics_Execution_Log
            SET
                End_Time = SYSDATETIME(),
                Execution_Status = 'FAILED',
                Error_Message = ERROR_MESSAGE()
            WHERE Execution_ID = @Execution_ID;
        END;

        THROW;

    END CATCH;
END;
GO

-- FIRST: Deliberately simulate one failure.
BEGIN TRY
    EXEC dbo.usp_Run_Analytics_Reporting
        @Simulate_Failure = 1;
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS Test_Error_Number,
        ERROR_MESSAGE() AS Test_Error_Message;
END CATCH;

-- SECOND: Confirm the next execution succeeds.
EXEC dbo.usp_Run_Analytics_Reporting
    @Simulate_Failure = 0;

-- FINALLY: Inspect the execution history.
SELECT TOP (5)
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM dbo.Analytics_Execution_Log
ORDER BY Execution_ID DESC;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The execution log should record a controlled
failure followed by a successful recovery.

IMPORTANT:
The simulated error is intentional.

The reporting views and marketing data remain
unchanged.

The stored procedure is altered to accept an
optional test parameter, defaulting to zero.

The simulation parameter should be removed
before production deployment.
*/


-- KERNEL 7.3 — Master Stored Procedure & Execution Control
-- Sublisting 7.3.5 — Finalise the Production Reporting Procedure
-- Task: Remove testing functionality and verify normal execution.
-- (Keep the safety checks, but remove the pretend-error switch.)
--
-- Business question (full): Can Midnight Arcade finalise
-- dbo.usp_Run_Analytics_Reporting for production by removing
-- its temporary failure-simulation parameter, retaining checks
-- for all six reporting views, preserving automatic execution
-- logging and error handling, and verifying that the final
-- procedure runs successfully without modifying the
-- underlying marketing data?
--
-- Business question (short): Is our master reporting
-- procedure ready for normal production execution?

USE sweeps_db2;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Run_Analytics_Reporting
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Execution_ID INT;

    BEGIN TRY

        -- Record the start of the reporting run.
        INSERT INTO dbo.Analytics_Execution_Log
            (Process_Name, Execution_Status)
        VALUES
            ('Analytics Reporting', 'RUNNING');

        SET @Execution_ID = SCOPE_IDENTITY();

        -- Check that all six reporting views exist.
        IF (
            SELECT COUNT(*)
            FROM sys.views
            WHERE schema_id = SCHEMA_ID('dbo')
              AND name IN (
                  'vw_Executive_KPIs',
                  'vw_Campaign_Performance',
                  'vw_Channel_Performance',
                  'vw_Geography_Performance',
                  'vw_Platform_Performance',
                  'vw_CustomerSegment_Performance'
              )
        ) <> 6
        BEGIN
            THROW 51001, 'One or more reporting views are missing.', 1;
        END;

        -- Retrieve the executive reporting KPIs.
        SELECT *
        FROM dbo.vw_Executive_KPIs;

        -- Record successful completion.
        UPDATE dbo.Analytics_Execution_Log
        SET
            End_Time = SYSDATETIME(),
            Execution_Status = 'SUCCESS'
        WHERE Execution_ID = @Execution_ID;

    END TRY

    BEGIN CATCH

        -- Record the error before raising it.
        IF @Execution_ID IS NOT NULL
        BEGIN
            UPDATE dbo.Analytics_Execution_Log
            SET
                End_Time = SYSDATETIME(),
                Execution_Status = 'FAILED',
                Error_Message = ERROR_MESSAGE()
            WHERE Execution_ID = @Execution_ID;
        END;

        THROW;

    END CATCH;
END;
GO

-- Verify the procedure has no input parameters.
SELECT
    P.name AS Procedure_Name,
    COUNT(PR.parameter_id) AS Parameter_Count
FROM sys.procedures AS P
LEFT JOIN sys.parameters AS PR
    ON P.object_id = PR.object_id
WHERE P.name = 'usp_Run_Analytics_Reporting'
  AND P.schema_id = SCHEMA_ID('dbo')
GROUP BY P.name;

-- Execute the final reporting procedure.
EXEC dbo.usp_Run_Analytics_Reporting;

-- Verify the latest execution result.
SELECT TOP (1)
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM dbo.Analytics_Execution_Log
ORDER BY Execution_ID DESC;

-- Verify that executive KPIs remain unchanged.
SELECT
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend
FROM dbo.vw_Executive_KPIs;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The master reporting procedure can run normally,
verify the reporting views, and record its outcome.

IMPORTANT:
The test-failure parameter is removed.

Execution logging and TRY/CATCH remain active.

This is a reporting-control procedure, not a
complete source-ingestion or ETL pipeline.

Marketing staging tables are not modified.
*/




-- KERNEL 7.4 — Final Business Results Display
-- Sublisting 7.4.1 — Executive Marketing Results Display
-- Task: Display and verify the final FY2026 executive KPIs.
-- (Show the business its final marketing report.)
--
-- Business question (full): Can Midnight Arcade retrieve
-- its final FY2026 executive marketing performance from
-- the certified reporting view, displaying total observations,
-- impressions, clicks, installations, registrations,
-- advertising expenditure, conversion rates and acquisition
-- costs in one consolidated business report?
--
-- Business question (short): What were Midnight Arcade's
-- overall marketing results in FY2026?

USE sweeps_db2;
GO

SELECT
    Total_Observations,
    Total_Impressions,
    Total_Clicks,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Click_Through_Rate_Percent,
    Click_To_Install_Rate_Percent,
    Install_To_Registration_Rate_Percent,
    Cost_Per_Install,
    Cost_Per_Registration,

    CASE
        WHEN Total_Observations = 10000
         AND Total_Impressions = 2085345
         AND Total_Clicks = 46786
         AND Total_Installs = 7887
         AND Total_Registrations = 5652
         AND Total_Ad_Spend = 33450.00
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS Executive_Reporting_Status

FROM dbo.vw_Executive_KPIs;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Displays the final FY2026 marketing funnel,
advertising expenditure, conversion rates
and acquisition costs in one executive report.

IMPORTANT:
The CASE statement checks against the verified
FY2026 baseline, not a universal KPI target.

This query reads the existing reporting view.
It does not create or modify any data.
*/



-- KERNEL 7.4 — Final Business Results Display
-- Sublisting 7.4.2 — Campaign & Channel Detailed Results
-- Task: Display campaign/channel results and verify reconciliation.
-- (Compare marketing performance at two reporting levels.)
--
-- Business question (full): Can Midnight Arcade retrieve its
-- final FY2026 campaign-level and marketing channel-level
-- performance from the existing certified reporting views,
-- display each campaign's and channel's installations,
-- registrations, advertising expenditure, click-through rate,
-- click-to-install rate, cost per installation and cost per
-- registration, rank the results by total installations,
-- and verify that both reporting levels reconcile with
-- the overall executive KPI totals?
--
-- Business question (short): Which campaigns and marketing
-- channels performed best, and do their combined results
-- match the executive report?

USE sweeps_db2;
GO

-- FIRST: Final campaign performance report.
SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Click_Through_Rate_Percent,
    Click_To_Install_Rate_Percent,
    Cost_Per_Install,
    Cost_Per_Registration
FROM dbo.vw_Campaign_Performance
ORDER BY
    Total_Installs DESC,
    Campaign_ID ASC;

-- SECOND: Final channel performance report.
SELECT
    Marketing_Channel,
    Total_Campaigns,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Click_Through_Rate_Percent,
    Click_To_Install_Rate_Percent,
    Cost_Per_Install,
    Cost_Per_Registration
FROM dbo.vw_Channel_Performance
ORDER BY
    Total_Installs DESC,
    Marketing_Channel ASC;

-- FINALLY: Reconcile both reports with executive KPIs.
;WITH Reporting_Totals AS (
    SELECT
        'Campaign' AS Reporting_Level,
        SUM(Total_Installs) AS Total_Installs,
        SUM(Total_Registrations) AS Total_Registrations,
        SUM(Total_Ad_Spend) AS Total_Ad_Spend
    FROM dbo.vw_Campaign_Performance

    UNION ALL

    SELECT
        'Channel' AS Reporting_Level,
        SUM(Total_Installs) AS Total_Installs,
        SUM(Total_Registrations) AS Total_Registrations,
        SUM(Total_Ad_Spend) AS Total_Ad_Spend
    FROM dbo.vw_Channel_Performance
)

SELECT
    R.Reporting_Level,
    R.Total_Installs,
    R.Total_Registrations,
    R.Total_Ad_Spend,

    CASE
        WHEN R.Total_Installs = E.Total_Installs
         AND R.Total_Registrations = E.Total_Registrations
         AND R.Total_Ad_Spend = E.Total_Ad_Spend
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS Reconciliation_Status

FROM Reporting_Totals AS R
CROSS JOIN dbo.vw_Executive_KPIs AS E;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The first report ranks individual campaigns.
The second compares the four marketing channels.
The final result checks both against the
executive reporting baseline.

IMPORTANT:
Campaign and channel conversion rates should
not be added together or averaged to reconcile.

Only their underlying additive totals are
reconciled against executive KPIs.

No marketing data or reporting views are modified.
*/

-- KERNEL 7.4 — Final Business Results Display
-- Sublisting 7.4.3 — Geography, Platform & Customer Segment Results
-- Task: Display three reporting levels and verify reconciliation.
-- (Compare markets, devices and customer segments.)
--
-- Business question (full): Can Midnight Arcade retrieve
-- its final FY2026 marketing performance separately by
-- Australian geography, mobile platform and customer segment
-- identifier from the existing SQL reporting views; display
-- installations, registrations, advertising expenditure and
-- acquisition costs; rank each reporting group by performance;
-- and verify that all three reporting levels reconcile with
-- the executive KPI baseline?
--
-- Business question (short): Which cities, platforms and
-- customer segment IDs perform best, and do their results
-- reconcile with the executive report?

USE sweeps_db2;
GO

-- FIRST: Geography performance.
SELECT
    City,
    Region,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Cost_Per_Install,
    Cost_Per_Registration
FROM dbo.vw_Geography_Performance
ORDER BY Total_Installs DESC, Country_ID ASC;

-- SECOND: Platform performance.
SELECT
    Platform_Name,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Cost_Per_Install,
    Cost_Per_Registration
FROM dbo.vw_Platform_Performance
ORDER BY Total_Installs DESC, Platform_ID ASC;

-- THIRD: Customer segment performance.
SELECT
    CustomerSegment_ID,
    Total_Installs,
    Total_Registrations,
    Total_Ad_Spend,
    Cost_Per_Install,
    Cost_Per_Registration
FROM dbo.vw_CustomerSegment_Performance
ORDER BY Total_Registrations DESC, CustomerSegment_ID ASC;

-- FINALLY: Reconcile each reporting level.
;WITH Reporting_Totals AS (
    SELECT
        'Geography' AS Reporting_Level,
        COUNT(*) AS Reporting_Rows,
        SUM(Total_Installs) AS Total_Installs,
        SUM(Total_Registrations) AS Total_Registrations,
        SUM(Total_Ad_Spend) AS Total_Ad_Spend
    FROM dbo.vw_Geography_Performance

    UNION ALL

    SELECT
        'Platform',
        COUNT(*),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_Platform_Performance

    UNION ALL

    SELECT
        'Customer Segment',
        COUNT(*),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_CustomerSegment_Performance
)

SELECT
    R.Reporting_Level,
    R.Reporting_Rows,
    R.Total_Installs,
    R.Total_Registrations,
    R.Total_Ad_Spend,
    CASE
        WHEN R.Total_Installs = E.Total_Installs
         AND R.Total_Registrations = E.Total_Registrations
         AND R.Total_Ad_Spend = E.Total_Ad_Spend
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS Reconciliation_Status
FROM Reporting_Totals AS R
CROSS JOIN dbo.vw_Executive_KPIs AS E;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The three reports compare marketing performance
by geography, platform and segment identifier.

The final table verifies that each reporting
level agrees with the executive baseline.

IMPORTANT:
The 60 customer segment IDs are not necessarily
60 distinct business-facing audience categories.

No staging data or reporting views are modified.
*/



-- KERNEL 7.4 — Final Business Results Display
-- Sublisting 7.4.5 — Final Marketing Performance Highlights
-- Task: Identify the top campaigns by volume and cost efficiency.
-- (Find which campaigns bring the most installs for the money.)
--
-- Business question (full): Can Midnight Arcade retrieve its
-- three highest-performing campaigns by total installations,
-- identify the three most cost-efficient campaigns using cost
-- per installation while excluding campaigns with zero
-- installations, and present these results as a final business
-- performance summary to support future marketing budget decisions?
--
-- Business question (short): Which campaigns deliver the most
-- installations, and which acquire installations at the lowest cost?

USE sweeps_db2;
GO

;WITH Installation_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,
        Cost_Per_Install,
        ROW_NUMBER() OVER (
            ORDER BY Total_Installs DESC, Campaign_ID ASC
        ) AS Performance_Rank
    FROM dbo.vw_Campaign_Performance
),

Cost_Efficiency_Ranking AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,
        Cost_Per_Install,
        ROW_NUMBER() OVER (
            ORDER BY Cost_Per_Install ASC, Campaign_ID ASC
        ) AS Performance_Rank
    FROM dbo.vw_Campaign_Performance
    WHERE Total_Installs > 0
),

Final_Highlights AS (
    SELECT
        'Highest Installations' AS Performance_Category,
        Performance_Rank,
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,
        Cost_Per_Install
    FROM Installation_Ranking
    WHERE Performance_Rank <= 3

    UNION ALL

    SELECT
        'Lowest Cost Per Install',
        Performance_Rank,
        Campaign_ID,
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend,
        Cost_Per_Install
    FROM Cost_Efficiency_Ranking
    WHERE Performance_Rank <= 3
)

SELECT *
FROM Final_Highlights
ORDER BY
    Performance_Category,
    Performance_Rank;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

The first category identifies campaigns that
generate the greatest installation volume.

The second identifies campaigns that acquire
installations at the lowest average cost.

IMPORTANT:
A campaign may appear in both categories.

ROW_NUMBER assigns exactly three campaigns
to each category and resolves ties using Campaign_ID.

Zero-install campaigns are excluded from
cost efficiency ranking because their
cost per install is undefined.

These rankings alone do not establish which
campaign should receive additional budget.
*/


-- KERNEL 7.5 — Final Export Package
-- 7.5.1 — Final Reporting Object Inventory
-- Business question: Do all six reporting views
-- required for handover exist in sweeps_db2?
-- (Check that nothing is missing.)

USE sweeps_db2;
GO

SELECT
    name AS View_Name,
    type_desc AS Object_Type
FROM sys.views
WHERE schema_id = SCHEMA_ID('dbo')
  AND name IN (
      'vw_Executive_KPIs',
      'vw_Campaign_Performance',
      'vw_Channel_Performance',
      'vw_Geography_Performance',
      'vw_Platform_Performance',
      'vw_CustomerSegment_Performance'
  )
ORDER BY name;

SELECT
    COUNT(*) AS Available_Reporting_Views,
    CASE
        WHEN COUNT(*) = 6 THEN 'PASS'
        ELSE 'REVIEW'
    END AS Inventory_Status
FROM sys.views
WHERE schema_id = SCHEMA_ID('dbo')
  AND name IN (
      'vw_Executive_KPIs',
      'vw_Campaign_Performance',
      'vw_Channel_Performance',
      'vw_Geography_Performance',
      'vw_Platform_Performance',
      'vw_CustomerSegment_Performance'
  );

-- Business meaning: Verify that the six reporting
-- definitions needed for handover are present.


-- KERNEL 7.5 — Final Export Package
-- 7.5.2 — Prepare the Six Reporting Exports
-- Business question: Can the six reporting views
-- supply complete, reusable export datasets?
-- (Retrieve every final business report.)

USE sweeps_db2;
GO

-- 1. Executive performance
SELECT *
FROM dbo.vw_Executive_KPIs;

-- 2. Campaign performance
SELECT *
FROM dbo.vw_Campaign_Performance
ORDER BY Total_Installs DESC, Campaign_ID;

-- 3. Channel performance
SELECT *
FROM dbo.vw_Channel_Performance
ORDER BY Total_Installs DESC, Marketing_Channel;

-- 4. Geography performance
SELECT *
FROM dbo.vw_Geography_Performance
ORDER BY Total_Installs DESC, Country_ID;

-- 5. Platform performance
SELECT *
FROM dbo.vw_Platform_Performance
ORDER BY Total_Installs DESC, Platform_ID;

-- 6. Customer segment performance
SELECT *
FROM dbo.vw_CustomerSegment_Performance
ORDER BY Total_Registrations DESC, CustomerSegment_ID;

-- Business meaning: Provide the final marketing
-- reporting datasets for CSV export.


-- KERNEL 7.5 — Final Export Package
-- 7.5.3 — Prepare the Monthly Performance Export
-- Business question: Can Midnight Arcade export
-- monthly FY2026 performance in chronological order?
-- (Make one reporting row for each month.)

USE sweeps_db2;
GO

SELECT
    D.Year,
    D.Month,
    SUM(F.Impressions) AS Total_Impressions,
    SUM(F.Clicks) AS Total_Clicks,
    SUM(F.Installs) AS Total_Installs,
    SUM(F.Attributed_Registrations) AS Total_Registrations,
    ROUND(SUM(F.Ad_Spend), 2) AS Total_Ad_Spend
FROM dbo.Fact_Marketing_Staging AS F
INNER JOIN dbo.Dim_Date_Staging AS D
    ON F.Date_ID = D.Date_ID
WHERE D.Year = 2026
GROUP BY
    D.Year,
    D.Month
ORDER BY
    D.Year,
    D.Month;

-- Business meaning: Show performance across all
-- twelve months for trend analysis and export.


-- KERNEL 7.5 — Final Export Package
-- 7.5.4 — Execution Audit Export
-- Business question: Can the delivery package
-- include its SQL execution audit history?
-- (Show when reporting procedures ran.)

USE sweeps_db2;
GO

SELECT
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM dbo.Analytics_Execution_Log
ORDER BY Execution_ID ASC;

-- Business meaning: Document reporting execution
-- outcomes, including successful and failed runs.


-- KERNEL 7.5 — Final Export Package
-- 7.5.5 — Final Export Package Verification
-- Task: Reconcile all six reporting datasets.
-- (Check every report before handing it over.)
--
-- Business question (full): Can Midnight Arcade
-- verify that each of its six final SQL reporting
-- views contains the expected number of rows and
-- that its total impressions, clicks, installations,
-- registrations and advertising spend exactly
-- match the certified executive reporting baseline,
-- assigning a PASS or REVIEW status to every
-- reporting level?
--
-- Business question (short): Do all six reporting
-- outputs reconcile correctly before final handover?

USE sweeps_db2;
GO

;WITH Export_Totals AS (
    SELECT
        'Executive' AS Reporting_Level,
        COUNT(*) AS Actual_Rows,
        1 AS Expected_Rows,
        SUM(Total_Impressions) AS Total_Impressions,
        SUM(Total_Clicks) AS Total_Clicks,
        SUM(Total_Installs) AS Total_Installs,
        SUM(Total_Registrations) AS Total_Registrations,
        SUM(Total_Ad_Spend) AS Total_Ad_Spend
    FROM dbo.vw_Executive_KPIs

    UNION ALL

    SELECT
        'Campaign', COUNT(*), 15,
        SUM(Total_Impressions),
        SUM(Total_Clicks),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_Campaign_Performance

    UNION ALL

    SELECT
        'Channel', COUNT(*), 4,
        SUM(Total_Impressions),
        SUM(Total_Clicks),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_Channel_Performance

    UNION ALL

    SELECT
        'Geography', COUNT(*), 5,
        SUM(Total_Impressions),
        SUM(Total_Clicks),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_Geography_Performance

    UNION ALL

    SELECT
        'Platform', COUNT(*), 2,
        SUM(Total_Impressions),
        SUM(Total_Clicks),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_Platform_Performance

    UNION ALL

    SELECT
        'Customer Segment', COUNT(*), 60,
        SUM(Total_Impressions),
        SUM(Total_Clicks),
        SUM(Total_Installs),
        SUM(Total_Registrations),
        SUM(Total_Ad_Spend)
    FROM dbo.vw_CustomerSegment_Performance
)

SELECT
    T.Reporting_Level,
    T.Actual_Rows,
    T.Expected_Rows,
    T.Total_Impressions,
    T.Total_Clicks,
    T.Total_Installs,
    T.Total_Registrations,
    T.Total_Ad_Spend,

    CASE
        WHEN T.Actual_Rows = T.Expected_Rows
         AND T.Total_Impressions = E.Total_Impressions
         AND T.Total_Clicks = E.Total_Clicks
         AND T.Total_Installs = E.Total_Installs
         AND T.Total_Registrations = E.Total_Registrations
         AND T.Total_Ad_Spend = E.Total_Ad_Spend
        THEN 'PASS'
        ELSE 'REVIEW'
    END AS Export_Verification_Status

FROM Export_Totals AS T
CROSS JOIN dbo.vw_Executive_KPIs AS E
ORDER BY T.Reporting_Level;

/*
WHAT IS THIS TABLE TELLING THE BUSINESS?

Checks that all six reporting views contain
the expected number of reporting rows and
reconcile with the executive KPI baseline.

IMPORTANT:
PASS confirms database reporting consistency.

It does not independently confirm that CSV
files were saved successfully or that their
contents exactly match the database results.

The monthly and audit CSV files require their
own file-level checks during final handover.

No underlying marketing data is modified.
*/


