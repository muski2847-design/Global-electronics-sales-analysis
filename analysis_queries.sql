-- =========================================================
-- GLOBAL ELECTRONICS RETAILER - ANALYSIS QUERIES
-- Run these against the final tables (customers, products,
-- stores, exchange_rates, sales) after setup + transform.
-- =========================================================

USE global_electronics;

-- ---------------------------------------------------------
-- 1. TOTAL REVENUE, COST, PROFIT & MARGIN (overall)
-- ---------------------------------------------------------
SELECT
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Total_Revenue,
    ROUND(SUM(s.Quantity * p.UnitCostUSD), 2) AS Total_Cost,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)), 2) AS Total_Profit,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)) / SUM(s.Quantity * p.UnitPriceUSD) * 100, 2) AS Profit_Margin_Pct
FROM sales s
JOIN products p ON s.ProductKey = p.ProductKey;

-- ---------------------------------------------------------
-- 2. TOP 10 PRODUCTS BY REVENUE
-- ---------------------------------------------------------
SELECT
    p.ProductName,
    p.Category,
    p.Brand,
    SUM(s.Quantity) AS Units_Sold,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Revenue
FROM sales s
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY p.ProductKey, p.ProductName, p.Category, p.Brand
ORDER BY Revenue DESC
LIMIT 10;

-- ---------------------------------------------------------
-- 3. REVENUE & PROFIT BY CATEGORY
-- ---------------------------------------------------------
SELECT
    p.Category,
    COUNT(DISTINCT s.OrderNumber) AS Total_Orders,
    SUM(s.Quantity) AS Units_Sold,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Revenue,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)), 2) AS Profit,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)) / SUM(s.Quantity * p.UnitPriceUSD) * 100, 2) AS Margin_Pct
FROM sales s
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY p.Category
ORDER BY Revenue DESC;

-- ---------------------------------------------------------
-- 4. TOP 10 CUSTOMERS BY REVENUE
-- ---------------------------------------------------------
SELECT
    c.CustomerKey,
    c.Name,
    c.Country,
    COUNT(DISTINCT s.OrderNumber) AS Total_Orders,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Revenue
FROM sales s
JOIN customers c ON s.CustomerKey = c.CustomerKey
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY c.CustomerKey, c.Name, c.Country
ORDER BY Revenue DESC
LIMIT 10;

-- ---------------------------------------------------------
-- 5. YEARLY REVENUE TREND
-- ---------------------------------------------------------
SELECT
    YEAR(s.OrderDate) AS Sales_Year,
    COUNT(DISTINCT s.OrderNumber) AS Total_Orders,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Revenue,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)), 2) AS Profit
FROM sales s
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY YEAR(s.OrderDate)
ORDER BY Sales_Year;

-- ---------------------------------------------------------
-- 6. YEAR-OVER-YEAR REVENUE GROWTH (window function: LAG)
-- ---------------------------------------------------------
SELECT
    Sales_Year,
    Revenue,
    LAG(Revenue) OVER (ORDER BY Sales_Year) AS Prev_Year_Revenue,
    ROUND(
        (Revenue - LAG(Revenue) OVER (ORDER BY Sales_Year))
        / LAG(Revenue) OVER (ORDER BY Sales_Year) * 100
    , 2) AS YoY_Growth_Pct
FROM (
    SELECT
        YEAR(s.OrderDate) AS Sales_Year,
        SUM(s.Quantity * p.UnitPriceUSD) AS Revenue
    FROM sales s
    JOIN products p ON s.ProductKey = p.ProductKey
    GROUP BY YEAR(s.OrderDate)
) AS yearly_data
ORDER BY Sales_Year;

-- ---------------------------------------------------------
-- 7. CUSTOMER RFM (Recency, Frequency, Monetary) BASE
-- Reference date = 2021-02-20 (last order date in dataset)
-- ---------------------------------------------------------
SELECT
    c.CustomerKey,
    c.Name,
    c.Country,
    DATEDIFF('2021-02-20', MAX(s.OrderDate)) AS Recency_Days,
    COUNT(DISTINCT s.OrderNumber) AS Frequency,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Monetary_Value
FROM sales s
JOIN customers c ON s.CustomerKey = c.CustomerKey
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY c.CustomerKey, c.Name, c.Country
ORDER BY Monetary_Value DESC;

-- ---------------------------------------------------------
-- 8. RFM CUSTOMER SEGMENTS (rule-based classification)
-- ---------------------------------------------------------
SELECT
    CustomerKey,
    Name,
    Country,
    Recency_Days,
    Frequency,
    Monetary_Value,
    CASE
        WHEN Recency_Days <= 90 AND Frequency >= 5 THEN 'Champions'
        WHEN Recency_Days <= 180 AND Frequency >= 3 THEN 'Loyal Customers'
        WHEN Recency_Days <= 90 AND Frequency < 3 THEN 'Recent Customers'
        WHEN Recency_Days > 365 AND Monetary_Value > 20000 THEN 'At Risk (High Value)'
        WHEN Recency_Days > 365 THEN 'Lost Customers'
        ELSE 'Needs Attention'
    END AS Customer_Segment
FROM (
    SELECT
        c.CustomerKey,
        c.Name,
        c.Country,
        DATEDIFF('2021-02-20', MAX(s.OrderDate)) AS Recency_Days,
        COUNT(DISTINCT s.OrderNumber) AS Frequency,
        ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Monetary_Value
    FROM sales s
    JOIN customers c ON s.CustomerKey = c.CustomerKey
    JOIN products p ON s.ProductKey = p.ProductKey
    GROUP BY c.CustomerKey, c.Name, c.Country
) AS rfm_base
ORDER BY Monetary_Value DESC;

-- ---------------------------------------------------------
-- 9. SEGMENT SUMMARY (count of customers per segment)
-- ---------------------------------------------------------
SELECT
    Customer_Segment,
    COUNT(*) AS Num_Customers,
    ROUND(AVG(Monetary_Value), 2) AS Avg_Spend,
    ROUND(SUM(Monetary_Value), 2) AS Total_Segment_Revenue
FROM (
    SELECT
        c.CustomerKey,
        DATEDIFF('2021-02-20', MAX(s.OrderDate)) AS Recency_Days,
        COUNT(DISTINCT s.OrderNumber) AS Frequency,
        SUM(s.Quantity * p.UnitPriceUSD) AS Monetary_Value,
        CASE
            WHEN DATEDIFF('2021-02-20', MAX(s.OrderDate)) <= 90 AND COUNT(DISTINCT s.OrderNumber) >= 5 THEN 'Champions'
            WHEN DATEDIFF('2021-02-20', MAX(s.OrderDate)) <= 180 AND COUNT(DISTINCT s.OrderNumber) >= 3 THEN 'Loyal Customers'
            WHEN DATEDIFF('2021-02-20', MAX(s.OrderDate)) <= 90 AND COUNT(DISTINCT s.OrderNumber) < 3 THEN 'Recent Customers'
            WHEN DATEDIFF('2021-02-20', MAX(s.OrderDate)) > 365 AND SUM(s.Quantity * p.UnitPriceUSD) > 20000 THEN 'At Risk (High Value)'
            WHEN DATEDIFF('2021-02-20', MAX(s.OrderDate)) > 365 THEN 'Lost Customers'
            ELSE 'Needs Attention'
        END AS Customer_Segment
    FROM sales s
    JOIN customers c ON s.CustomerKey = c.CustomerKey
    JOIN products p ON s.ProductKey = p.ProductKey
    GROUP BY c.CustomerKey
) AS rfm_full
GROUP BY Customer_Segment
ORDER BY Num_Customers DESC;

-- ---------------------------------------------------------
-- 10. REVENUE BY COUNTRY (store location wise)
-- ---------------------------------------------------------
SELECT
    st.Country,
    COUNT(DISTINCT s.OrderNumber) AS Total_Orders,
    SUM(s.Quantity) AS Units_Sold,
    ROUND(SUM(s.Quantity * p.UnitPriceUSD), 2) AS Revenue,
    ROUND(SUM(s.Quantity * (p.UnitPriceUSD - p.UnitCostUSD)), 2) AS Profit
FROM sales s
JOIN stores st ON s.StoreKey = st.StoreKey
JOIN products p ON s.ProductKey = p.ProductKey
GROUP BY st.Country
ORDER BY Revenue DESC;
