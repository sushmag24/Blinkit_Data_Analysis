/* ============================================================================
   BLINKIT GROCERY DATA ANALYSIS - SQL SCRIPTS FOR MYSQL WORKBENCH
   ----------------------------------------------------------------------------
   Database System : MySQL 8.0+ / MySQL Workbench Compatible
   Database Name   : blinkitdb
   Project Level   : Moderate / Fresher Data Analyst Portfolio
   Description     : Business Intelligence & KPI Analysis for Blinkit Dataset
   ============================================================================ */

-- ----------------------------------------------------------------------------
-- STEP 1: DATABASE & TABLE CREATION
-- Note: Strictly targets 'blinkitdb' to ensure zero impact on other databases.
-- ----------------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS blinkitdb;
USE blinkitdb;

CREATE TABLE IF NOT EXISTS BLINKIT (
    Item_Fat_Content          VARCHAR(20),
    Sr_No                     INT,
    Item_Identifier           VARCHAR(20),
    Item_Type                 VARCHAR(50),
    Outlet_Establishment_Year INT,
    Outlet_Identifier         VARCHAR(20),
    Outlet_Location_Type      VARCHAR(20),
    Outlet_Size               VARCHAR(20),
    Outlet_Type               VARCHAR(30),
    Item_Visibility           DECIMAL(10,6),
    Item_Weight               DECIMAL(10,3),
    Sales                     DECIMAL(10,4),
    Rating                    DECIMAL(4,2)
);

-- ----------------------------------------------------------------------------
-- STEP 2: DATA LOADING IN MYSQL WORKBENCH
-- Option A (Recommended): Use MySQL Workbench Table Data Import Wizard
--   1. Right-click on 'BLINKIT' table under 'blinkitdb' in Schema Navigator.
--   2. Select 'Table Data Import Wizard'.
--   3. Browse and select your 'BlinkIT_Grocery_Data.csv' file.
--   4. Match column names and click Next to complete import.
--
-- Option B: Command-Line / LOAD DATA Statement (Adjust file path as needed)
--   LOAD DATA LOCAL INFILE 'C:/path/to/BlinkIT_Grocery_Data.csv'
--   INTO TABLE BLINKIT
--   FIELDS TERMINATED BY ',' ENCLOSED BY '"'
--   LINES TERMINATED BY '\n'
--   IGNORE 1 ROWS;
-- ----------------------------------------------------------------------------


-- ----------------------------------------------------------------------------
-- STEP 3: DATA CLEANING & STANDARDIZATION
-- Business Need: Clean inconsistent category names in Item_Fat_Content column.
-- Safe Update Fix: 'SET SQL_SAFE_UPDATES = 0;' prevents MySQL Workbench Error 1175.
-- ----------------------------------------------------------------------------

-- Disable safe update mode temporarily to allow category update
SET SQL_SAFE_UPDATES = 0;

UPDATE BLINKIT
SET Item_Fat_Content = CASE
    WHEN Item_Fat_Content IN ('LF', 'low fat') THEN 'Low Fat'
    WHEN Item_Fat_Content = 'reg' THEN 'Regular'
    ELSE Item_Fat_Content
END
WHERE Sr_No > 0 OR Item_Fat_Content IS NOT NULL;

-- Re-enable safe update mode
SET SQL_SAFE_UPDATES = 1;

-- Verification of Data Cleaning
SELECT DISTINCT Item_Fat_Content FROM BLINKIT;


-- ============================================================================
-- STEP 4: MEANINGFUL BUSINESS QUERIES (10 QUERIES INCLUDING CTE)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- QUERY 1: Overall Executive KPIs
-- Business Question: What are the overall key metrics (Total Revenue, Avg Revenue per Item, Total Items Sold, and Avg Customer Rating)?
-- ----------------------------------------------------------------------------
SELECT 
    CAST(SUM(Sales) AS DECIMAL(12,2))              AS Total_Sales,
    CAST(SUM(Sales) / 1000000.0 AS DECIMAL(10,2))  AS Total_Sales_Millions,
    CAST(AVG(Sales) AS DECIMAL(10,2))              AS Average_Sales,
    COUNT(*)                                       AS Number_Of_Items_Sold,
    CAST(AVG(Rating) AS DECIMAL(4,2))              AS Average_Rating
FROM BLINKIT;


-- ----------------------------------------------------------------------------
-- QUERY 2: Revenue & Sales Metrics by Item Fat Content
-- Business Question: How does customer demand and revenue compare between Low Fat and Regular products?
-- ----------------------------------------------------------------------------
SELECT 
    Item_Fat_Content,
    CAST(SUM(Sales) AS DECIMAL(10,2))             AS Total_Sales,
    CAST(AVG(Sales) AS DECIMAL(10,2))             AS Average_Sales,
    COUNT(*)                                      AS Number_Of_Items,
    CAST(AVG(Rating) AS DECIMAL(4,2))             AS Average_Rating
FROM BLINKIT
GROUP BY Item_Fat_Content
ORDER BY Total_Sales DESC;


-- ----------------------------------------------------------------------------
-- QUERY 3: Top Revenue Product Categories (Item Type Breakdown)
-- Business Question: Which product categories generate the highest total revenue for Blinkit?
-- ----------------------------------------------------------------------------
SELECT 
    Item_Type,
    CAST(SUM(Sales) AS DECIMAL(10,2))             AS Total_Sales,
    CAST(AVG(Sales) AS DECIMAL(10,2))             AS Average_Sales,
    COUNT(*)                                      AS Number_Of_Items,
    CAST(AVG(Rating) AS DECIMAL(4,2))             AS Average_Rating
FROM BLINKIT
GROUP BY Item_Type
ORDER BY Total_Sales DESC;


-- ----------------------------------------------------------------------------
-- QUERY 4: Outlet Type Performance & Revenue Share Percentage
-- Business Question: What is the sales volume, average sale, and revenue share percentage across different outlet types?
-- ----------------------------------------------------------------------------
SELECT 
    Outlet_Type,
    CAST(SUM(Sales) AS DECIMAL(10,2))                                      AS Total_Sales,
    CAST((SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER()) AS DECIMAL(10,2))   AS Revenue_Share_Pct,
    CAST(AVG(Sales) AS DECIMAL(10,2))                                      AS Average_Sales,
    COUNT(*)                                                               AS Number_Of_Items,
    CAST(AVG(Rating) AS DECIMAL(4,2))                                      AS Average_Rating
FROM BLINKIT
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC;


-- ----------------------------------------------------------------------------
-- QUERY 5: Revenue Distribution by Outlet Size
-- Business Question: How does store capacity/size (Medium, Small, High) impact total sales performance?
-- ----------------------------------------------------------------------------
SELECT 
    Outlet_Size,
    CAST(SUM(Sales) AS DECIMAL(10,2))                                      AS Total_Sales,
    CAST((SUM(Sales) * 100.0 / SUM(SUM(Sales)) OVER()) AS DECIMAL(10,2))   AS Revenue_Share_Pct,
    COUNT(*)                                                               AS Number_Of_Items,
    CAST(AVG(Sales) AS DECIMAL(10,2))                                      AS Average_Sales
FROM BLINKIT
GROUP BY Outlet_Size
ORDER BY Total_Sales DESC;


-- ----------------------------------------------------------------------------
-- QUERY 6: Geographic Performance by Location Tier
-- Business Question: What is the geographic distribution of sales across Tier 1, Tier 2, and Tier 3 cities?
-- ----------------------------------------------------------------------------
SELECT 
    Outlet_Location_Type,
    CAST(SUM(Sales) AS DECIMAL(10,2))             AS Total_Sales,
    CAST(AVG(Sales) AS DECIMAL(10,2))             AS Average_Sales,
    COUNT(*)                                      AS Number_Of_Items,
    CAST(AVG(Rating) AS DECIMAL(4,2))             AS Average_Rating
FROM BLINKIT
GROUP BY Outlet_Location_Type
ORDER BY Total_Sales DESC;


-- ----------------------------------------------------------------------------
-- QUERY 7: Impact of Outlet Establishment Year on Performance
-- Business Question: Does store vintage (establishment year) correlate with sales growth or customer rating?
-- ----------------------------------------------------------------------------
SELECT 
    Outlet_Establishment_Year,
    CAST(SUM(Sales) AS DECIMAL(10,2))             AS Total_Sales,
    CAST(AVG(Sales) AS DECIMAL(10,2))             AS Average_Sales,
    COUNT(*)                                      AS Number_Of_Items,
    CAST(AVG(Rating) AS DECIMAL(4,2))             AS Average_Rating
FROM BLINKIT
GROUP BY Outlet_Establishment_Year
ORDER BY Outlet_Establishment_Year ASC;


-- ----------------------------------------------------------------------------
-- QUERY 8: High Customer Satisfaction Product Categories (Rating >= 4.5)
-- Business Question: What are the top product categories among highly-rated purchases (Rating >= 4.5)?
-- ----------------------------------------------------------------------------
SELECT 
    Item_Type,
    COUNT(*)                                      AS High_Rated_Items_Count,
    CAST(SUM(Sales) AS DECIMAL(10,2))             AS Total_Sales,
    CAST(AVG(Rating) AS DECIMAL(4,2))             AS Avg_Rating
FROM BLINKIT
WHERE Rating >= 4.5
GROUP BY Item_Type
ORDER BY High_Rated_Items_Count DESC;


-- ----------------------------------------------------------------------------
-- QUERY 9: Fat Content Revenue Breakdown Across Location Tiers (Conditional Aggregation)
-- Business Question: How do customer preferences for Low Fat vs Regular items vary across location tiers?
-- ----------------------------------------------------------------------------
SELECT 
    Outlet_Location_Type,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Low Fat' THEN Sales ELSE 0 END) AS DECIMAL(10,2)) AS Low_Fat_Sales,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Regular' THEN Sales ELSE 0 END) AS DECIMAL(10,2)) AS Regular_Sales,
    CAST(SUM(Sales) AS DECIMAL(10,2))                                                        AS Total_Sales
FROM BLINKIT
GROUP BY Outlet_Location_Type
ORDER BY Outlet_Location_Type;


-- ----------------------------------------------------------------------------
-- QUERY 10: Store-Level Revenue Ranking & Performance Summary (Using CTE)
-- Business Question: How do individual stores rank in total sales contribution and item volume?
-- ----------------------------------------------------------------------------
WITH Outlet_Summary AS (
    SELECT 
        Outlet_Identifier,
        Outlet_Type,
        Outlet_Location_Type,
        Outlet_Size,
        COUNT(*)                                      AS Total_Items,
        SUM(Sales)                                    AS Raw_Total_Sales,
        AVG(Sales)                                    AS Raw_Avg_Sales,
        AVG(Rating)                                   AS Raw_Avg_Rating
    FROM BLINKIT
    GROUP BY Outlet_Identifier, Outlet_Type, Outlet_Location_Type, Outlet_Size
)
SELECT 
    Outlet_Identifier,
    Outlet_Type,
    Outlet_Location_Type,
    Outlet_Size,
    Total_Items,
    CAST(Raw_Total_Sales AS DECIMAL(10,2))        AS Total_Sales,
    CAST(Raw_Avg_Sales AS DECIMAL(10,2))          AS Avg_Sales,
    CAST(Raw_Avg_Rating AS DECIMAL(4,2))          AS Avg_Rating,
    DENSE_RANK() OVER (ORDER BY Raw_Total_Sales DESC) AS Revenue_Rank
FROM Outlet_Summary
ORDER BY Revenue_Rank ASC;

-- ============================================================================
-- END OF SQL SCRIPT
-- ============================================================================
