-- ============================================================
-- PORT 8: MIDNIGHT ARCADE, MARKETING ANALYSIS
-- Author: Shah Tahsin
-- Tools:  SQL Server, Power BI
-- Data:   10,000 rows of synthetic marketing data for 2026, plus 5 lookup tables
-- ============================================================

-- THE BUSINESS PROBLEM
-- Midnight Arcade spent A$33,450 on ads in 2026.
-- Which ads bring players in cheaply, which ones waste money, and where should the next dollar go?

-- THE ANSWER
-- Move money from Paid Video to Paid Search.
-- One install costs A$14.50 on Paid Video and A$2.35 on Paid Search.

-- CONTENTS
-- Phase 1. Set up the database and load the files
-- Phase 2. Clean the data
-- Phase 3. Explore the data
-- Phase 4. Join everything into one table and build the KPIs
-- Phase 5. Answer the business questions
-- Phase 6. Advanced SQL (window functions, running totals, rankings)
-- Phase 7. Final checks, views and the stored procedure

-- HOW TO RUN IT
-- 1. Change the folder path in 1.3 if your files are somewhere else.
-- 2. Highlight one step at a time and press F5.
-- 3. Do 1.1 to 4.3 in order first. After that, any step in Phases 5 and 6 runs on its own.
--    Phase 7 goes in order too, because the checks need the views.
-- 4. It builds its own database, sweeps_db3, so it can't change any other database.

-- HOW TO READ EACH STEP
-- Line 1 = step number and name.   Line 2 = what it does in plain words.
-- FINDING = what the result shows.


-- ============================================================
-- PHASE 1: SET UP THE DATABASE AND LOAD THE FILES
-- ============================================================

-- ------------------------------------------------------------
-- 1.1 CREATE DATABASE / USE
-- ------------------------------------------------------------

-- 1.1.1 Create the database
-- Makes a new, empty database, but only if it isn't there already.
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'sweeps_db3')
    CREATE DATABASE sweeps_db3;
GO

-- 1.1.2 Go inside it
-- Tells SQL Server which database to work in.
USE sweeps_db3;
GO

-- 1.1.3 Check where we are
-- Should say sweeps_db3. If it doesn't, stop here.
SELECT DB_NAME() AS Active_Database;


-- ------------------------------------------------------------
-- 1.2 CREATE TABLE / DATA TYPES
-- ------------------------------------------------------------

-- What one row means in each table:
-- Dim_Campaign         one campaign          key: Campaign_ID
-- Dim_CustomerSegment  one audience group    key: CustomerSegment_ID
-- Dim_Date             one day               key: Date_ID
-- Dim_Geography        one city              key: Country_ID (the file calls it Country_ID, but it's a city)
-- Dim_Platform         one phone system      key: Platform_ID
-- Fact_Marketing       one marketing record  key: Marketing_Performance_ID, plus the 5 keys above

-- The types used in this project:
-- VARCHAR   text                          NVARCHAR  text that can hold any language
-- INT       whole numbers                 DECIMAL   exact numbers with cents
-- DATE      a calendar day

-- 1.2.1 Create the six raw tables
-- IDs, dates and money are loaded as text first, so a messy value can't stop the load.
DROP TABLE IF EXISTS Dim_Campaign;

CREATE TABLE Dim_Campaign (
    Campaign_ID       VARCHAR(50),
    Campaign_Name     NVARCHAR(255),
    Campaign_Type     NVARCHAR(100),
    Marketing_Channel NVARCHAR(100),
    Scenario_ID       VARCHAR(50),
    Start_Date        VARCHAR(50),
    End_Date          VARCHAR(50)
);

DROP TABLE IF EXISTS Dim_CustomerSegment;

CREATE TABLE Dim_CustomerSegment (
    CustomerSegment_ID VARCHAR(50),
    Behaviour_Segment  NVARCHAR(100),
    Gender             NVARCHAR(50),
    Age_Group          NVARCHAR(50),
    Segment_Source     NVARCHAR(100)
);

DROP TABLE IF EXISTS Dim_Date;

CREATE TABLE Dim_Date (
    Date_ID   VARCHAR(50),
    Full_Date VARCHAR(50),
    Year      INT,
    Quarter   VARCHAR(20),
    Month     INT,
    Day       INT,
    Day_Name  NVARCHAR(50)
);

DROP TABLE IF EXISTS Dim_Geography;

CREATE TABLE Dim_Geography (
    Country_ID   VARCHAR(50),
    Country      NVARCHAR(100),
    Region       NVARCHAR(100),
    City         NVARCHAR(100),
    Market_Group NVARCHAR(100)
);

DROP TABLE IF EXISTS Dim_Platform;

CREATE TABLE Dim_Platform (
    Platform_ID   VARCHAR(50),
    Platform_Name NVARCHAR(100),
    Device_Type   NVARCHAR(100),
    OS_Family     NVARCHAR(100),
    Store         NVARCHAR(100)
);

DROP TABLE IF EXISTS Fact_Marketing;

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
GO


-- ------------------------------------------------------------
-- 1.3 BULK INSERT / CSV IMPORT
-- ------------------------------------------------------------

-- 1.3.1 Load the six files
-- FIRSTROW = 2 skips the header row. The tables were just rebuilt in 1.2.1, so nothing loads twice.
BULK INSERT Dim_Campaign
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Campaign.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

BULK INSERT Dim_CustomerSegment
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_CustomerSegment.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

BULK INSERT Dim_Date
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Date.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

BULK INSERT Dim_Geography
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Geography.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

BULK INSERT Dim_Platform
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Dim_Platform.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');

BULK INSERT Fact_Marketing
FROM 'D:\Institute of Data.Data Analyst\Data analytics\01.FINAL PROJECTS\12. Midnight arcade\project_files_active\Fact_Marketing_10000_RAW.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDQUOTE = '"', ROWTERMINATOR = '0x0a');
GO


-- ------------------------------------------------------------
-- 1.4 SELECT TOP / FIRST LOOK
-- ------------------------------------------------------------

-- 1.4.1 Look at the first rows
-- Checks that each value landed in the right column.
SELECT TOP 5 * FROM Dim_Campaign;
SELECT TOP 5 * FROM Dim_CustomerSegment;
SELECT TOP 5 * FROM Dim_Date;
SELECT TOP 5 * FROM Dim_Geography;
SELECT TOP 5 * FROM Dim_Platform;
SELECT TOP 5 * FROM Fact_Marketing;

-- FINDING: The costs are messy. Some have '$', some have 'AUD', some are plain numbers.


-- 1.4.2 Check the columns against the files
-- Lists every column in order with its type. The names and order must match the CSV headers.
SELECT TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Dim_Campaign', 'Dim_CustomerSegment', 'Dim_Date',
                     'Dim_Geography', 'Dim_Platform', 'Fact_Marketing')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 1.4.3 Count the columns in each table
-- A missing or extra column would show up here straight away.
SELECT TABLE_NAME, COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('Dim_Campaign', 'Dim_CustomerSegment', 'Dim_Date',
                     'Dim_Geography', 'Dim_Platform', 'Fact_Marketing')
GROUP BY TABLE_NAME
ORDER BY TABLE_NAME;

-- FINDING: Campaign 7, CustomerSegment 5, Date 7, Geography 5, Platform 5, Marketing 16. Same as the files.


-- ------------------------------------------------------------
-- 1.5 COUNT / UNION ALL
-- ------------------------------------------------------------

-- 1.5.1 Compare our row counts with the files
-- Actual should equal Expected on every line.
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

-- FINDING: All six match.
-- LESSON: The first time I built this, Dim_Geography had too many rows because its file was loaded twice.
--         This count caught it. That's why 1.2.1 now drops each table before building it.


-- ============================================================
-- PHASE 2: CLEAN THE DATA
-- ============================================================

-- ------------------------------------------------------------
-- 2.1 SELECT INTO / STAGING TABLES
-- ------------------------------------------------------------

-- 2.1.1 Make working copies
-- We clean the copies. The raw tables are never changed, so we can always go back.
DROP TABLE IF EXISTS Dim_Campaign_Staging;
SELECT * INTO Dim_Campaign_Staging FROM Dim_Campaign;

DROP TABLE IF EXISTS Dim_CustomerSegment_Staging;
SELECT * INTO Dim_CustomerSegment_Staging FROM Dim_CustomerSegment;

DROP TABLE IF EXISTS Dim_Date_Staging;
SELECT * INTO Dim_Date_Staging FROM Dim_Date;

DROP TABLE IF EXISTS Dim_Geography_Staging;
SELECT * INTO Dim_Geography_Staging FROM Dim_Geography;

DROP TABLE IF EXISTS Dim_Platform_Staging;
SELECT * INTO Dim_Platform_Staging FROM Dim_Platform;

DROP TABLE IF EXISTS Fact_Marketing_Staging;
SELECT * INTO Fact_Marketing_Staging FROM Fact_Marketing;
GO


-- 2.1.2 Check the copies
-- Raw and Copy should be the same on every line.
SELECT 'Dim_Campaign' AS Table_Name,
       (SELECT COUNT(*) FROM Dim_Campaign) AS Raw_Rows,
       (SELECT COUNT(*) FROM Dim_Campaign_Staging) AS Copy_Rows
UNION ALL
SELECT 'Dim_CustomerSegment', (SELECT COUNT(*) FROM Dim_CustomerSegment), (SELECT COUNT(*) FROM Dim_CustomerSegment_Staging)
UNION ALL
SELECT 'Dim_Date', (SELECT COUNT(*) FROM Dim_Date), (SELECT COUNT(*) FROM Dim_Date_Staging)
UNION ALL
SELECT 'Dim_Geography', (SELECT COUNT(*) FROM Dim_Geography), (SELECT COUNT(*) FROM Dim_Geography_Staging)
UNION ALL
SELECT 'Dim_Platform', (SELECT COUNT(*) FROM Dim_Platform), (SELECT COUNT(*) FROM Dim_Platform_Staging)
UNION ALL
SELECT 'Fact_Marketing', (SELECT COUNT(*) FROM Fact_Marketing), (SELECT COUNT(*) FROM Fact_Marketing_Staging);

-- FINDING: All six match.


-- ------------------------------------------------------------
-- 2.2 ROW_NUMBER / FIND DUPLICATES
-- ------------------------------------------------------------

-- 2.2.1 Number the copies of each ID
-- The first copy gets 1. A second copy would get 2, so anything above 1 is a duplicate.
WITH Duplicate_Check AS (
    SELECT Marketing_Performance_ID,
           ROW_NUMBER() OVER (
               PARTITION BY Marketing_Performance_ID
               ORDER BY Marketing_Performance_ID
           ) AS Row_Num
    FROM Fact_Marketing_Staging
)
SELECT *
FROM Duplicate_Check
WHERE Row_Num > 1;

-- 2.2.2 Count duplicate IDs in every table
-- All rows minus the different IDs = the extra copies.
SELECT 'Dim_Campaign' AS Table_Name, COUNT(*) - COUNT(DISTINCT Campaign_ID) AS Duplicate_IDs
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

-- FINDING: No duplicates in any table.


-- 2.2.3 Would the duplicates be exact copies or different records?
-- If one ID had two different names, it would be a mistake in the ID and not a copy. Never delete those.
SELECT Campaign_ID,
       COUNT(*) AS Total_Rows,
       COUNT(DISTINCT Campaign_Name) AS Different_Names,
       COUNT(DISTINCT Marketing_Channel) AS Different_Channels
FROM Dim_Campaign_Staging
GROUP BY Campaign_ID
HAVING COUNT(*) > 1;

-- FINDING: No rows back, so there's nothing to compare.


-- ------------------------------------------------------------
-- 2.3 DELETE / REMOVE DUPLICATES
-- ------------------------------------------------------------

-- 2.3.1 Delete extra copies
-- It removes 0 rows here because there are no duplicates. It stays in case a future file has some.
WITH Duplicate_Check AS (
    SELECT Marketing_Performance_ID,
           ROW_NUMBER() OVER (
               PARTITION BY Marketing_Performance_ID
               ORDER BY Marketing_Performance_ID
           ) AS Row_Num
    FROM Fact_Marketing_Staging
)
DELETE FROM Duplicate_Check
WHERE Row_Num > 1;


-- ------------------------------------------------------------
-- 2.4 REPLACE / TRIM / STANDARDISE TEXT
-- ------------------------------------------------------------

-- 2.4.1 Look for a hidden character
-- '31/12/2026' has 10 characters. LEN says 11, so something invisible is stuck on the end.
SELECT End_Date,
       LEN(End_Date) AS Number_Of_Characters,
       COUNT(*) AS Total_Rows
FROM Dim_Campaign_Staging
GROUP BY End_Date, LEN(End_Date);

-- FINDING: All 15 end dates have one extra character.
-- WHAT IT IS: CHAR(13), the invisible mark Windows puts at the end of each line in a file.
--             It sticks to the last column of a file, so every last column gets cleaned next.

-- 2.4.2 Remove it
-- TRIM only removes spaces, so REPLACE does this job.
UPDATE Dim_Campaign_Staging        SET End_Date            = REPLACE(End_Date, CHAR(13), '');
UPDATE Dim_CustomerSegment_Staging SET Segment_Source      = REPLACE(Segment_Source, CHAR(13), '');
UPDATE Dim_Date_Staging            SET Day_Name            = REPLACE(Day_Name, CHAR(13), '');
UPDATE Dim_Geography_Staging       SET Market_Group        = REPLACE(Market_Group, CHAR(13), '');
UPDATE Dim_Platform_Staging        SET Store               = REPLACE(Store, CHAR(13), '');
UPDATE Fact_Marketing_Staging      SET Ad_Spend_Provenance = REPLACE(Ad_Spend_Provenance, CHAR(13), '');

-- 2.4.3 Look at the different spellings
-- The square brackets make extra spaces visible.
SELECT '[' + Ad_Spend_Provenance + ']' AS Text_Value,
       COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging
GROUP BY '[' + Ad_Spend_Provenance + ']';

-- FINDING: One sentence is written five ways: different capitals, a dash, and extra spaces.
--          SQL Server usually shows 4 lines and not 5, because it treats capital and small letters as the same.

-- 2.4.4 Test the fix before using it
-- UPPER makes everything capitals and TRIM removes the spaces at both ends. Nothing is changed yet.
SELECT DISTINCT UPPER(TRIM(Ad_Spend_Provenance)) AS After_Upper_And_Trim
FROM Fact_Marketing_Staging;

-- FINDING: Five spellings become two. The dash is still different, so UPPER and TRIM alone aren't enough.

-- 2.4.5 Give it one spelling
-- All five mean the same thing, so they get one clean value.
UPDATE Fact_Marketing_Staging
SET Ad_Spend_Provenance = 'Scenario: incremental paid media (simulated)'
WHERE Ad_Spend_Provenance IS NOT NULL;

-- 2.4.6 Check the text that the reports use
-- DATALENGTH counts spaces at the end too. LEN ignores them. Every count should be 0.
SELECT 'Campaign' AS Table_Name, COUNT(*) AS Rows_With_Extra_Spaces
FROM Dim_Campaign_Staging
WHERE DATALENGTH(Campaign_Name) <> DATALENGTH(TRIM(Campaign_Name))
   OR DATALENGTH(Campaign_Type) <> DATALENGTH(TRIM(Campaign_Type))
   OR DATALENGTH(Marketing_Channel) <> DATALENGTH(TRIM(Marketing_Channel))
UNION ALL
SELECT 'Segment', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE DATALENGTH(Behaviour_Segment) <> DATALENGTH(TRIM(Behaviour_Segment))
   OR DATALENGTH(Gender) <> DATALENGTH(TRIM(Gender))
   OR DATALENGTH(Age_Group) <> DATALENGTH(TRIM(Age_Group))
UNION ALL
SELECT 'Geography', COUNT(*)
FROM Dim_Geography_Staging
WHERE DATALENGTH(City) <> DATALENGTH(TRIM(City))
   OR DATALENGTH(Region) <> DATALENGTH(TRIM(Region))
UNION ALL
SELECT 'Platform', COUNT(*)
FROM Dim_Platform_Staging
WHERE DATALENGTH(Platform_Name) <> DATALENGTH(TRIM(Platform_Name))
UNION ALL
SELECT 'Marketing', COUNT(*)
FROM Fact_Marketing_Staging
WHERE DATALENGTH(Ad_Spend_Provenance) <> DATALENGTH(TRIM(Ad_Spend_Provenance));

-- FINDING: All 0. The text is clean.


-- ------------------------------------------------------------
-- 2.5 CASE / FIND IMPOSSIBLE VALUES
-- ------------------------------------------------------------

-- THE RULES (decide what "right" looks like before looking for "wrong"):
-- 1. Every record has its own ID, and its five lookup IDs all exist.
-- 2. Views, clicks, installs, sign-ups and costs are 0 or more.
-- 3. Clicks can't be more than views, installs more than clicks, or sign-ups more than installs.
-- 4. A cost per click, install or sign-up is empty when there were none of them.

-- 2.5.1 Check the funnel makes sense
-- You can't have more clicks than views, more installs than clicks, or more sign-ups than installs.
SELECT
    SUM(CASE WHEN Impressions < 0 OR Clicks < 0 OR Installs < 0
               OR Attributed_Registrations < 0 OR Waitlist_Signups < 0
             THEN 1 ELSE 0 END) AS Negative_Values,
    SUM(CASE WHEN Clicks > Impressions THEN 1 ELSE 0 END) AS More_Clicks_Than_Views,
    SUM(CASE WHEN Installs > Clicks THEN 1 ELSE 0 END) AS More_Installs_Than_Clicks,
    SUM(CASE WHEN Attributed_Registrations > Installs THEN 1 ELSE 0 END) AS More_Signups_Than_Installs
FROM Fact_Marketing_Staging;

-- 2.5.2 Show the bad rows
-- A count says how many. This shows which ones, so you can look at each one.
SELECT Marketing_Performance_ID, Impressions, Clicks, Installs, Attributed_Registrations
FROM Fact_Marketing_Staging
WHERE Clicks > Impressions
   OR Installs > Clicks
   OR Attributed_Registrations > Installs;

-- FINDING: All 0, so nothing is changed. Never "fix" a number without proof that it's wrong.


-- ------------------------------------------------------------
-- 2.6 TRY_CAST / TRY_CONVERT / FIX DATA TYPES
-- ------------------------------------------------------------

-- 2.6.1 Count the costs that can't become numbers
-- TRY_CAST tries to change the type. If it can't, it gives NULL instead of stopping the query.
SELECT
    SUM(CASE WHEN Ad_Spend IS NOT NULL
              AND TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_Ad_Spend,
    SUM(CASE WHEN Cost_Per_Click IS NOT NULL
              AND TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPC,
    SUM(CASE WHEN Cost_Per_Install IS NOT NULL
              AND TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPI,
    SUM(CASE WHEN Cost_Per_Acquisition IS NOT NULL
              AND TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPA
FROM Fact_Marketing_Staging;

-- FINDING: 6,000 ad spend, 5,615 cost per click, 2,655 cost per install and 2,215 cost per sign-up values fail.

-- 2.6.2 Look at the ones that fail
-- See the problem before fixing it.
SELECT DISTINCT TOP 5 Ad_Spend
FROM Fact_Marketing_Staging
WHERE Ad_Spend IS NOT NULL
  AND TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL;

SELECT DISTINCT TOP 5 Cost_Per_Click
FROM Fact_Marketing_Staging
WHERE Cost_Per_Click IS NOT NULL
  AND TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL;

SELECT DISTINCT TOP 5 Cost_Per_Install
FROM Fact_Marketing_Staging
WHERE Cost_Per_Install IS NOT NULL
  AND TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL;

SELECT DISTINCT TOP 5 Cost_Per_Acquisition
FROM Fact_Marketing_Staging
WHERE Cost_Per_Acquisition IS NOT NULL
  AND TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL;

-- FINDING: They have '$' or 'AUD' next to the number, before it or after it.

-- 2.6.3 Remove '$' and 'AUD'
-- Everything is already in Australian dollars, so only the symbols go. The amounts don't change.
UPDATE Fact_Marketing_Staging
SET Ad_Spend             = TRIM(REPLACE(REPLACE(Ad_Spend, '$', ''), 'AUD', '')),
    Cost_Per_Click       = TRIM(REPLACE(REPLACE(Cost_Per_Click, '$', ''), 'AUD', '')),
    Cost_Per_Install     = TRIM(REPLACE(REPLACE(Cost_Per_Install, '$', ''), 'AUD', '')),
    Cost_Per_Acquisition = TRIM(REPLACE(REPLACE(Cost_Per_Acquisition, '$', ''), 'AUD', ''));

-- 2.6.4 Check again
-- Only go on if all four are 0.
SELECT
    SUM(CASE WHEN Ad_Spend IS NOT NULL
              AND TRY_CAST(Ad_Spend AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_Ad_Spend,
    SUM(CASE WHEN Cost_Per_Click IS NOT NULL
              AND TRY_CAST(Cost_Per_Click AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPC,
    SUM(CASE WHEN Cost_Per_Install IS NOT NULL
              AND TRY_CAST(Cost_Per_Install AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPI,
    SUM(CASE WHEN Cost_Per_Acquisition IS NOT NULL
              AND TRY_CAST(Cost_Per_Acquisition AS DECIMAL(18,4)) IS NULL THEN 1 ELSE 0 END) AS Failed_CPA
FROM Fact_Marketing_Staging;

-- FINDING: All 0. Every cost can now become a number.

-- 2.6.5 Turn the costs into real numbers
-- DECIMAL keeps exact cents. This is safe because the check above came back as 0.
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Ad_Spend DECIMAL(18,4) NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Cost_Per_Click DECIMAL(18,4) NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Cost_Per_Install DECIMAL(18,4) NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Cost_Per_Acquisition DECIMAL(18,4) NULL;
GO

-- 2.6.6 Count the dates that can't be read
-- 103 means day/month/year, the Australian order. TRY_CONVERT gives NULL for a bad date instead of stopping.
SELECT 'Start_Date' AS Date_Column, COUNT(*) AS Failed_Dates
FROM Dim_Campaign_Staging
WHERE Start_Date IS NOT NULL AND TRY_CONVERT(DATE, Start_Date, 103) IS NULL
UNION ALL
SELECT 'End_Date', COUNT(*)
FROM Dim_Campaign_Staging
WHERE End_Date IS NOT NULL AND TRY_CONVERT(DATE, End_Date, 103) IS NULL
UNION ALL
SELECT 'Full_Date', COUNT(*)
FROM Dim_Date_Staging
WHERE Full_Date IS NOT NULL AND TRY_CONVERT(DATE, Full_Date, 103) IS NULL;

-- FINDING: All 0. Before 2.4.2 removed the hidden character, all 15 end dates failed this check.

-- 2.6.7 Turn them into real dates
-- First rewrite them as year-month-day (style 23), which SQL Server can't mix up. Then change the type.
UPDATE Dim_Campaign_Staging
SET Start_Date = CONVERT(VARCHAR(10), TRY_CONVERT(DATE, Start_Date, 103), 23),
    End_Date   = CONVERT(VARCHAR(10), TRY_CONVERT(DATE, End_Date, 103), 23);

UPDATE Dim_Date_Staging
SET Full_Date = CONVERT(VARCHAR(10), TRY_CONVERT(DATE, Full_Date, 103), 23);

ALTER TABLE Dim_Campaign_Staging ALTER COLUMN Start_Date DATE NULL;
ALTER TABLE Dim_Campaign_Staging ALTER COLUMN End_Date DATE NULL;
ALTER TABLE Dim_Date_Staging ALTER COLUMN Full_Date DATE NULL;
GO

-- 2.6.8 Check the IDs before changing them
-- An ID like '007' would become 7 as a number. Every count should be 0.
SELECT
    SUM(CASE WHEN Marketing_Performance_ID LIKE '0%' THEN 1 ELSE 0 END) AS Record_Zeros,
    SUM(CASE WHEN Date_ID LIKE '0%' THEN 1 ELSE 0 END) AS Date_Zeros,
    SUM(CASE WHEN Campaign_ID LIKE '0%' THEN 1 ELSE 0 END) AS Campaign_Zeros,
    SUM(CASE WHEN Country_ID LIKE '0%' THEN 1 ELSE 0 END) AS City_Zeros,
    SUM(CASE WHEN Platform_ID LIKE '0%' THEN 1 ELSE 0 END) AS Platform_Zeros,
    SUM(CASE WHEN CustomerSegment_ID LIKE '0%' THEN 1 ELSE 0 END) AS Segment_Zeros
FROM Fact_Marketing_Staging;

-- FINDING: All 0, so nothing is lost by turning them into numbers.

-- 2.6.9 Check that every ID can become a number
-- Tests all 11 ID columns before anything is changed. Every count should be 0.
SELECT 'Dim_Campaign' AS Table_Name, 'Campaign_ID' AS ID_Column, COUNT(*) AS Failed_IDs
FROM Dim_Campaign_Staging
WHERE Campaign_ID IS NOT NULL AND TRY_CAST(Campaign_ID AS INT) IS NULL
UNION ALL
SELECT 'Dim_CustomerSegment', 'CustomerSegment_ID', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE CustomerSegment_ID IS NOT NULL AND TRY_CAST(CustomerSegment_ID AS INT) IS NULL
UNION ALL
SELECT 'Dim_Date', 'Date_ID', COUNT(*)
FROM Dim_Date_Staging
WHERE Date_ID IS NOT NULL AND TRY_CAST(Date_ID AS INT) IS NULL
UNION ALL
SELECT 'Dim_Geography', 'Country_ID', COUNT(*)
FROM Dim_Geography_Staging
WHERE Country_ID IS NOT NULL AND TRY_CAST(Country_ID AS INT) IS NULL
UNION ALL
SELECT 'Dim_Platform', 'Platform_ID', COUNT(*)
FROM Dim_Platform_Staging
WHERE Platform_ID IS NOT NULL AND TRY_CAST(Platform_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'Marketing_Performance_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Marketing_Performance_ID IS NOT NULL AND TRY_CAST(Marketing_Performance_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'Date_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Date_ID IS NOT NULL AND TRY_CAST(Date_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'Campaign_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Campaign_ID IS NOT NULL AND TRY_CAST(Campaign_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'Country_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Country_ID IS NOT NULL AND TRY_CAST(Country_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'Platform_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE Platform_ID IS NOT NULL AND TRY_CAST(Platform_ID AS INT) IS NULL
UNION ALL
SELECT 'Fact_Marketing', 'CustomerSegment_ID', COUNT(*)
FROM Fact_Marketing_Staging
WHERE CustomerSegment_ID IS NOT NULL AND TRY_CAST(CustomerSegment_ID AS INT) IS NULL;

-- FINDING: All 11 are 0.

-- 2.6.10 Turn the IDs into whole numbers
-- Both sides of a join should have the same type.
ALTER TABLE Dim_Campaign_Staging ALTER COLUMN Campaign_ID INT NULL;
ALTER TABLE Dim_CustomerSegment_Staging ALTER COLUMN CustomerSegment_ID INT NULL;
ALTER TABLE Dim_Date_Staging ALTER COLUMN Date_ID INT NULL;
ALTER TABLE Dim_Geography_Staging ALTER COLUMN Country_ID INT NULL;
ALTER TABLE Dim_Platform_Staging ALTER COLUMN Platform_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Marketing_Performance_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Date_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Campaign_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Country_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN Platform_ID INT NULL;
ALTER TABLE Fact_Marketing_Staging ALTER COLUMN CustomerSegment_ID INT NULL;
GO

-- 2.6.11 Check every type in one list
-- Should_Be is what we wanted. Data_Type is what SQL Server saved. All 18 changed columns should say PASS.
WITH Type_Check AS (
    SELECT
        TABLE_NAME,
        COLUMN_NAME,
        DATA_TYPE,
        CASE
            WHEN COLUMN_NAME IN ('Ad_Spend', 'Cost_Per_Click', 'Cost_Per_Install', 'Cost_Per_Acquisition') THEN 'decimal'
            WHEN COLUMN_NAME IN ('Start_Date', 'End_Date', 'Full_Date') THEN 'date'
            WHEN COLUMN_NAME IN ('Marketing_Performance_ID', 'Date_ID', 'Campaign_ID', 'Country_ID',
                                 'Platform_ID', 'CustomerSegment_ID') THEN 'int'
        END AS Should_Be
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME IN ('Dim_Campaign_Staging', 'Dim_CustomerSegment_Staging', 'Dim_Date_Staging',
                         'Dim_Geography_Staging', 'Dim_Platform_Staging', 'Fact_Marketing_Staging')
)
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    Should_Be,
    CASE
        WHEN Should_Be IS NULL THEN 'Not Changed'
        WHEN DATA_TYPE = Should_Be THEN 'PASS'
        ELSE 'FAIL'
    END AS Result
FROM Type_Check
ORDER BY Result, TABLE_NAME, COLUMN_NAME;

-- 2.6.12 Use the new dates
-- DATEDIFF counts the days between two dates, so we can see how long each campaign ran.
SELECT Campaign_Name,
       Start_Date,
       End_Date,
       DATEDIFF(day, Start_Date, End_Date) + 1 AS Days_Running
FROM Dim_Campaign_Staging
ORDER BY Days_Running DESC;

-- FINDING: Five campaigns run all year. The shortest one runs 91 days.

-- 2.6.13 Look for negative costs
-- This couldn't be checked properly while the costs were still text.
SELECT
    SUM(CASE WHEN Ad_Spend < 0 THEN 1 ELSE 0 END) AS Negative_Ad_Spend,
    SUM(CASE WHEN Cost_Per_Click < 0 THEN 1 ELSE 0 END) AS Negative_CPC,
    SUM(CASE WHEN Cost_Per_Install < 0 THEN 1 ELSE 0 END) AS Negative_CPI,
    SUM(CASE WHEN Cost_Per_Acquisition < 0 THEN 1 ELSE 0 END) AS Negative_CPA
FROM Fact_Marketing_Staging;

-- FINDING: All 0.


-- ------------------------------------------------------------
-- 2.7 IS NULL / MISSING VALUES
-- ------------------------------------------------------------

-- 2.7.1 Count the missing values
-- COUNT(*) counts every row. COUNT(column) skips NULLs. The difference is what's missing.
SELECT
    COUNT(*) - COUNT(Marketing_Performance_ID) AS Missing_Record_ID,
    COUNT(*) - COUNT(Date_ID)                  AS Missing_Date,
    COUNT(*) - COUNT(Campaign_ID)              AS Missing_Campaign,
    COUNT(*) - COUNT(Country_ID)               AS Missing_City,
    COUNT(*) - COUNT(Platform_ID)              AS Missing_Platform,
    COUNT(*) - COUNT(CustomerSegment_ID)       AS Missing_Segment,
    COUNT(*) - COUNT(Impressions)              AS Missing_Impressions,
    COUNT(*) - COUNT(Clicks)                   AS Missing_Clicks,
    COUNT(*) - COUNT(Installs)                 AS Missing_Installs,
    COUNT(*) - COUNT(Attributed_Registrations) AS Missing_Registrations,
    COUNT(*) - COUNT(Waitlist_Signups)         AS Missing_Waitlist,
    COUNT(*) - COUNT(Ad_Spend)                 AS Missing_Ad_Spend,
    COUNT(*) - COUNT(Ad_Spend_Provenance)      AS Missing_Provenance,
    COUNT(*) - COUNT(Cost_Per_Click)           AS Missing_CPC,
    COUNT(*) - COUNT(Cost_Per_Install)         AS Missing_CPI,
    COUNT(*) - COUNT(Cost_Per_Acquisition)     AS Missing_CPA
FROM Fact_Marketing_Staging;

-- FINDING: Only the three cost columns have gaps: 604 cost per click, 5,489 cost per install, 6,343 cost per sign-up.

-- 2.7.2 Find out why the costs are missing
-- If there were no clicks, there's no cost per click. That's correct, not an error.
SELECT
    SUM(CASE WHEN Cost_Per_Click IS NULL AND Clicks = 0 THEN 1 ELSE 0 END)   AS CPC_Missing_No_Clicks,
    SUM(CASE WHEN Cost_Per_Click IS NULL AND Clicks > 0 THEN 1 ELSE 0 END)   AS CPC_Missing_Problem,
    SUM(CASE WHEN Cost_Per_Install IS NULL AND Installs = 0 THEN 1 ELSE 0 END) AS CPI_Missing_No_Installs,
    SUM(CASE WHEN Cost_Per_Install IS NULL AND Installs > 0 THEN 1 ELSE 0 END) AS CPI_Missing_Problem,
    SUM(CASE WHEN Cost_Per_Acquisition IS NULL AND Attributed_Registrations = 0 THEN 1 ELSE 0 END) AS CPA_Missing_No_Signups,
    SUM(CASE WHEN Cost_Per_Acquisition IS NULL AND Attributed_Registrations > 0 THEN 1 ELSE 0 END) AS CPA_Missing_Problem
FROM Fact_Marketing_Staging;

-- FINDING: The three Problem columns are 0. Every missing cost has a good reason, so they stay NULL.

-- 2.7.3 Count missing values in the five lookup tables
-- One count for each table. Every count should be 0.
SELECT 'Dim_Campaign' AS Table_Name, COUNT(*) AS Rows_With_Missing
FROM Dim_Campaign_Staging
WHERE Campaign_ID IS NULL
   OR Campaign_Name IS NULL
   OR Campaign_Type IS NULL
   OR Marketing_Channel IS NULL
   OR Scenario_ID IS NULL
   OR Start_Date IS NULL
   OR End_Date IS NULL
UNION ALL
SELECT 'Dim_CustomerSegment', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE CustomerSegment_ID IS NULL
   OR Behaviour_Segment IS NULL
   OR Gender IS NULL
   OR Age_Group IS NULL
   OR Segment_Source IS NULL
UNION ALL
SELECT 'Dim_Date', COUNT(*)
FROM Dim_Date_Staging
WHERE Date_ID IS NULL
   OR Full_Date IS NULL
   OR Year IS NULL
   OR Quarter IS NULL
   OR Month IS NULL
   OR Day IS NULL
   OR Day_Name IS NULL
UNION ALL
SELECT 'Dim_Geography', COUNT(*)
FROM Dim_Geography_Staging
WHERE Country_ID IS NULL
   OR Country IS NULL
   OR Region IS NULL
   OR City IS NULL
   OR Market_Group IS NULL
UNION ALL
SELECT 'Dim_Platform', COUNT(*)
FROM Dim_Platform_Staging
WHERE Platform_ID IS NULL
   OR Platform_Name IS NULL
   OR Device_Type IS NULL
   OR OS_Family IS NULL
   OR Store IS NULL;

-- FINDING: All 0.

-- 2.7.4 Look for blank text
-- An empty box isn't NULL, so it needs its own check. Every count should be 0.
SELECT 'Campaign' AS Table_Name, COUNT(*) AS Blank_Rows
FROM Dim_Campaign_Staging
WHERE TRIM(Campaign_Name) = '' OR TRIM(Campaign_Type) = '' OR TRIM(Marketing_Channel) = ''
UNION ALL
SELECT 'Segment', COUNT(*)
FROM Dim_CustomerSegment_Staging
WHERE TRIM(Behaviour_Segment) = '' OR TRIM(Gender) = '' OR TRIM(Age_Group) = ''
UNION ALL
SELECT 'Geography', COUNT(*)
FROM Dim_Geography_Staging
WHERE TRIM(City) = '' OR TRIM(Region) = ''
UNION ALL
SELECT 'Platform', COUNT(*)
FROM Dim_Platform_Staging
WHERE TRIM(Platform_Name) = '';


-- ------------------------------------------------------------
-- 2.8 DISTINCT / CHECK THE CATEGORIES
-- ------------------------------------------------------------

-- 2.8.1 List every category
-- Look for the same thing spelled two ways.
SELECT DISTINCT Marketing_Channel, Campaign_Type FROM Dim_Campaign_Staging ORDER BY Marketing_Channel;
SELECT DISTINCT Behaviour_Segment FROM Dim_CustomerSegment_Staging ORDER BY Behaviour_Segment;
SELECT DISTINCT Gender FROM Dim_CustomerSegment_Staging ORDER BY Gender;
SELECT DISTINCT Age_Group FROM Dim_CustomerSegment_Staging ORDER BY Age_Group;
SELECT DISTINCT City, Region FROM Dim_Geography_Staging ORDER BY City;
SELECT DISTINCT Platform_Name, Store FROM Dim_Platform_Staging ORDER BY Platform_Name;

-- FINDING: 4 channels, 6 audiences, 5 cities, 2 phones. No double spellings.


-- ------------------------------------------------------------
-- 2.9 LEFT JOIN / FINAL CLEANING CHECK
-- ------------------------------------------------------------

-- 2.9.1 Look for IDs that match nothing
-- A LEFT JOIN keeps every marketing row. If the other side is NULL, that ID has no match.
SELECT
    SUM(CASE WHEN d.Date_ID IS NULL THEN 1 ELSE 0 END)            AS Unmatched_Dates,
    SUM(CASE WHEN c.Campaign_ID IS NULL THEN 1 ELSE 0 END)        AS Unmatched_Campaigns,
    SUM(CASE WHEN g.Country_ID IS NULL THEN 1 ELSE 0 END)         AS Unmatched_Cities,
    SUM(CASE WHEN p.Platform_ID IS NULL THEN 1 ELSE 0 END)        AS Unmatched_Platforms,
    SUM(CASE WHEN s.CustomerSegment_ID IS NULL THEN 1 ELSE 0 END) AS Unmatched_Segments
FROM Fact_Marketing_Staging AS f
LEFT JOIN Dim_Date_Staging AS d            ON f.Date_ID = d.Date_ID
LEFT JOIN Dim_Campaign_Staging AS c        ON f.Campaign_ID = c.Campaign_ID
LEFT JOIN Dim_Geography_Staging AS g       ON f.Country_ID = g.Country_ID
LEFT JOIN Dim_Platform_Staging AS p        ON f.Platform_ID = p.Platform_ID
LEFT JOIN Dim_CustomerSegment_Staging AS s ON f.CustomerSegment_ID = s.CustomerSegment_ID;

-- FINDING: All 0. Every marketing row can be joined safely.

-- PHASE 2 SUMMARY
-- Fixed:   a hidden character at the end of the lines, '$' and 'AUD' in four cost columns,
--          five spellings of one sentence, 3 date columns and 11 ID columns stored as text.
-- Checked: duplicates, impossible values, missing values, blanks and broken links. None needed fixing.


-- ============================================================
-- PHASE 3: EXPLORE THE DATA
-- ============================================================

-- ------------------------------------------------------------
-- 3.1 COUNT / HOW MUCH ACTIVITY
-- ------------------------------------------------------------

-- 3.1.1 Count the rows that did something
-- Shows how many records had a view, a click, an install and a sign-up.
SELECT
    COUNT(*) AS All_Rows,
    SUM(CASE WHEN Impressions > 0 THEN 1 ELSE 0 END) AS Rows_With_Views,
    SUM(CASE WHEN Clicks > 0 THEN 1 ELSE 0 END) AS Rows_With_Clicks,
    SUM(CASE WHEN Installs > 0 THEN 1 ELSE 0 END) AS Rows_With_Installs,
    SUM(CASE WHEN Attributed_Registrations > 0 THEN 1 ELSE 0 END) AS Rows_With_Signups
FROM Fact_Marketing_Staging;

-- FINDING: Fewer than half the rows (4,511) brought an install, and 3,657 brought a sign-up.


-- ------------------------------------------------------------
-- 3.2 GROUP BY / WHAT'S IN EACH CATEGORY
-- ------------------------------------------------------------

-- 3.2.1 Count campaigns by channel and type
-- Shows where the campaigns sit.
SELECT Marketing_Channel, Campaign_Type, COUNT(*) AS Total_Campaigns
FROM Dim_Campaign_Staging
GROUP BY Marketing_Channel, Campaign_Type
ORDER BY Marketing_Channel, Campaign_Type;

-- FINDING: Paid Social has 7 campaigns, Paid Search 4, Paid Video 2 and Creator Partnerships 2.


-- ------------------------------------------------------------
-- 3.3 MIN / MAX / RANGES
-- ------------------------------------------------------------

-- 3.3.1 First and last day
-- Uses the marketing rows, so it only shows days that had activity.
SELECT MIN(d.Full_Date) AS First_Day, MAX(d.Full_Date) AS Last_Day
FROM Fact_Marketing_Staging AS f
JOIN Dim_Date_Staging AS d ON f.Date_ID = d.Date_ID;

-- 3.3.2 Smallest and biggest values in one row
-- A quick way to spot a number that looks wrong.
SELECT
    MIN(Impressions) AS Min_Views,     MAX(Impressions) AS Max_Views,
    MIN(Clicks) AS Min_Clicks,         MAX(Clicks) AS Max_Clicks,
    MIN(Installs) AS Min_Installs,     MAX(Installs) AS Max_Installs,
    MIN(Attributed_Registrations) AS Min_Signups, MAX(Attributed_Registrations) AS Max_Signups,
    MIN(Ad_Spend) AS Min_Spend,        MAX(Ad_Spend) AS Max_Spend,
    MIN(Cost_Per_Click) AS Min_CPC,    MAX(Cost_Per_Click) AS Max_CPC,
    MIN(Cost_Per_Install) AS Min_CPI,  MAX(Cost_Per_Install) AS Max_CPI,
    MIN(Cost_Per_Acquisition) AS Min_CPA, MAX(Cost_Per_Acquisition) AS Max_CPA
FROM Fact_Marketing_Staging;

-- FINDING: One row spends between A$0.57 and A$27.29. Nothing is negative or silly.

-- 3.3.3 Look at the most expensive clicks
-- Checks whether the biggest costs are real or a mistake.
SELECT TOP 10
    f.Marketing_Performance_ID, c.Campaign_Name, f.Clicks, f.Ad_Spend, f.Cost_Per_Click
FROM Fact_Marketing_Staging AS f
JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
ORDER BY f.Cost_Per_Click DESC;

-- FINDING: They're real. Each of these rows got only 1 click, so that one click carries the whole cost.
--          8 of the 10 are the same campaign: YouTube Gameplay Explainer.


-- ------------------------------------------------------------
-- 3.4 SUM / AVG / TOTALS
-- ------------------------------------------------------------

-- 3.4.1 The big totals
-- Every later report must add up to these numbers.
SELECT
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Attributed_Registrations) AS Total_Registrations,
    SUM(Waitlist_Signups) AS Total_Waitlist_Signups,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
FROM Fact_Marketing_Staging;

-- FINDING: 2,085,345 views, 46,786 clicks, 7,887 installs, 5,652 sign-ups, 479 waitlist sign-ups, A$33,450 spent.

-- 3.4.2 The average row
-- CAST keeps the decimals. AVG of whole numbers would cut them off.
SELECT
    ROUND(AVG(CAST(Impressions AS DECIMAL(18,2))), 2) AS Avg_Impressions,
    ROUND(AVG(CAST(Clicks AS DECIMAL(18,2))), 2) AS Avg_Clicks,
    ROUND(AVG(CAST(Installs AS DECIMAL(18,2))), 2) AS Avg_Installs,
    ROUND(AVG(CAST(Attributed_Registrations AS DECIMAL(18,2))), 2) AS Avg_Registrations,
    ROUND(AVG(CAST(Waitlist_Signups AS DECIMAL(18,2))), 2) AS Avg_Waitlist_Signups,
    ROUND(AVG(Ad_Spend), 2) AS Avg_Ad_Spend
FROM Fact_Marketing_Staging;

-- FINDING: An average row has 209 views, 4.7 clicks, 0.8 installs, 0.6 sign-ups and costs A$3.35.


-- ------------------------------------------------------------
-- 3.5 JOIN + GROUP BY / INSTALLS BY CAMPAIGN
-- ------------------------------------------------------------

-- 3.5.1 Add up each campaign and show its share
-- The small query in brackets is a subquery. It gets the grand total to divide by.
SELECT
    c.Campaign_ID,
    c.Campaign_Name,
    c.Marketing_Channel,
    SUM(f.Installs) AS Total_Installs,
    ROUND(100.0 * SUM(f.Installs)
          / (SELECT SUM(Installs) FROM Fact_Marketing_Staging), 2) AS Install_Share_Percent
FROM Fact_Marketing_Staging AS f
JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
GROUP BY c.Campaign_ID, c.Campaign_Name, c.Marketing_Channel
ORDER BY Total_Installs DESC;

-- FINDING: Google Game Search brings 1,660 installs, 21% of everything. The top four bring 55%.


-- ------------------------------------------------------------
-- 3.6 HAVING / FILTER THE GROUPS
-- ------------------------------------------------------------

-- 3.6.1 Campaigns with at least 500 installs
-- WHERE filters rows before adding up. HAVING filters groups after adding up.
SELECT c.Campaign_Name, SUM(f.Installs) AS Total_Installs
FROM Fact_Marketing_Staging AS f
JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
GROUP BY c.Campaign_Name
HAVING SUM(f.Installs) >= 500
ORDER BY Total_Installs DESC;

-- FINDING: 7 of the 15 campaigns reach 500 installs. The 500 line is my own choice, not a company target.

-- 3.6.2 Label every campaign instead of hiding the small ones
-- HAVING removes the campaigns below 500. CASE keeps all 15 and gives each one a label.
SELECT c.Campaign_Name,
       SUM(f.Installs) AS Total_Installs,
       CASE WHEN SUM(f.Installs) >= 500 THEN 'Meets Benchmark' ELSE 'Below Benchmark' END AS Benchmark
FROM Fact_Marketing_Staging AS f
JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
GROUP BY c.Campaign_Name
ORDER BY Total_Installs DESC;

-- FINDING: 7 meet it and 8 don't.

-- 3.6.3 Campaigns with clicks but no installs
-- People clicked but nobody installed, so the money needs a second look.
SELECT c.Campaign_Name, c.Campaign_Type,
       SUM(f.Clicks) AS Total_Clicks,
       SUM(f.Installs) AS Total_Installs,
       SUM(f.Waitlist_Signups) AS Total_Waitlist_Signups,
       ROUND(SUM(f.Ad_Spend), 2) AS Total_Ad_Spend
FROM Fact_Marketing_Staging AS f
JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
GROUP BY c.Campaign_Name, c.Campaign_Type
HAVING SUM(f.Clicks) > 0 AND SUM(f.Installs) = 0;

-- FINDING: Only one: Championship Interest List, A$310.64 and 407 clicks.
--          It's a waitlist campaign. Its job was the 166 waitlist sign-ups, not installs, so it isn't a failure.


-- ------------------------------------------------------------
-- 3.7 TOP / RANK / BEST AND WORST
-- ------------------------------------------------------------

-- 3.7.1 Top 3 and bottom 3 campaigns
-- Two rankings side by side: one from the top, one from the bottom.
WITH Campaign_Installs AS (
    SELECT c.Campaign_Name, SUM(f.Installs) AS Total_Installs
    FROM Fact_Marketing_Staging AS f
    JOIN Dim_Campaign_Staging AS c ON f.Campaign_ID = c.Campaign_ID
    GROUP BY c.Campaign_Name
),
Ranked AS (
    SELECT Campaign_Name, Total_Installs,
           RANK() OVER (ORDER BY Total_Installs DESC) AS Rank_From_Top,
           RANK() OVER (ORDER BY Total_Installs ASC) AS Rank_From_Bottom
    FROM Campaign_Installs
)
SELECT *
FROM Ranked
WHERE Rank_From_Top <= 3 OR Rank_From_Bottom <= 3
ORDER BY Total_Installs DESC;

-- FINDING: Best: Google Game Search, Meta App Install, Google Visitor Retarget.
--          Lowest: YouTube Gameplay Explainer, Perth Creator Collab, Championship Interest List.

-- 3.7.2 Check for ties
-- Two campaigns with the same total would share a rank. No rows back means no ties.
SELECT Total_Installs, COUNT(*) AS Campaigns_With_This_Total
FROM (
    SELECT Campaign_ID, SUM(Installs) AS Total_Installs
    FROM Fact_Marketing_Staging
    GROUP BY Campaign_ID
) AS Campaign_Installs
GROUP BY Total_Installs
HAVING COUNT(*) > 1;

-- FINDING: No ties.


-- ============================================================
-- PHASE 4: JOIN EVERYTHING INTO ONE TABLE AND BUILD THE KPIs
-- ============================================================

-- ------------------------------------------------------------
-- 4.1 INNER JOIN / ADD CAMPAIGN NAMES
-- ------------------------------------------------------------

-- 4.1.1 Bring in the campaign name
-- The marketing table only has a campaign number. The join looks up its name.
SELECT TOP 10
    f.Marketing_Performance_ID,
    f.Campaign_ID,
    c.Campaign_Name,
    c.Marketing_Channel,
    f.Installs
FROM Fact_Marketing_Staging AS f
INNER JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID
ORDER BY f.Marketing_Performance_ID;

-- 4.1.2 Check that the join didn't lose or copy rows
-- An INNER JOIN drops rows with no match, so count again after joining.
SELECT COUNT(*) AS Rows_After_Join,
       COUNT(DISTINCT f.Marketing_Performance_ID) AS Different_Records
FROM Fact_Marketing_Staging AS f
INNER JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID;

-- FINDING: 10,000 and 10,000. Nothing was lost and nothing was copied.


-- ------------------------------------------------------------
-- 4.2 LEFT JOIN / KEEP EVERY ROW
-- ------------------------------------------------------------

-- 4.2.1 Label the rows that match and the rows that don't
-- A LEFT JOIN keeps rows with no match and puts NULL in the campaign columns.
SELECT
    CASE
        WHEN c.Campaign_ID IS NULL THEN 'Missing Campaign'
        ELSE 'Matched Campaign'
    END AS Match_Status,
    COUNT(*) AS Total_Rows
FROM Fact_Marketing_Staging AS f
LEFT JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID
GROUP BY
    CASE
        WHEN c.Campaign_ID IS NULL THEN 'Missing Campaign'
        ELSE 'Matched Campaign'
    END;

-- FINDING: All 10,000 rows are matched, so INNER JOIN is safe from here on.

-- 4.2.2 Look the other way: is there anything that was never used?
-- Now the lookup table is on the left. A NULL means no marketing row ever used it.
SELECT s.CustomerSegment_ID, s.Behaviour_Segment, s.Gender, s.Age_Group
FROM Dim_CustomerSegment_Staging AS s
LEFT JOIN Fact_Marketing_Staging AS f
    ON s.CustomerSegment_ID = f.CustomerSegment_ID
WHERE f.CustomerSegment_ID IS NULL;

-- FINDING: One audience group was never used: number 49 (Hardcore, Undisclosed, 45+).
--          That's why the segment view in 7.2.6 has 60 rows and not 61.


-- ------------------------------------------------------------
-- 4.3 MULTIPLE JOINS / ONE CLEAN TABLE
-- ------------------------------------------------------------

-- 4.3.1 Build the clean table
-- Joins the marketing rows to all five lookup tables once, so we never repeat these joins again.
DROP TABLE IF EXISTS Marketing_Clean;

SELECT
    f.Marketing_Performance_ID,
    d.Full_Date,
    d.Year,
    d.Quarter,
    d.Month,
    d.Day_Name,
    c.Campaign_ID,
    c.Campaign_Name,
    c.Campaign_Type,
    c.Marketing_Channel,
    g.Country_ID,
    g.City,
    g.Region,
    p.Platform_ID,
    p.Platform_Name,
    s.CustomerSegment_ID,
    s.Behaviour_Segment,
    s.Gender,
    s.Age_Group,
    f.Impressions,
    f.Clicks,
    f.Installs,
    f.Attributed_Registrations AS Registrations,
    f.Waitlist_Signups,
    f.Ad_Spend,
    f.Cost_Per_Click,
    f.Cost_Per_Install,
    f.Cost_Per_Acquisition
INTO Marketing_Clean
FROM Fact_Marketing_Staging AS f
INNER JOIN Dim_Date_Staging AS d
    ON f.Date_ID = d.Date_ID
INNER JOIN Dim_Campaign_Staging AS c
    ON f.Campaign_ID = c.Campaign_ID
INNER JOIN Dim_Geography_Staging AS g
    ON f.Country_ID = g.Country_ID
INNER JOIN Dim_Platform_Staging AS p
    ON f.Platform_ID = p.Platform_ID
INNER JOIN Dim_CustomerSegment_Staging AS s
    ON f.CustomerSegment_ID = s.CustomerSegment_ID;
GO

-- 4.3.2 Look at it
-- One row should now read like a sentence: when, which ad, where, which phone, who, and what happened.
SELECT TOP 10 *
FROM Marketing_Clean
ORDER BY Marketing_Performance_ID;

-- 4.3.3 Check it against the staging table
-- Both lines must be the same. If the joins copied rows, the totals would be too big.
SELECT 'Before joins' AS Which_Table,
       COUNT(*) AS Total_Rows,
       COUNT(DISTINCT Marketing_Performance_ID) AS Different_Records,
       SUM(Impressions) AS Total_Impressions,
       SUM(Clicks) AS Total_Clicks,
       SUM(Installs) AS Total_Installs,
       SUM(Attributed_Registrations) AS Total_Registrations,
       ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
FROM Fact_Marketing_Staging
UNION ALL
SELECT 'After joins',
       COUNT(*),
       COUNT(DISTINCT Marketing_Performance_ID),
       SUM(Impressions),
       SUM(Clicks),
       SUM(Installs),
       SUM(Registrations),
       ROUND(SUM(Ad_Spend), 2)
FROM Marketing_Clean;

-- FINDING: Both lines match: 10,000 rows and 10,000 different records, so all five joins kept every row exactly once.


-- ------------------------------------------------------------
-- 4.4 UNION / UNION ALL
-- ------------------------------------------------------------

-- 4.4.1 Stack iOS and Android, keeping every row
-- UNION ALL puts one result under the other and removes nothing.
WITH Both_Platforms AS (
    SELECT Campaign_Name, Installs, Platform_Name
    FROM Marketing_Clean
    WHERE Platform_Name = 'iOS'
    UNION ALL
    SELECT Campaign_Name, Installs, Platform_Name
    FROM Marketing_Clean
    WHERE Platform_Name = 'Android'
)
SELECT 'UNION ALL' AS Method, COUNT(*) AS Total_Rows, SUM(Installs) AS Total_Installs
FROM Both_Platforms;

-- 4.4.2 Do the same with UNION
-- UNION removes rows that look the same, so real activity disappears.
WITH Both_Platforms AS (
    SELECT Campaign_Name, Installs, Platform_Name
    FROM Marketing_Clean
    WHERE Platform_Name = 'iOS'
    UNION
    SELECT Campaign_Name, Installs, Platform_Name
    FROM Marketing_Clean
    WHERE Platform_Name = 'Android'
)
SELECT 'UNION' AS Method, COUNT(*) AS Total_Rows, SUM(Installs) AS Total_Installs
FROM Both_Platforms;

-- FINDING: UNION ALL keeps 10,000 rows and 7,887 installs. UNION keeps 182 rows and 624 installs.
--          Using UNION here would lose 92% of the installs without any error message.


-- ------------------------------------------------------------
-- 4.5 CASE WHEN / MAKE NEW CATEGORIES
-- ------------------------------------------------------------

-- 4.5.1 See how installs are spread before choosing groups
-- Look first, then decide where to draw the lines.
SELECT Installs, COUNT(*) AS Total_Rows
FROM Marketing_Clean
GROUP BY Installs
ORDER BY Installs;

-- 4.5.2 Put every row in a group and count the groups
-- ELSE catches anything the rules missed, so a gap would show up as 'Unclassified'.
WITH Install_Groups AS (
    SELECT
        Installs,
        Ad_Spend,
        CASE
            WHEN Installs = 0 THEN 'No Installs'
            WHEN Installs BETWEEN 1 AND 2 THEN 'Low Installs'
            WHEN Installs BETWEEN 3 AND 4 THEN 'Moderate Installs'
            WHEN Installs >= 5 THEN 'High Installs'
            ELSE 'Unclassified'
        END AS Install_Group
    FROM Marketing_Clean
)
SELECT
    Install_Group,
    COUNT(*) AS Total_Rows,
    SUM(Installs) AS Total_Installs,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
FROM Install_Groups
GROUP BY Install_Group
ORDER BY Total_Rows DESC;

-- FINDING: 5,489 rows brought no installs and cost A$15,689.48. That's 47% of the money.
--          Nothing is 'Unclassified', so the rules cover every row.


-- ------------------------------------------------------------
-- 4.6 KPIs AND NULLIF
-- ------------------------------------------------------------

-- 4.6.1 Build the five KPIs
-- CTR                 = out of 100 views, how many clicked
-- Install rate        = out of 100 clicks, how many installed
-- Registration rate   = out of 100 installs, how many signed up
-- Cost per install    = dollars spent for one install
-- Cost per sign-up    = dollars spent for one registration
WITH Totals AS (
    SELECT
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
)
SELECT
    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,
    ROUND(100.0 * Total_Installs / NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,
    ROUND(100.0 * Total_Registrations / NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent,
    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2) AS Cost_Per_Install,
    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2) AS Cost_Per_Registration
FROM Totals;

-- FINDING: CTR 2.24%, install rate 16.86%, registration rate 71.66%, A$4.24 per install, A$5.92 per sign-up.
--          Most people are lost between the click and the install.

-- 4.6.2 See why NULLIF is needed
-- Dividing by 0 stops the query. NULLIF turns the 0 into NULL, so the answer is just empty.
SELECT
    CASE WHEN Installs = 0 THEN 'Zero Installs' ELSE 'One or More Installs' END AS Install_Status,
    COUNT(*) AS Total_Rows,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    SUM(Installs) AS Total_Installs,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install
FROM Marketing_Clean
GROUP BY CASE WHEN Installs = 0 THEN 'Zero Installs' ELSE 'One or More Installs' END;

-- FINDING: The zero-install rows show NULL and not an error.

-- 4.6.3 See the classic mistake: averaging the averages
-- AVG(Cost_Per_Install) ignores every row with no install, so it hides the money that brought nobody.
SELECT
    ROUND(AVG(Cost_Per_Install), 2) AS Wrong_Average_Of_Rows,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Right_Total_Divided_By_Total
FROM Marketing_Clean;

-- FINDING: Averaging the rows says A$2.74. The true cost is A$4.24. Always divide total by total.


-- ------------------------------------------------------------
-- 4.7 GROUP BY TWO THINGS AT ONCE
-- ------------------------------------------------------------

-- 4.7.1 Campaign by city
-- Shows if a campaign works better in one city than another.
SELECT
    Campaign_Name,
    City,
    SUM(Installs) AS Total_Installs,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install
FROM Marketing_Clean
GROUP BY Campaign_Name, City
ORDER BY Campaign_Name, Total_Installs DESC;

-- 4.7.2 Campaign by phone
-- Same idea, split by Android and iOS.
SELECT
    Campaign_Name,
    Platform_Name,
    SUM(Installs) AS Total_Installs,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install
FROM Marketing_Clean
GROUP BY Campaign_Name, Platform_Name
ORDER BY Campaign_Name, Total_Installs DESC;

-- FINDING: Cheapest pair: Google Visitor Retarget on Android, A$1.70. Dearest: YouTube Explainer on Android, A$20.76.

-- 4.7.3 Campaign by audience, with each audience's share
-- PARTITION BY adds up sign-ups inside one campaign, so each campaign's shares add up to about 100%.
WITH Campaign_Segments AS (
    SELECT
        Campaign_Name,
        Behaviour_Segment,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Campaign_Name, Behaviour_Segment
)
SELECT
    Campaign_Name,
    Behaviour_Segment,
    Total_Installs,
    Total_Registrations,
    SUM(Total_Registrations) OVER (PARTITION BY Campaign_Name) AS Campaign_Registrations,
    ROUND(100.0 * Total_Registrations
          / NULLIF(SUM(Total_Registrations) OVER (PARTITION BY Campaign_Name), 0), 2) AS Share_Percent
FROM Campaign_Segments
ORDER BY Campaign_Name, Total_Registrations DESC;

-- 4.7.4 One full line for each campaign
-- Totals first, then the KPIs, all in one place.
WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        COUNT(*) AS Total_Rows,
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Rows,
    Total_Installs,
    Total_Registrations,
    ROUND(Total_Ad_Spend, 2) AS Total_Ad_Spend,
    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,
    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2) AS Cost_Per_Install,
    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2) AS Cost_Per_Registration
FROM Campaign_Totals
ORDER BY Total_Installs DESC;

-- FINDING: One row per campaign, 15 rows. Phase 5 uses this same pattern to answer the business questions.


-- ============================================================
-- PHASE 5: ANSWER THE BUSINESS QUESTIONS
-- ============================================================

-- ------------------------------------------------------------
-- 5.1 WHICH CHANNEL WORKS BEST?
-- ------------------------------------------------------------

-- 5.1.1 Add up each channel
-- The raw totals first, before any percentages.
SELECT
    Marketing_Channel,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
FROM Marketing_Clean
GROUP BY Marketing_Channel
ORDER BY Total_Installs DESC;

-- 5.1.2 Turn the totals into rates and costs
-- The CTE adds up. The main query divides.
WITH Channel_Totals AS (
    SELECT
        Marketing_Channel,
        SUM(Impressions) AS Total_Impressions,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Marketing_Channel
)
SELECT
    Marketing_Channel,
    ROUND(100.0 * Total_Clicks / NULLIF(Total_Impressions, 0), 2) AS CTR_Percent,
    ROUND(100.0 * Total_Installs / NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent,
    ROUND(100.0 * Total_Registrations / NULLIF(Total_Installs, 0), 2) AS Registration_Rate_Percent,
    ROUND(Total_Ad_Spend / NULLIF(Total_Installs, 0), 2) AS Cost_Per_Install,
    ROUND(Total_Ad_Spend / NULLIF(Total_Registrations, 0), 2) AS Cost_Per_Registration
FROM Channel_Totals
ORDER BY Cost_Per_Install;

-- 5.1.3 Compare each channel's share of money with its share of installs
-- A good channel brings a bigger share of installs than the share of money it takes.
WITH Channel_Totals AS (
    SELECT
        Marketing_Channel,
        SUM(Installs) AS Total_Installs,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Marketing_Channel
)
SELECT
    Marketing_Channel,
    ROUND(100.0 * Total_Ad_Spend / SUM(Total_Ad_Spend) OVER (), 2) AS Share_Of_Money,
    ROUND(100.0 * Total_Installs / SUM(Total_Installs) OVER (), 2) AS Share_Of_Installs
FROM Channel_Totals
ORDER BY Share_Of_Installs DESC;

-- FINDING: Paid Search takes 27% of the money and brings 50% of the installs.
--          Paid Video takes 15% of the money and brings 4%. That's the main problem in this business.


-- ------------------------------------------------------------
-- 5.2 WHO SIGNS UP?
-- ------------------------------------------------------------

-- 5.2.1 Rank the audiences and show their share
-- First add up, then rank, then divide by everyone.
WITH Segment_Totals AS (
    SELECT Behaviour_Segment, SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Behaviour_Segment
)
SELECT
    Behaviour_Segment,
    Total_Registrations,
    RANK() OVER (ORDER BY Total_Registrations DESC) AS Registration_Rank,
    ROUND(100.0 * Total_Registrations / SUM(Total_Registrations) OVER (), 2) AS Share_Percent
FROM Segment_Totals
ORDER BY Registration_Rank;

-- FINDING: Casual Competitive leads with 1,742 (31%), then Free Only 1,532 (27%) and Regular / Sub 1,021 (18%).
--          Whale, the big spenders, is the smallest group with 240 (4%).

-- 5.2.2 Known audience against unknown audience
-- Shows how many sign-ups we can't describe.
WITH Segment_Status AS (
    SELECT
        CASE
            WHEN Behaviour_Segment = 'Unknown / Unclassified' OR Behaviour_Segment IS NULL THEN 'Unknown'
            ELSE 'Known'
        END AS Audience,
        Registrations
    FROM Marketing_Clean
)
SELECT
    Audience,
    SUM(Registrations) AS Total_Registrations
FROM Segment_Status
GROUP BY Audience;

-- FINDING: 4,973 known and 679 unknown. That's 12.01% of sign-ups we can't target.

-- 5.2.3 Keep only the top 3 audiences
-- You can't use a rank in WHERE in the same query that makes it, so the rank goes in a CTE first.
WITH Segment_Totals AS (
    SELECT Behaviour_Segment, SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Behaviour_Segment
),
Segment_Ranking AS (
    SELECT
        Behaviour_Segment,
        Total_Registrations,
        RANK() OVER (ORDER BY Total_Registrations DESC) AS Registration_Rank
    FROM Segment_Totals
)
SELECT *
FROM Segment_Ranking
WHERE Registration_Rank <= 3
ORDER BY Registration_Rank;

-- 5.2.4 Sign-ups by age and gender
-- The Power BI audience page uses the same split.
SELECT Age_Group, Gender, SUM(Registrations) AS Total_Registrations
FROM Marketing_Clean
GROUP BY Age_Group, Gender
ORDER BY Total_Registrations DESC;

-- FINDING: Age 25-34 is the biggest group: 991 men and 890 women.


-- ------------------------------------------------------------
-- 5.3 WHICH CAMPAIGNS BEAT THE AVERAGE?
-- ------------------------------------------------------------

-- 5.3.1 Find the average campaign
-- First total each campaign, then average the 15 totals.
SELECT ROUND(AVG(CAST(Total_Installs AS DECIMAL(18,2))), 2) AS Average_Campaign_Installs
FROM (
    SELECT Campaign_ID, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Campaign_ID
) AS Campaign_Installs;

-- FINDING: 525.80 installs per campaign (7,887 divided by 15).

-- 5.3.2 Compare every campaign with it
-- Uses a subquery for the average. Step 6.1 gets the same answer with a window function.
WITH Campaign_Installs AS (
    SELECT Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
),
Campaign_Average AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        (SELECT AVG(CAST(Total_Installs AS DECIMAL(18,2))) FROM Campaign_Installs) AS Average_Installs
    FROM Campaign_Installs
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    ROUND(Average_Installs, 2) AS Average_Installs,
    ROUND(Total_Installs - Average_Installs, 2) AS Difference,
    ROUND(100.0 * (Total_Installs - Average_Installs) / Average_Installs, 2) AS Difference_Percent,
    CASE
        WHEN Total_Installs > Average_Installs THEN 'Above Average'
        WHEN Total_Installs < Average_Installs THEN 'Below Average'
        ELSE 'At Average'
    END AS Result
FROM Campaign_Average
ORDER BY Difference DESC;

-- FINDING: 6 campaigns beat the average and 9 don't. Google Game Search is 216% above it.


-- ------------------------------------------------------------
-- 5.4 HOW DID THE YEAR GO, MONTH BY MONTH?
-- ------------------------------------------------------------

-- 5.4.1 Add up each month
-- Twelve rows, one for each month.
SELECT
    Month,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend
FROM Marketing_Clean
GROUP BY Month
ORDER BY Month;

-- FINDING: August is the best month: 844 installs and 601 sign-ups. January is the lowest.

-- 5.4.2 Compare each month with the one before
-- LAG looks up one row. So February can see January's number.
WITH Monthly_Totals AS (
    SELECT Month, SUM(Installs) AS Total_Installs, SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Month
),
Previous_Month AS (
    SELECT
        Month,
        Total_Installs,
        LAG(Total_Installs) OVER (ORDER BY Month) AS Previous_Installs,
        Total_Registrations,
        LAG(Total_Registrations) OVER (ORDER BY Month) AS Previous_Registrations
    FROM Monthly_Totals
)
SELECT
    Month,
    Total_Installs,
    Total_Installs - Previous_Installs AS Install_Change,
    ROUND(100.0 * (Total_Installs - Previous_Installs) / NULLIF(Previous_Installs, 0), 2) AS Install_Change_Percent,
    CASE
        WHEN Previous_Installs IS NULL THEN 'No Previous Month'
        WHEN Total_Installs > Previous_Installs THEN 'Growth'
        WHEN Total_Installs < Previous_Installs THEN 'Decline'
        ELSE 'No Change'
    END AS Install_Trend,
    Total_Registrations,
    Total_Registrations - Previous_Registrations AS Registration_Change,
    ROUND(100.0 * (Total_Registrations - Previous_Registrations) / NULLIF(Previous_Registrations, 0), 2) AS Registration_Change_Percent,
    CASE
        WHEN Previous_Registrations IS NULL THEN 'No Previous Month'
        WHEN Total_Registrations > Previous_Registrations THEN 'Growth'
        WHEN Total_Registrations < Previous_Registrations THEN 'Decline'
        ELSE 'No Change'
    END AS Registration_Trend
FROM Previous_Month
ORDER BY Month;

-- FINDING: March had the biggest jump, +54% installs. September (-22%) and December (-19%) had the biggest drops.


-- ------------------------------------------------------------
-- 5.5 WHERE IS THE MONEY WORKING?
-- ------------------------------------------------------------

-- 5.5.1 Spend by campaign
-- Shows who gets the biggest budgets.
WITH Campaign_Spend AS (
    SELECT Campaign_ID, Campaign_Name, SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
)
SELECT
    Campaign_ID,
    Campaign_Name,
    ROUND(Total_Ad_Spend, 2) AS Total_Ad_Spend,
    ROUND(100.0 * Total_Ad_Spend / SUM(Total_Ad_Spend) OVER (), 2) AS Share_Of_Money
FROM Campaign_Spend
ORDER BY Total_Ad_Spend DESC;

-- FINDING: Google Game Search gets the most money (A$4,307), then Meta App Install (A$4,105).

-- 5.5.2 Label each campaign by what it costs
-- Efficient = cheaper than the overall cost on both measures. Inefficient = dearer on both.
WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        SUM(Ad_Spend) AS Total_Ad_Spend,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
),
Campaign_Costs AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Ad_Spend,
        Total_Installs,
        Total_Registrations,
        Total_Ad_Spend / NULLIF(Total_Installs, 0) AS Campaign_CPI,
        Total_Ad_Spend / NULLIF(Total_Registrations, 0) AS Campaign_CPR,
        SUM(Total_Ad_Spend) OVER () / SUM(Total_Installs) OVER () AS Overall_CPI,
        SUM(Total_Ad_Spend) OVER () / SUM(Total_Registrations) OVER () AS Overall_CPR
    FROM Campaign_Totals
)
SELECT
    Campaign_ID,
    Campaign_Name,
    ROUND(Total_Ad_Spend, 2) AS Total_Ad_Spend,
    ROUND(Campaign_CPI, 2) AS Campaign_CPI,
    ROUND(Overall_CPI, 2) AS Overall_CPI,
    ROUND(Campaign_CPR, 2) AS Campaign_CPR,
    ROUND(Overall_CPR, 2) AS Overall_CPR,
    CASE
        WHEN Total_Installs = 0 OR Total_Registrations = 0 THEN 'Requires Investigation'
        WHEN Campaign_CPI < Overall_CPI AND Campaign_CPR < Overall_CPR THEN 'Efficient'
        WHEN Campaign_CPI > Overall_CPI AND Campaign_CPR > Overall_CPR THEN 'Inefficient'
        ELSE 'Mixed Efficiency'
    END AS Efficiency
FROM Campaign_Costs
ORDER BY Efficiency, Campaign_CPI;

-- FINDING: 6 are Efficient (all four Search campaigns and both Creator ones), 8 are Inefficient, 1 is the waitlist campaign.
--          Four campaigns cost over A$9 per install: both YouTube ones, TikTok Gameplay Clips and Meta Gameplay Trailer.
--          Together they took A$11,312.58, 34% of the money, for 12% of the installs.
-- BE FAIR:  Three of those four are awareness ads. Their job is to be seen, so installs alone don't judge them.

-- 5.5.3 What would A$1,000 buy in each channel?
-- Divides 1,000 by the cost of one install. It assumes the cost stays the same, which must be tested.
SELECT
    Marketing_Channel,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(1000 / (SUM(Ad_Spend) / NULLIF(SUM(Installs), 0)), 0) AS Installs_For_1000_Dollars
FROM Marketing_Clean
GROUP BY Marketing_Channel
ORDER BY Cost_Per_Install;

-- FINDING: A$1,000 buys about 426 installs in Paid Search and 69 in Paid Video. That's 357 more.


-- ------------------------------------------------------------
-- 5.6 WHO WINS DEPENDS ON THE MEASURE
-- ------------------------------------------------------------

-- 5.6.1 Rank campaigns by installs and by cost
-- The two ranks sit side by side, so you can see who is big, who is cheap, and who is both.
WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        SUM(Installs) AS Total_Installs,
        SUM(Ad_Spend) / NULLIF(SUM(Installs), 0) AS Cost_Per_Install
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    RANK() OVER (ORDER BY Total_Installs DESC) AS Install_Rank,
    ROUND(Cost_Per_Install, 2) AS Cost_Per_Install,
    RANK() OVER (ORDER BY Cost_Per_Install ASC) AS Cost_Rank
FROM Campaign_Totals
WHERE Cost_Per_Install IS NOT NULL
ORDER BY Install_Rank;

-- FINDING: Meta App Install is 2nd for installs but only 9th for cost. Google Visitor Retarget is 3rd and 1st, the best mix.
--          The waitlist campaign is left out because it has no cost per install.


-- ------------------------------------------------------------
-- 5.7 WHERE DO WE LOSE PEOPLE?
-- ------------------------------------------------------------

-- 5.7.1 Rates for every campaign
-- Look for a campaign that gets clicks but not installs.
SELECT
    Campaign_ID,
    Campaign_Name,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS CTR_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Registration_Rate_Percent
FROM Marketing_Clean
GROUP BY Campaign_ID, Campaign_Name
ORDER BY Install_Rate_Percent DESC;

-- FINDING: Google Visitor Retarget turns 30% of clicks into installs. YouTube Explainer turns 7%.
--          People who have already visited install far more often.

-- 5.7.2 Rates and costs for each phone
-- Android against iOS.
SELECT
    Platform_Name,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS CTR_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install
FROM Marketing_Clean
GROUP BY Platform_Name;

-- FINDING: Android brings more installs (4,736 against 3,151) and each one is cheaper (A$4.03 against A$4.56).

-- 5.7.3 Rates for each city
-- The full path from view to sign-up, city by city.
SELECT
    City,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS CTR_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Registration_Rate_Percent
FROM Marketing_Clean
GROUP BY City
ORDER BY Install_Rate_Percent DESC;

-- FINDING: Melbourne has the best install rate (17.28%) and Adelaide the lowest (15.78%).

-- 5.7.4 Compare each city with the whole business
-- The gap is in percentage points: city rate minus overall rate.
WITH City_Totals AS (
    SELECT
        City,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY City
),
City_Rates AS (
    SELECT
        City,
        Total_Installs,
        Total_Ad_Spend / NULLIF(Total_Registrations, 0) AS Cost_Per_Registration,
        100.0 * Total_Installs / NULLIF(Total_Clicks, 0) AS City_Rate,
        100.0 * SUM(Total_Installs) OVER () / SUM(Total_Clicks) OVER () AS Overall_Rate
    FROM City_Totals
)
SELECT
    City,
    Total_Installs,
    ROUND(Cost_Per_Registration, 2) AS Cost_Per_Registration,
    ROUND(City_Rate, 2) AS City_Install_Rate,
    ROUND(Overall_Rate, 2) AS Overall_Install_Rate,
    ROUND(City_Rate - Overall_Rate, 2) AS Gap_In_Points,
    CASE
        WHEN City_Rate IS NULL THEN 'Insufficient Data'
        WHEN City_Rate < Overall_Rate THEN 'Requires Investigation'
        ELSE 'Meets Benchmark'
    END AS Flag
FROM City_Rates
ORDER BY Gap_In_Points DESC;

-- FINDING: Perth and Adelaide are below the overall install rate, by 0.55 and 1.07 points.
--          But they also have the cheapest sign-ups: Perth A$5.52, Adelaide A$5.62. So don't cut them because of the flag.


-- ------------------------------------------------------------
-- 5.8 CAN WE TRUST THESE NUMBERS?
-- ------------------------------------------------------------

-- 5.8.1 Count the rows with any problem at all
-- Each row gets 1 if anything is wrong with it, so a row with three problems is still counted once.
WITH Problem_Check AS (
    SELECT
        CASE
            WHEN Impressions IS NULL OR Clicks IS NULL OR Installs IS NULL
              OR Registrations IS NULL OR Ad_Spend IS NULL THEN 1
            WHEN Impressions < 0 OR Clicks < 0 OR Installs < 0
              OR Registrations < 0 OR Ad_Spend < 0 THEN 1
            WHEN Clicks > Impressions OR Installs > Clicks OR Registrations > Installs THEN 1
            ELSE 0
        END AS Has_Problem
    FROM Marketing_Clean
)
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Has_Problem) AS Rows_With_A_Problem,
    ROUND(100.0 * SUM(Has_Problem) / COUNT(*), 2) AS Problem_Percent,
    CASE WHEN SUM(Has_Problem) = 0 THEN 'Passed Quality Checks' ELSE 'Requires KPI Investigation' END AS KPI_Status
FROM Problem_Check;

-- FINDING: 0 rows have a problem. This only means the rules above passed.

-- 5.8.2 Recalculate the file's own costs
-- Cost per click should equal spend divided by clicks. A gap over 1 cent means the file disagrees with itself.
SELECT
    SUM(CASE WHEN ABS(Cost_Per_Click - Ad_Spend / NULLIF(Clicks, 0)) > 0.01 THEN 1 ELSE 0 END) AS Wrong_CPC,
    SUM(CASE WHEN ABS(Cost_Per_Install - Ad_Spend / NULLIF(Installs, 0)) > 0.01 THEN 1 ELSE 0 END) AS Wrong_CPI,
    SUM(CASE WHEN ABS(Cost_Per_Acquisition - Ad_Spend / NULLIF(Registrations, 0)) > 0.01 THEN 1 ELSE 0 END) AS Wrong_CPA
FROM Marketing_Clean;

-- FINDING: All 0. The costs in the file agree with the spend.


-- ============================================================
-- PHASE 6: ADVANCED SQL
-- ============================================================

-- A window function adds a calculation to each row without squashing the rows together.
-- GROUP BY gives one row per group. OVER () keeps every row and puts the total next to it.


-- ------------------------------------------------------------
-- 6.1 AVG OVER () / COMPARE WITH EVERYONE
-- ------------------------------------------------------------

-- 6.1.1 Campaigns above the overall average, using a window
-- First add up. Then put the average next to every row. Finally keep the ones above it.
WITH Campaign_Installs AS (
    SELECT Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
),
Campaign_Average AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER () AS Average_Installs
    FROM Campaign_Installs
)
SELECT
    Campaign_ID,
    Campaign_Name,
    Total_Installs,
    ROUND(Average_Installs, 2) AS Average_Installs,
    ROUND(Total_Installs - Average_Installs, 2) AS Difference
FROM Campaign_Average
WHERE Total_Installs > Average_Installs
ORDER BY Difference DESC;

-- FINDING: The same 6 campaigns as 5.3.2. Two methods, one answer.


-- ------------------------------------------------------------
-- 6.2 PARTITION BY / COMPARE WITH YOUR OWN GROUP
-- ------------------------------------------------------------

-- 6.2.1 Campaigns against their own channel
-- PARTITION BY restarts the average for each channel, so Search is only compared with Search.
WITH Campaign_Installs AS (
    SELECT Marketing_Channel, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Marketing_Channel, Campaign_ID, Campaign_Name
),
Channel_Average AS (
    SELECT
        Marketing_Channel,
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        AVG(CAST(Total_Installs AS DECIMAL(18,2))) OVER (PARTITION BY Marketing_Channel) AS Channel_Average
    FROM Campaign_Installs
)
SELECT
    Marketing_Channel,
    Campaign_Name,
    Total_Installs,
    ROUND(Channel_Average, 2) AS Channel_Average,
    ROUND(Total_Installs - Channel_Average, 2) AS Difference,
    CASE WHEN Total_Installs > Channel_Average THEN 'Beats Its Channel' ELSE 'Does Not' END AS Result
FROM Channel_Average
ORDER BY Marketing_Channel, Total_Installs DESC;

-- FINDING: Google Brand Search beats the overall average but not its own channel, because Game Search is so big.
--          Who you compare with changes the answer.


-- ------------------------------------------------------------
-- 6.3 SEVERAL CTEs IN A ROW / STEP BY STEP
-- ------------------------------------------------------------

-- 6.3.1 Total, then rate, then label, then filter
-- Each CTE does one job and hands its result to the next. The 20% and 10% lines are my own choice.
WITH Campaign_Totals AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
),
Campaign_Rates AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Clicks,
        Total_Installs,
        ROUND(100.0 * Total_Installs / NULLIF(Total_Clicks, 0), 2) AS Install_Rate_Percent
    FROM Campaign_Totals
),
Campaign_Labels AS (
    SELECT
        Campaign_ID,
        Campaign_Name,
        Total_Clicks,
        Total_Installs,
        Install_Rate_Percent,
        CASE
            WHEN Total_Installs = 0 THEN 'No Installs'
            WHEN Install_Rate_Percent >= 20 THEN 'High'
            WHEN Install_Rate_Percent >= 10 THEN 'Moderate'
            ELSE 'Low'
        END AS Performance
    FROM Campaign_Rates
)
SELECT *
FROM Campaign_Labels
WHERE Performance = 'High'
ORDER BY Install_Rate_Percent DESC;

-- FINDING: 5 campaigns are High: all four Google ones and Perth Creator Collab.


-- ------------------------------------------------------------
-- 6.4 MONTHS AGAINST THE WHOLE YEAR
-- ------------------------------------------------------------

-- 6.4.1 Is each month better or worse than the year?
-- A lower cost is better, so a minus in the cost gap is good news.
WITH Monthly_Totals AS (
    SELECT
        Month,
        SUM(Clicks) AS Total_Clicks,
        SUM(Installs) AS Total_Installs,
        SUM(Registrations) AS Total_Registrations,
        SUM(Ad_Spend) AS Total_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Month
),
Monthly_Rates AS (
    SELECT
        Month,
        100.0 * Total_Installs / NULLIF(Total_Clicks, 0) AS Month_Install_Rate,
        Total_Ad_Spend / NULLIF(Total_Installs, 0) AS Month_CPI,
        Total_Ad_Spend / NULLIF(Total_Registrations, 0) AS Month_CPR,
        100.0 * SUM(Total_Installs) OVER () / SUM(Total_Clicks) OVER () AS Year_Install_Rate,
        SUM(Total_Ad_Spend) OVER () / SUM(Total_Installs) OVER () AS Year_CPI,
        SUM(Total_Ad_Spend) OVER () / SUM(Total_Registrations) OVER () AS Year_CPR
    FROM Monthly_Totals
)
SELECT
    Month,
    ROUND(Month_Install_Rate, 2) AS Install_Rate,
    ROUND(Month_Install_Rate - Year_Install_Rate, 2) AS Install_Rate_Gap,
    ROUND(Month_CPI, 2) AS Cost_Per_Install,
    ROUND(Month_CPI - Year_CPI, 2) AS Cost_Per_Install_Gap,
    ROUND(Month_CPR, 2) AS Cost_Per_Registration,
    ROUND(Month_CPR - Year_CPR, 2) AS Cost_Per_Registration_Gap
FROM Monthly_Rates
ORDER BY Month;

-- FINDING: December (18.16%) and March (18.04%) have the best install rates. They also have the cheapest installs, A$3.81.
--          February is the worst: 15.21% and A$4.94.


-- ------------------------------------------------------------
-- 6.5 SHARE OF A TOTAL
-- ------------------------------------------------------------

-- 6.5.1 Which campaigns carry each phone?
-- Adds up installs for each phone, then keeps campaigns with 10% or more of them.
WITH Campaign_Platform AS (
    SELECT Platform_Name, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Platform_Name, Campaign_ID, Campaign_Name
),
Platform_Share AS (
    SELECT
        Platform_Name,
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        SUM(Total_Installs) OVER (PARTITION BY Platform_Name) AS Platform_Installs,
        ROUND(100.0 * Total_Installs / SUM(Total_Installs) OVER (PARTITION BY Platform_Name), 2) AS Share_Percent
    FROM Campaign_Platform
)
SELECT *
FROM Platform_Share
WHERE Share_Percent >= 10
ORDER BY Platform_Name, Share_Percent DESC;

-- FINDING: The same four campaigns carry both phones. Google Game Search is first on each: 20% of Android, 23% of iOS.


-- ------------------------------------------------------------
-- 6.6 ROW_NUMBER, RANK AND DENSE_RANK
-- ------------------------------------------------------------

-- 6.6.1 See the difference with a small example
-- Our campaigns have no ties, so this made-up list has two scores of 500.
WITH Example AS (
    SELECT 'A' AS Campaign, 500 AS Installs
    UNION ALL
    SELECT 'B', 500
    UNION ALL
    SELECT 'C', 300
)
SELECT
    Campaign,
    Installs,
    ROW_NUMBER() OVER (ORDER BY Installs DESC, Campaign) AS Row_Num,
    RANK() OVER (ORDER BY Installs DESC) AS Rank_Num,
    DENSE_RANK() OVER (ORDER BY Installs DESC) AS Dense_Rank_Num
FROM Example
ORDER BY Row_Num;

-- FINDING: ROW_NUMBER gives 1, 2, 3 (never shares).
--          RANK gives 1, 1, 3 (shares, then skips).
--          DENSE_RANK gives 1, 1, 2 (shares, never skips).

-- 6.6.2 Use all three on the real campaigns
-- With no ties, all three give the same number.
WITH Campaign_Installs AS (
    SELECT Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Campaign_ID, Campaign_Name
)
SELECT
    Campaign_Name,
    Total_Installs,
    ROW_NUMBER() OVER (ORDER BY Total_Installs DESC, Campaign_ID) AS Row_Num,
    RANK() OVER (ORDER BY Total_Installs DESC) AS Rank_Num,
    DENSE_RANK() OVER (ORDER BY Total_Installs DESC) AS Dense_Rank_Num
FROM Campaign_Installs
ORDER BY Row_Num;

-- 6.6.3 Rank campaigns inside each channel
-- PARTITION BY starts the ranking again at 1 for every channel.
WITH Campaign_Installs AS (
    SELECT Marketing_Channel, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Marketing_Channel, Campaign_ID, Campaign_Name
)
SELECT
    Marketing_Channel,
    Campaign_Name,
    Total_Installs,
    RANK() OVER (PARTITION BY Marketing_Channel ORDER BY Total_Installs DESC) AS Rank_In_Channel
FROM Campaign_Installs
ORDER BY Marketing_Channel, Rank_In_Channel;

-- FINDING: The winners are Game Search, Meta App Install, AU Creator Collab and YouTube Competition Ad.


-- ------------------------------------------------------------
-- 6.7 RUNNING TOTALS
-- ------------------------------------------------------------

-- 6.7.1 Spend so far this year
-- ORDER BY inside OVER adds each month to everything before it.
WITH Monthly_Spend AS (
    SELECT Month, SUM(Ad_Spend) AS Monthly_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Month
),
Running_Spend AS (
    SELECT
        Month,
        Monthly_Ad_Spend,
        SUM(Monthly_Ad_Spend) OVER (ORDER BY Month) AS Spend_So_Far
    FROM Monthly_Spend
)
SELECT
    Month,
    ROUND(Monthly_Ad_Spend, 2) AS Monthly_Ad_Spend,
    ROUND(Spend_So_Far, 2) AS Spend_So_Far,
    ROUND(100.0 * Monthly_Ad_Spend / Spend_So_Far, 2) AS Month_As_Percent_Of_So_Far
FROM Running_Spend
ORDER BY Month;

-- FINDING: 56% of the year's money was gone by the end of July. December ends on A$33,450, which matches 3.4.1.

-- 6.7.2 Which months had a big jump in spend?
-- A big jump means 10% or more above the month before. The 10% line is my own choice.
WITH Monthly_Spend AS (
    SELECT Month, ROUND(SUM(Ad_Spend), 2) AS Monthly_Ad_Spend
    FROM Marketing_Clean
    GROUP BY Month
),
Previous_Spend AS (
    SELECT
        Month,
        Monthly_Ad_Spend,
        LAG(Monthly_Ad_Spend) OVER (ORDER BY Month) AS Previous_Ad_Spend
    FROM Monthly_Spend
),
Spend_Change AS (
    SELECT
        Month,
        Monthly_Ad_Spend,
        Previous_Ad_Spend,
        Monthly_Ad_Spend - Previous_Ad_Spend AS Spend_Difference,
        ROUND(100.0 * (Monthly_Ad_Spend - Previous_Ad_Spend) / NULLIF(Previous_Ad_Spend, 0), 2) AS Change_Percent
    FROM Previous_Spend
)
SELECT
    Month,
    Monthly_Ad_Spend,
    Previous_Ad_Spend,
    Spend_Difference,
    Change_Percent,
    CASE
        WHEN Previous_Ad_Spend IS NULL THEN 'First Month'
        WHEN Change_Percent >= 10 THEN 'Substantial Increase'
        WHEN Change_Percent > 0 THEN 'Small Increase'
        WHEN Change_Percent < 0 THEN 'Decrease'
        ELSE 'No Change'
    END AS Spend_Change
FROM Spend_Change
ORDER BY Month;

-- FINDING: March (+19%), April (+15%), June (+11%) and July (+13%) are big jumps. December drops 24%.


-- ------------------------------------------------------------
-- 6.8 ROLLING AVERAGES
-- ------------------------------------------------------------

-- 6.8.1 Smooth out the sign-ups
-- Averages this month and the two before it, so one odd month doesn't fool us.
WITH Monthly_Registrations AS (
    SELECT Month, SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Month
),
Rolling_Average AS (
    SELECT
        Month,
        Total_Registrations,
        COUNT(*) OVER (ORDER BY Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS Months_In_Average,
        SUM(Total_Registrations) OVER (ORDER BY Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS Three_Month_Total,
        ROUND(AVG(CAST(Total_Registrations AS DECIMAL(18,2)))
              OVER (ORDER BY Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS Three_Month_Average
    FROM Monthly_Registrations
)
SELECT
    Month,
    Total_Registrations,
    Months_In_Average,
    Three_Month_Total,
    Three_Month_Average,
    Total_Registrations - Three_Month_Average AS Difference,
    ROUND(100.0 * (Total_Registrations - Three_Month_Average) / NULLIF(Three_Month_Average, 0), 2) AS Difference_Percent,
    CASE
        WHEN Total_Registrations > Three_Month_Average THEN 'Above Average'
        WHEN Total_Registrations < Three_Month_Average THEN 'Below Average'
        ELSE 'On Average'
    END AS Result
FROM Rolling_Average
ORDER BY Month;

-- FINDING: Sign-ups stay above their average from February to August, then fall below it in September, October and December.
--          January and February average fewer than 3 months, so read those two lightly.

-- 6.8.2 The year in one line
-- Shows the best month, how many months beat their average, and where the average started and ended.
WITH Monthly_Registrations AS (
    SELECT Month, SUM(Registrations) AS Total_Registrations
    FROM Marketing_Clean
    GROUP BY Month
),
Rolling_Average AS (
    SELECT
        Month,
        Total_Registrations,
        ROUND(AVG(CAST(Total_Registrations AS DECIMAL(18,2)))
              OVER (ORDER BY Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS Three_Month_Average
    FROM Monthly_Registrations
)
SELECT
    SUM(Total_Registrations) AS Year_Registrations,
    MAX(Total_Registrations) AS Best_Month,
    MAX(Three_Month_Average) AS Best_Three_Month_Average,
    SUM(CASE WHEN Total_Registrations > Three_Month_Average THEN 1 ELSE 0 END) AS Months_Above,
    SUM(CASE WHEN Total_Registrations < Three_Month_Average THEN 1 ELSE 0 END) AS Months_Below,
    SUM(CASE WHEN Total_Registrations = Three_Month_Average THEN 1 ELSE 0 END) AS Months_On,
    MAX(CASE WHEN Month = 3 THEN Three_Month_Average END) AS March_Average,
    MAX(CASE WHEN Month = 12 THEN Three_Month_Average END) AS December_Average
FROM Rolling_Average;

-- FINDING: 8 months above, 3 below, 1 on it. The first full average (March) is 345 and December's is 508.67, so the year grew.


-- ------------------------------------------------------------
-- 6.9 LAG AND LEAD
-- ------------------------------------------------------------

-- 6.9.1 See the month before and the month after
-- LAG looks back one row. LEAD looks forward one row.
WITH Monthly_Installs AS (
    SELECT Month, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Month
),
Both_Sides AS (
    SELECT
        Month,
        LAG(Total_Installs) OVER (ORDER BY Month) AS Month_Before,
        Total_Installs,
        LEAD(Total_Installs) OVER (ORDER BY Month) AS Month_After
    FROM Monthly_Installs
)
SELECT
    Month,
    Month_Before,
    Total_Installs,
    Month_After,
    Total_Installs - Month_Before AS Change_From_Before,
    Month_After - Total_Installs AS Change_To_After,
    CASE
        WHEN Month_Before IS NULL THEN 'No Month Before'
        WHEN Month_After IS NULL THEN 'No Month After'
        WHEN Total_Installs > Month_Before AND Total_Installs > Month_After THEN 'Peak'
        WHEN Total_Installs < Month_Before AND Total_Installs < Month_After THEN 'Dip'
        ELSE 'In Between'
    END AS Shape
FROM Both_Sides
ORDER BY Month;

-- FINDING: Peaks in March, August and November. Dips in April and September.


-- ------------------------------------------------------------
-- 6.10 TOP 3 IN EACH GROUP
-- ------------------------------------------------------------

-- 6.10.1 Best three campaigns on each phone
-- Rank inside each phone, then keep ranks 1 to 3.
WITH Campaign_Platform AS (
    SELECT Platform_Name, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Platform_Name, Campaign_ID, Campaign_Name
),
Platform_Ranking AS (
    SELECT
        Platform_Name,
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        ROW_NUMBER() OVER (PARTITION BY Platform_Name ORDER BY Total_Installs DESC, Campaign_ID) AS Campaign_Rank
    FROM Campaign_Platform
)
SELECT *
FROM Platform_Ranking
WHERE Campaign_Rank <= 3
ORDER BY Platform_Name, Campaign_Rank;

-- FINDING: Android: Game Search, Meta App Install, Visitor Retarget. iOS: Game Search, Visitor Retarget, Brand Search.

-- 6.10.2 Check that nobody was unfairly left out
-- If 3rd and 4th had the same installs, ROW_NUMBER would drop one of them without telling us.
WITH Campaign_Platform AS (
    SELECT Platform_Name, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Platform_Name, Campaign_ID, Campaign_Name
),
Platform_Ranking AS (
    SELECT
        Platform_Name,
        Campaign_Name,
        Total_Installs,
        ROW_NUMBER() OVER (PARTITION BY Platform_Name ORDER BY Total_Installs DESC, Campaign_ID) AS Campaign_Rank,
        LEAD(Total_Installs) OVER (PARTITION BY Platform_Name ORDER BY Total_Installs DESC, Campaign_ID) AS Next_Campaign_Installs
    FROM Campaign_Platform
)
SELECT
    Platform_Name,
    Campaign_Name,
    Total_Installs,
    Next_Campaign_Installs,
    CASE WHEN Total_Installs = Next_Campaign_Installs THEN 'Tie' ELSE 'No Tie' END AS Third_Place_Check
FROM Platform_Ranking
WHERE Campaign_Rank = 3;

-- FINDING: No tie, but Android was close: 533 against 530.

-- 6.10.3 Put Android and iOS side by side
-- MAX(CASE ...) turns rows into columns, so each campaign is one line.
WITH Campaign_Platform AS (
    SELECT Platform_Name, Campaign_ID, Campaign_Name, SUM(Installs) AS Total_Installs
    FROM Marketing_Clean
    GROUP BY Platform_Name, Campaign_ID, Campaign_Name
),
Platform_Ranking AS (
    SELECT
        Platform_Name,
        Campaign_ID,
        Campaign_Name,
        Total_Installs,
        ROW_NUMBER() OVER (PARTITION BY Platform_Name ORDER BY Total_Installs DESC, Campaign_ID) AS Campaign_Rank
    FROM Campaign_Platform
)
SELECT
    Campaign_Name,
    MAX(CASE WHEN Platform_Name = 'Android' THEN Total_Installs END) AS Android_Installs,
    MAX(CASE WHEN Platform_Name = 'Android' THEN Campaign_Rank END) AS Android_Rank,
    MAX(CASE WHEN Platform_Name = 'iOS' THEN Total_Installs END) AS iOS_Installs,
    MAX(CASE WHEN Platform_Name = 'iOS' THEN Campaign_Rank END) AS iOS_Rank,
    SUM(Total_Installs) AS Both_Phones
FROM Platform_Ranking
GROUP BY Campaign_Name
HAVING MIN(Campaign_Rank) <= 3
ORDER BY Both_Phones DESC;

-- FINDING: Game Search is 1st on both. Meta App Install is 2nd on Android but 4th on iOS.


-- ============================================================
-- PHASE 7: FINAL CHECKS, VIEWS AND THE STORED PROCEDURE
-- ============================================================

-- ------------------------------------------------------------
-- 7.1 ONE FINAL CHECKLIST
-- ------------------------------------------------------------

-- 7.1.1 Run every check at once
-- Each line counts problems. 0 problems = PASS. Checks 1 to 24 are on the cleaned tables, 25 and 26 are on the joined one.
WITH All_Checks AS (
    SELECT 1 AS Check_No, 'Row Counts' AS Check_Type, 'Fact_Marketing' AS What_Was_Checked, ABS(COUNT(*) - 10000) AS Problems
    FROM Fact_Marketing_Staging
    UNION ALL
    SELECT 2, 'Row Counts', 'Dim_Campaign', ABS(COUNT(*) - 15)
    FROM Dim_Campaign_Staging
    UNION ALL
    SELECT 3, 'Row Counts', 'Dim_CustomerSegment', ABS(COUNT(*) - 61)
    FROM Dim_CustomerSegment_Staging
    UNION ALL
    SELECT 4, 'Row Counts', 'Dim_Date', ABS(COUNT(*) - 365)
    FROM Dim_Date_Staging
    UNION ALL
    SELECT 5, 'Row Counts', 'Dim_Geography', ABS(COUNT(*) - 5)
    FROM Dim_Geography_Staging
    UNION ALL
    SELECT 6, 'Row Counts', 'Dim_Platform', ABS(COUNT(*) - 2)
    FROM Dim_Platform_Staging
    UNION ALL
    SELECT 7, 'Unique IDs', 'Fact_Marketing', COUNT(*) - COUNT(DISTINCT Marketing_Performance_ID)
    FROM Fact_Marketing_Staging
    UNION ALL
    SELECT 8, 'Unique IDs', 'Dim_Campaign', COUNT(*) - COUNT(DISTINCT Campaign_ID)
    FROM Dim_Campaign_Staging
    UNION ALL
    SELECT 9, 'Unique IDs', 'Dim_CustomerSegment', COUNT(*) - COUNT(DISTINCT CustomerSegment_ID)
    FROM Dim_CustomerSegment_Staging
    UNION ALL
    SELECT 10, 'Unique IDs', 'Dim_Date', COUNT(*) - COUNT(DISTINCT Date_ID)
    FROM Dim_Date_Staging
    UNION ALL
    SELECT 11, 'Unique IDs', 'Dim_Geography', COUNT(*) - COUNT(DISTINCT Country_ID)
    FROM Dim_Geography_Staging
    UNION ALL
    SELECT 12, 'Unique IDs', 'Dim_Platform', COUNT(*) - COUNT(DISTINCT Platform_ID)
    FROM Dim_Platform_Staging
    UNION ALL
    SELECT 13, 'IDs Match', 'Dim_Campaign', COUNT(*)
    FROM Fact_Marketing_Staging AS f
    LEFT JOIN Dim_Campaign_Staging AS d ON f.Campaign_ID = d.Campaign_ID
    WHERE d.Campaign_ID IS NULL
    UNION ALL
    SELECT 14, 'IDs Match', 'Dim_CustomerSegment', COUNT(*)
    FROM Fact_Marketing_Staging AS f
    LEFT JOIN Dim_CustomerSegment_Staging AS d ON f.CustomerSegment_ID = d.CustomerSegment_ID
    WHERE d.CustomerSegment_ID IS NULL
    UNION ALL
    SELECT 15, 'IDs Match', 'Dim_Date', COUNT(*)
    FROM Fact_Marketing_Staging AS f
    LEFT JOIN Dim_Date_Staging AS d ON f.Date_ID = d.Date_ID
    WHERE d.Date_ID IS NULL
    UNION ALL
    SELECT 16, 'IDs Match', 'Dim_Geography', COUNT(*)
    FROM Fact_Marketing_Staging AS f
    LEFT JOIN Dim_Geography_Staging AS d ON f.Country_ID = d.Country_ID
    WHERE d.Country_ID IS NULL
    UNION ALL
    SELECT 17, 'IDs Match', 'Dim_Platform', COUNT(*)
    FROM Fact_Marketing_Staging AS f
    LEFT JOIN Dim_Platform_Staging AS d ON f.Platform_ID = d.Platform_ID
    WHERE d.Platform_ID IS NULL
    UNION ALL
    SELECT 18, 'No Missing Or Negative', 'Impressions', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Impressions IS NULL OR Impressions < 0
    UNION ALL
    SELECT 19, 'No Missing Or Negative', 'Clicks', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Clicks IS NULL OR Clicks < 0
    UNION ALL
    SELECT 20, 'No Missing Or Negative', 'Installs', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Installs IS NULL OR Installs < 0
    UNION ALL
    SELECT 21, 'No Missing Or Negative', 'Attributed_Registrations', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Attributed_Registrations IS NULL OR Attributed_Registrations < 0
    UNION ALL
    SELECT 22, 'No Missing Or Negative', 'Waitlist_Signups', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Waitlist_Signups IS NULL OR Waitlist_Signups < 0
    UNION ALL
    SELECT 23, 'No Missing Or Negative', 'Ad_Spend', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Ad_Spend IS NULL OR Ad_Spend < 0
    UNION ALL
    SELECT 24, 'Funnel Makes Sense', 'Views, clicks, installs, sign-ups', COUNT(*)
    FROM Fact_Marketing_Staging
    WHERE Clicks > Impressions OR Installs > Clicks OR Attributed_Registrations > Installs
    UNION ALL
    SELECT 25, 'Clean Table', 'Row count', ABS(COUNT(*) - 10000)
    FROM Marketing_Clean
    UNION ALL
    SELECT 26, 'Clean Table', 'Every record appears once', COUNT(*) - COUNT(DISTINCT Marketing_Performance_ID)
    FROM Marketing_Clean
)
SELECT
    Check_No,
    Check_Type,
    What_Was_Checked,
    Problems,
    CASE WHEN Problems = 0 THEN 'PASS' ELSE 'FAIL' END AS Result,
    CASE WHEN SUM(Problems) OVER () = 0 THEN 'CERTIFIED' ELSE 'NOT CERTIFIED' END AS Overall
FROM All_Checks
ORDER BY Check_No;

-- FINDING: All 26 checks pass and the data is CERTIFIED. That only means these 26 rules passed.


-- ------------------------------------------------------------
-- 7.2 VIEWS
-- ------------------------------------------------------------

-- A view is a saved query. It holds no data, so it always shows the latest numbers.
-- Power BI can connect to these views, or you can export them.

-- 7.2.1 The whole business in one row
-- For managers: every total and every KPI.
IF OBJECT_ID('vw_Executive_KPIs', 'V') IS NOT NULL
    DROP VIEW vw_Executive_KPIs;
GO

CREATE VIEW vw_Executive_KPIs AS
SELECT
    COUNT(*) AS Total_Observations,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean;
GO

-- 7.2.2 One row per campaign
-- Shows which ads work.
IF OBJECT_ID('vw_Campaign_Performance', 'V') IS NOT NULL
    DROP VIEW vw_Campaign_Performance;
GO

CREATE VIEW vw_Campaign_Performance AS
SELECT
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    Campaign_ID,
    Campaign_Name,
    Marketing_Channel;
GO

-- 7.2.3 One row per channel
-- Shows where the money goes.
IF OBJECT_ID('vw_Channel_Performance', 'V') IS NOT NULL
    DROP VIEW vw_Channel_Performance;
GO

CREATE VIEW vw_Channel_Performance AS
SELECT
    Marketing_Channel,
    COUNT(DISTINCT Campaign_ID) AS Total_Campaigns,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    Marketing_Channel;
GO

-- 7.2.4 One row per city
-- Shows which market does best.
IF OBJECT_ID('vw_Geography_Performance', 'V') IS NOT NULL
    DROP VIEW vw_Geography_Performance;
GO

CREATE VIEW vw_Geography_Performance AS
SELECT
    Country_ID,
    City,
    Region,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    Country_ID,
    City,
    Region;
GO

-- 7.2.5 One row per phone
-- Android against iOS.
IF OBJECT_ID('vw_Platform_Performance', 'V') IS NOT NULL
    DROP VIEW vw_Platform_Performance;
GO

CREATE VIEW vw_Platform_Performance AS
SELECT
    Platform_ID,
    Platform_Name,
    COUNT(*) AS Total_Observations,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    Platform_ID,
    Platform_Name;
GO

-- 7.2.6 One row per audience group
-- Shows the audience, gender and age for each group.
IF OBJECT_ID('vw_CustomerSegment_Performance', 'V') IS NOT NULL
    DROP VIEW vw_CustomerSegment_Performance;
GO

CREATE VIEW vw_CustomerSegment_Performance AS
SELECT
    CustomerSegment_ID,
    Behaviour_Segment,
    Gender,
    Age_Group,
    COUNT(*) AS Total_Observations,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    CustomerSegment_ID,
    Behaviour_Segment,
    Gender,
    Age_Group;
GO

-- 7.2.7 One row per month
-- For the trend page.
IF OBJECT_ID('vw_Monthly_Performance', 'V') IS NOT NULL
    DROP VIEW vw_Monthly_Performance;
GO

CREATE VIEW vw_Monthly_Performance AS
SELECT
    Year,
    Month,
    SUM(Impressions) AS Total_Impressions,
    SUM(Clicks) AS Total_Clicks,
    SUM(Installs) AS Total_Installs,
    SUM(Registrations) AS Total_Registrations,
    ROUND(SUM(Ad_Spend), 2) AS Total_Ad_Spend,
    ROUND(100.0 * SUM(Clicks) / NULLIF(SUM(Impressions), 0), 2) AS Click_Through_Rate_Percent,
    ROUND(100.0 * SUM(Installs) / NULLIF(SUM(Clicks), 0), 2) AS Click_To_Install_Rate_Percent,
    ROUND(100.0 * SUM(Registrations) / NULLIF(SUM(Installs), 0), 2) AS Install_To_Registration_Rate_Percent,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Installs), 0), 2) AS Cost_Per_Install,
    ROUND(SUM(Ad_Spend) / NULLIF(SUM(Registrations), 0), 2) AS Cost_Per_Registration
FROM Marketing_Clean
GROUP BY
    Year,
    Month;
GO

-- 7.2.8 Check that every view adds up to the same totals
-- Each view splits the same data in a different way, so all five totals must agree.
WITH View_Totals AS (
    SELECT 'Executive' AS View_Name, COUNT(*) AS View_Rows, 1 AS Expected_Rows,
           SUM(Total_Impressions) AS Impressions, SUM(Total_Clicks) AS Clicks, SUM(Total_Installs) AS Installs,
           SUM(Total_Registrations) AS Registrations, SUM(Total_Ad_Spend) AS Ad_Spend
    FROM vw_Executive_KPIs
    UNION ALL
    SELECT 'Campaign', COUNT(*), 15,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_Campaign_Performance
    UNION ALL
    SELECT 'Channel', COUNT(*), 4,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_Channel_Performance
    UNION ALL
    SELECT 'City', COUNT(*), 5,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_Geography_Performance
    UNION ALL
    SELECT 'Platform', COUNT(*), 2,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_Platform_Performance
    UNION ALL
    SELECT 'Segment', COUNT(*), 60,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_CustomerSegment_Performance
    UNION ALL
    SELECT 'Month', COUNT(*), 12,
           SUM(Total_Impressions), SUM(Total_Clicks), SUM(Total_Installs),
           SUM(Total_Registrations), SUM(Total_Ad_Spend)
    FROM vw_Monthly_Performance
)
SELECT
    t.View_Name,
    t.View_Rows,
    t.Expected_Rows,
    t.Impressions,
    t.Clicks,
    t.Installs,
    t.Registrations,
    t.Ad_Spend,
    CASE
        WHEN t.View_Rows = t.Expected_Rows
         AND t.Impressions = e.Total_Impressions
         AND t.Clicks = e.Total_Clicks
         AND t.Installs = e.Total_Installs
         AND t.Registrations = e.Total_Registrations
         AND t.Ad_Spend = e.Total_Ad_Spend THEN 'PASS'
        ELSE 'FAIL'
    END AS Result
FROM View_Totals AS t
CROSS JOIN vw_Executive_KPIs AS e;

-- FINDING: All 7 say PASS.


-- ------------------------------------------------------------
-- 7.3 STORED PROCEDURE
-- ------------------------------------------------------------

-- 7.3.1 Make a log table
-- Keeps a diary: when the report ran, and whether it worked. It's only made once, so the diary isn't wiped.
-- Status is RUNNING, SUCCESS or FAILED. A line stuck on RUNNING means the report never finished.
IF OBJECT_ID('Analytics_Execution_Log', 'U') IS NULL
    CREATE TABLE Analytics_Execution_Log (
        Execution_ID     INT IDENTITY(1,1) PRIMARY KEY,
        Process_Name     VARCHAR(150),
        Start_Time       DATETIME,
        End_Time         DATETIME,
        Execution_Status VARCHAR(20),
        Error_Message    NVARCHAR(4000)
    );
GO

-- 7.3.2 Make the procedure
-- A stored procedure is a saved button. One word runs the whole report.
-- TRY does the work. If anything breaks, CATCH writes the reason in the log and passes the error on.
IF OBJECT_ID('usp_Run_Analytics_Reporting', 'P') IS NOT NULL
    DROP PROCEDURE usp_Run_Analytics_Reporting;
GO

CREATE PROCEDURE usp_Run_Analytics_Reporting AS
BEGIN
    DECLARE @Execution_ID INT;

    BEGIN TRY
        -- Write in the log that the report has started
        INSERT INTO Analytics_Execution_Log (Process_Name, Start_Time, Execution_Status)
        VALUES ('Analytics Reporting', GETDATE(), 'RUNNING');

        -- Remember the number of this log line, so we can update it later
        SET @Execution_ID = SCOPE_IDENTITY();

        -- Stop if any of the seven views is missing
        IF (SELECT COUNT(*)
            FROM sys.views
            WHERE name IN ('vw_Executive_KPIs', 'vw_Campaign_Performance', 'vw_Channel_Performance',
                       'vw_Geography_Performance', 'vw_Platform_Performance',
                       'vw_CustomerSegment_Performance', 'vw_Monthly_Performance')) <> 7
        BEGIN
            THROW 51001, 'One or more reporting views are missing.', 1;
        END;

        -- Report 1: the whole business
        SELECT * FROM vw_Executive_KPIs;

        -- Report 2: channels, cheapest first
        SELECT * FROM vw_Channel_Performance ORDER BY Cost_Per_Install;

        -- Report 3: campaigns, most installs first
        SELECT * FROM vw_Campaign_Performance ORDER BY Total_Installs DESC;

        -- Everything worked, so change RUNNING to SUCCESS
        UPDATE Analytics_Execution_Log
        SET End_Time = GETDATE(),
            Execution_Status = 'SUCCESS'
        WHERE Execution_ID = @Execution_ID;
    END TRY
    BEGIN CATCH
        -- Something broke, so change RUNNING to FAILED and save the reason
        UPDATE Analytics_Execution_Log
        SET End_Time = GETDATE(),
            Execution_Status = 'FAILED',
            Error_Message = ERROR_MESSAGE()
        WHERE Execution_ID = @Execution_ID;

        -- Pass the error on, so whoever ran the report sees it too
        THROW;
    END CATCH;
END
GO

-- 7.3.3 Run it twice
-- This is the one line the business would use. Running it twice adds two log lines and changes no numbers.
EXEC usp_Run_Analytics_Reporting;
EXEC usp_Run_Analytics_Reporting;
GO

-- 7.3.4 Make a separate procedure that always fails
-- It uses the same log steps, so we can test the error part without putting a test switch in the real one.
IF OBJECT_ID('usp_Test_Error_Log', 'P') IS NOT NULL
    DROP PROCEDURE usp_Test_Error_Log;
GO

CREATE PROCEDURE usp_Test_Error_Log AS
BEGIN
    DECLARE @Execution_ID INT;

    BEGIN TRY
        -- Write in the log that the report has started
        INSERT INTO Analytics_Execution_Log (Process_Name, Start_Time, Execution_Status)
        VALUES ('Error Test', GETDATE(), 'RUNNING');

        -- Remember the number of this log line, so we can update it later
        SET @Execution_ID = SCOPE_IDENTITY();

        -- Break it on purpose
        SELECT 1/0 AS Broken_On_Purpose;

        -- Everything worked, so change RUNNING to SUCCESS
        UPDATE Analytics_Execution_Log
        SET End_Time = GETDATE(),
            Execution_Status = 'SUCCESS'
        WHERE Execution_ID = @Execution_ID;
    END TRY
    BEGIN CATCH
        -- Something broke, so change RUNNING to FAILED and save the reason
        UPDATE Analytics_Execution_Log
        SET End_Time = GETDATE(),
            Execution_Status = 'FAILED',
            Error_Message = ERROR_MESSAGE()
        WHERE Execution_ID = @Execution_ID;

        -- Pass the error on, so whoever ran the report sees it too
        THROW;
    END CATCH;
END
GO

-- 7.3.5 Run the failing one, then delete it
-- The error it passes on is caught here and shown as a table, so the script can keep going.
BEGIN TRY
    EXEC usp_Test_Error_Log;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Error_Number,
           ERROR_MESSAGE() AS Error_Message;
END CATCH;

DROP PROCEDURE usp_Test_Error_Log;
GO

-- FINDING: Error 8134, "Divide by zero error encountered."

-- 7.3.6 Read the log
-- Newest first. It should say FAILED (the test), then SUCCESS and SUCCESS (the two real runs).
SELECT TOP 3
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM Analytics_Execution_Log
ORDER BY Execution_ID DESC;

-- 7.3.7 Check the log itself
-- Bad_Lines counts lines that never finished, or finished before they started. It should be 0.
SELECT
    COUNT(*) AS Total_Runs,
    SUM(CASE WHEN Execution_Status = 'SUCCESS' THEN 1 ELSE 0 END) AS Good_Runs,
    SUM(CASE WHEN Execution_Status = 'FAILED' THEN 1 ELSE 0 END) AS Failed_Runs,
    SUM(CASE WHEN Execution_Status = 'RUNNING' OR End_Time IS NULL OR End_Time < Start_Time
             THEN 1 ELSE 0 END) AS Bad_Lines
FROM Analytics_Execution_Log;


-- ------------------------------------------------------------
-- 7.4 THE FINAL RESULTS
-- ------------------------------------------------------------

-- 7.4.1 The headline numbers, checked against the README
-- PASS means this file, the README and the Power BI all agree.
SELECT
    *,
    CASE
        WHEN Total_Impressions = 2085345 AND Total_Clicks = 46786
         AND Total_Installs = 7887 AND Total_Registrations = 5652
         AND Total_Ad_Spend = 33450 THEN 'PASS'
        ELSE 'FAIL'
    END AS Matches_README
FROM vw_Executive_KPIs;

-- 7.4.2 The winners: most installs and cheapest installs
-- Three campaigns from each list, stacked with UNION ALL.
WITH Ranked_Campaigns AS (
    SELECT
        Campaign_Name,
        Marketing_Channel,
        Total_Installs,
        Cost_Per_Install,
        RANK() OVER (ORDER BY Total_Installs DESC) AS Install_Rank,
        RANK() OVER (ORDER BY Cost_Per_Install ASC) AS Cost_Rank
    FROM vw_Campaign_Performance
    WHERE Total_Installs > 0
)
SELECT 'Most Installs' AS List_Name, Install_Rank AS Place, Campaign_Name, Marketing_Channel, Total_Installs, Cost_Per_Install
FROM Ranked_Campaigns
WHERE Install_Rank <= 3
UNION ALL
SELECT 'Cheapest Installs', Cost_Rank, Campaign_Name, Marketing_Channel, Total_Installs, Cost_Per_Install
FROM Ranked_Campaigns
WHERE Cost_Rank <= 3
ORDER BY List_Name, Place;

-- FINDING: Google Visitor Retarget is the only campaign on both lists.
--          Perth Creator Collab is cheap (A$2.32) but small (98 installs), so test it with more money before trusting it.


-- ------------------------------------------------------------
-- 7.5 EXPORT
-- ------------------------------------------------------------

-- 7.5.1 Is everything there?
-- Lists the seven views, the procedure and the log table. All nine should be here before you hand the work over.
SELECT name AS Object_Name, type_desc AS Object_Type, create_date AS Created
FROM sys.objects
WHERE name IN ('vw_Executive_KPIs', 'vw_Campaign_Performance', 'vw_Channel_Performance',
               'vw_Geography_Performance', 'vw_Platform_Performance',
               'vw_CustomerSegment_Performance', 'vw_Monthly_Performance',
               'usp_Run_Analytics_Reporting', 'Analytics_Execution_Log')
ORDER BY type_desc, name;

SELECT COUNT(*) AS Objects_Found,
       CASE WHEN COUNT(*) = 9 THEN 'PASS' ELSE 'FAIL' END AS Result
FROM sys.objects
WHERE name IN ('vw_Executive_KPIs', 'vw_Campaign_Performance', 'vw_Channel_Performance',
               'vw_Geography_Performance', 'vw_Platform_Performance',
               'vw_CustomerSegment_Performance', 'vw_Monthly_Performance',
               'usp_Run_Analytics_Reporting', 'Analytics_Execution_Log');

-- 7.5.2 The seven final tables
-- Run each one, right-click the result, and choose "Save Results As" to get a CSV file.
SELECT * FROM vw_Executive_KPIs;
SELECT * FROM vw_Campaign_Performance ORDER BY Total_Installs DESC;
SELECT * FROM vw_Channel_Performance ORDER BY Total_Installs DESC;
SELECT * FROM vw_Geography_Performance ORDER BY Total_Installs DESC;
SELECT * FROM vw_Platform_Performance ORDER BY Total_Installs DESC;
SELECT * FROM vw_CustomerSegment_Performance ORDER BY Total_Registrations DESC;
SELECT * FROM vw_Monthly_Performance ORDER BY Month;

-- 7.5.3 The full log
-- Every run ever made, oldest first. Save this one as a CSV too.
SELECT
    Execution_ID,
    Process_Name,
    Start_Time,
    End_Time,
    Execution_Status,
    Error_Message
FROM Analytics_Execution_Log
ORDER BY Execution_ID;


-- ============================================================
-- WHAT WE FOUND AND WHAT TO DO
-- ============================================================

-- FINDINGS
-- 1. Paid Search gives half the installs for just over a quarter of the money (A$2.35 each).
-- 2. Paid Video is the worst value (A$14.50 each).
-- 3. Four expensive campaigns took 34% of the money and gave 12% of the installs.
-- 4. Android is cheaper than iOS (A$4.03 against A$4.56).
-- 5. Only 16.86% of clicks become installs. This is where most people are lost.
-- 6. We don't know who 679 of the 5,652 sign-ups are (12.01%).

-- WHAT TO DO
-- 1. Move A$1,000 from Paid Video to Paid Search as a test, and watch the cost per install.
-- 2. Give Google Visitor Retarget and Game Search a little more money, one step at a time.
-- 3. Look at the app store page, because people click but don't install.
-- 4. Ask new players one question at sign-up, so fewer end up as Unknown.
-- 5. Check these numbers every month with: EXEC usp_Run_Analytics_Reporting;

-- WHAT THIS DATA CAN'T TELL US
-- It's synthetic data, so the results show the method, not real money earned.
-- It has no revenue, so we know what a player costs but not what a player is worth.
-- Costs may rise when you spend more on a channel. Only a real test can show that.
