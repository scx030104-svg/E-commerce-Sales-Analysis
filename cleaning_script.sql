-- ==========================================
-- Step 0: Database & Table Creation (建库与建表)
-- ==========================================
CREATE DATABASE IF NOT EXISTS messy_db;
USE messy_db;

-- Create raw table with all VARCHAR to avoid import errors
-- (创建原始表，全部设为字符串类型，防止导入报错)
CREATE TABLE messy_orders (
    Order_ID VARCHAR(255),
    Customer_ID VARCHAR(255),
    Order_Date VARCHAR(255),
    Product_Category VARCHAR(255),
    Product_Name VARCHAR(255),
    Quantity VARCHAR(255),
    Unit_Price_USD VARCHAR(255),
    Discount_Percent VARCHAR(255),
    Payment_Method VARCHAR(255),
    Shipping_City VARCHAR(255),
    Country VARCHAR(255),
    Order_Status VARCHAR(255),
    Customer_Rating VARCHAR(255)
);

-- ==========================================
-- Step 1: Text Standardization (文本归一化)
-- ==========================================

-- 1.1 Standardize Payment Methods (统一支付方式)
-- Merge variants like 'NetBanking' -> 'Net Banking', 'DEBIT CARD' -> 'Card'
UPDATE messy_orders 
SET Payment_Method = CASE
    WHEN UPPER(Payment_Method) LIKE '%NET%' THEN 'Net Banking'
    WHEN UPPER(Payment_Method) LIKE '%CARD%' THEN 'Card'
    WHEN UPPER(Payment_Method) LIKE '%PAY%' THEN 'PayPal'
    WHEN UPPER(Payment_Method) LIKE '%CASH%' OR UPPER(Payment_Method) LIKE '%COD%' THEN 'Cash on Delivery'
    WHEN UPPER(Payment_Method) LIKE '%UPI%' THEN 'UPI'
    ELSE Payment_Method
END;

-- Handle specific variant 'U.P.I' (处理特定的缩写变体)
UPDATE messy_orders 
SET Payment_Method = 'UPI' 
WHERE REPLACE(UPPER(Payment_Method),'.','') = 'UPI';

-- 1.2 Standardize Country Names (统一国家名称)
UPDATE messy_orders 
SET Country = CASE
    WHEN UPPER(Country) IN ('UK', 'U.K.', 'UNITED KINGDOM') THEN 'UK'
    WHEN UPPER(Country) IN ('CA', 'CANADA') THEN 'Canada'
    WHEN UPPER(Country) IN ('USA', 'U.S.A', 'US', 'UNITED STATES') THEN 'USA'
    WHEN UPPER(Country) IN ('AU', 'AUSTRALIA') THEN 'Australia'
    WHEN UPPER(Country) IN ('IN', 'INDIA') THEN 'India'
    WHEN UPPER(Country) IN ('DE', 'GERMANY') THEN 'Germany'
    WHEN UPPER(Country) IN ('UAE', 'U.A.E') THEN 'UAE'
    ELSE Country
END;

-- 1.3 Clean Shipping City (清洗城市名称)
UPDATE messy_orders
SET Shipping_City = 'Unknown'
WHERE Shipping_City IS NULL OR Shipping_City = '';

UPDATE messy_orders
SET Shipping_City = TRIM(Shipping_City);

-- ==========================================
-- Step 2: Handle Missing Values & Data Types (缺失值处理与数据类型转换)
-- ==========================================

-- 2.1 Clean and Convert Discount_Percent (清洗并转换折扣列)
-- Fill NULLs, empty strings, and invalid characters with '0'
UPDATE messy_orders
SET Discount_Percent = '0'
WHERE Discount_Percent IS NULL
   OR TRIM(Discount_Percent) = ''
   OR Discount_Percent NOT REGEXP '^[0-9.]+$';

ALTER TABLE messy_orders MODIFY COLUMN Discount_Percent DECIMAL(5,2);

-- 2.2 Convert Quantity and Unit Price (转换数量与单价为数值类型)
ALTER TABLE messy_orders MODIFY COLUMN Quantity INT;
ALTER TABLE messy_orders MODIFY COLUMN Unit_Price_USD DECIMAL(10,2);

-- ==========================================
-- Step 3: Date Standardization (日期标准化)
-- ==========================================

-- 3.1 Add a clean date column (新增标准日期列)
ALTER TABLE messy_orders ADD COLUMN Clean_Order_Date DATE;

-- 3.2 Parse 4 different date formats using REGEXP (利用正则修复4种不同格式的日期)
UPDATE messy_orders 
SET Clean_Order_Date = CASE
    -- Format 1: '17 Jun 2024' (English Month)
    WHEN Order_Date LIKE '%[A-Za-z]%' THEN STR_TO_DATE(Order_Date, '%d %b %Y')
    -- Format 2: '10-15-2024' (US format)
    WHEN Order_Date REGEXP '^[0-9]{2}-[0-9]{2}-[0-9]{4}$' THEN STR_TO_DATE(Order_Date, '%m-%d-%Y')
    -- Format 3: '16/10/2025' (EU format)
    WHEN Order_Date REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$' THEN STR_TO_DATE(Order_Date, '%d/%m/%Y')
    -- Format 4: '2026-04-03' (Standard format)
    WHEN Order_Date REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN STR_TO_DATE(Order_Date, '%Y-%m-%d')
    ELSE NULL
END;

-- 3.3 Handle remaining date formats like '2026/01/29' (处理遗留的 YYYY/MM/DD 格式)
UPDATE messy_orders
SET Clean_Order_Date = STR_TO_DATE(Order_Date, '%Y/%m/%d')
WHERE Clean_Order_Date IS NULL
  AND Order_Date REGEXP '^[0-9]{4}/[0-9]{2}/[0-9]{2}$';

-- ==========================================
-- Step 4: Deduplication (重复值处理)
-- ==========================================

-- 4.1 Add temporary Auto-Increment ID to act as a unique identifier
-- (添加临时自增主键，用于精准定位删除多余行)
ALTER TABLE messy_orders ADD COLUMN temp_id INT AUTO_INCREMENT PRIMARY KEY;

-- 4.2 Delete duplicates: Keep the record with the smallest temp_id
-- (删除重复记录：比对核心业务字段，保留 ID 最小的那条)
DELETE m1
FROM messy_orders m1
INNER JOIN messy_orders m2
WHERE
    m1.Order_ID = m2.Order_ID
    AND m1.Customer_ID = m2.Customer_ID
    AND m1.Product_Name = m2.Product_Name
    AND m1.Quantity = m2.Quantity
    AND m1.Unit_Price_USD = m2.Unit_Price_USD
    AND m1.temp_id > m2.temp_id;

-- 4.3 Remove the temporary ID column (删除临时裁判员)
ALTER TABLE messy_orders DROP COLUMN temp_id;

-- ==========================================
-- Step 5: Feature Engineering (特征工程与派生指标)
-- ==========================================

-- 5.1 Calculate Actual Revenue (Total Amount)
-- (计算真实销售额：数量 × 单价 × 折扣)
ALTER TABLE messy_orders ADD COLUMN Total_price DECIMAL(10,2);

UPDATE messy_orders 
SET Total_price = ROUND(Quantity * Unit_Price_USD * (1 - Discount_Percent / 100), 2);

-- Verification: Check data quality after cleaning
-- (数据质量体检：查验清洗后是否还有缺失值)
SELECT 
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Clean_Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Date,
    SUM(CASE WHEN Country IS NULL OR Country = '' THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN Shipping_City IS NULL OR Shipping_City = '' THEN 1 ELSE 0 END) AS Missing_City,
    SUM(CASE WHEN Total_price IS NULL THEN 1 ELSE 0 END) AS Missing_Revenue
FROM messy_orders;