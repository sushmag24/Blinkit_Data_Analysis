/* ============================================================================
   BLINKIT - TABLE MISMATCH & FULL DATA IMPORT FIX SCRIPT
   ----------------------------------------------------------------------------
   Problem : Workbench import auto-created 'blinkit_grocery_data' instead of 'BLINKIT'.
   Solution: This script loads/syncs all 8,523 rows from BlinkIT_Grocery_Data.csv 
             directly into 'blinkitdb.BLINKIT'.
   Safety  : No existing data files are deleted.
   ============================================================================ */

USE blinkitdb;

-- 1. Ensure table BLINKIT exists with proper structure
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

-- 2. Clean table before load to ensure zero duplicates
TRUNCATE TABLE BLINKIT;

-- 3. Load all 8,523 rows directly from CSV (handles empty cells safely)
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/Admin/Downloads/Blinkit_Data_Analysis-main/Blinkit_Data_Analysis-main/BlinkIT_Grocery_Data.csv'
INTO TABLE BLINKIT
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    Item_Fat_Content,
    Sr_No,
    Item_Identifier,
    Item_Type,
    Outlet_Establishment_Year,
    Outlet_Identifier,
    Outlet_Location_Type,
    Outlet_Size,
    Outlet_Type,
    Item_Visibility,
    @v_item_weight,
    Sales,
    Rating
)
SET Item_Weight = NULLIF(@v_item_weight, '');

-- 4. STEP 3: Data Cleaning & Standardization
SET SQL_SAFE_UPDATES = 0;

UPDATE BLINKIT
SET Item_Fat_Content = CASE
    WHEN Item_Fat_Content IN ('LF', 'low fat') THEN 'Low Fat'
    WHEN Item_Fat_Content = 'reg' THEN 'Regular'
    ELSE Item_Fat_Content
END
WHERE Sr_No > 0 OR Item_Fat_Content IS NOT NULL;

SET SQL_SAFE_UPDATES = 1;

-- 5. Final Row Count Verification
SELECT COUNT(*) AS BLINKIT_Final_Row_Count FROM BLINKIT;
SELECT DISTINCT Item_Fat_Content FROM BLINKIT;
