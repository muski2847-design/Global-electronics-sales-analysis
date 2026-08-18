-- =========================================================
-- GLOBAL ELECTRONICS RETAILER - TRANSFORM & LOAD
-- Step 3: Run this AFTER importing all 5 CSVs into the
-- staging tables (stg_customers, stg_products, stg_stores,
-- stg_exchange_rates, stg_sales) via phpMyAdmin's Import tab.
--
-- IMPORTANT: Load order matters because of foreign keys.
-- Customers, Products, Stores must be loaded BEFORE Sales.
-- =========================================================

USE global_electronics;

-- ---------------------------------------------------------
-- 1. CUSTOMERS
-- ---------------------------------------------------------
INSERT INTO customers (CustomerKey, Gender, Name, City, StateCode, State, ZipCode, Country, Continent, Birthday)
SELECT
    CAST(CustomerKey AS UNSIGNED),
    Gender,
    Name,
    City,
    StateCode,
    State,
    ZipCode,
    Country,
    Continent,
    STR_TO_DATE(Birthday, '%m/%d/%Y')
FROM stg_customers;

-- ---------------------------------------------------------
-- 2. PRODUCTS  (strip "$" and spaces from price columns)
-- ---------------------------------------------------------
INSERT INTO products (ProductKey, ProductName, Brand, Color, UnitCostUSD, UnitPriceUSD, SubcategoryKey, Subcategory, CategoryKey, Category)
SELECT
    CAST(ProductKey AS UNSIGNED),
    ProductName,
    Brand,
    Color,
    CAST(REPLACE(REPLACE(TRIM(UnitCostUSD), '$', ''), ',', '') AS DECIMAL(10,2)),
    CAST(REPLACE(REPLACE(TRIM(UnitPriceUSD), '$', ''), ',', '') AS DECIMAL(10,2)),
    SubcategoryKey,
    Subcategory,
    CategoryKey,
    Category
FROM stg_products;

-- ---------------------------------------------------------
-- 3. STORES  (SquareMeters is blank for the Online store -> NULL)
-- ---------------------------------------------------------
INSERT INTO stores (StoreKey, Country, State, SquareMeters, OpenDate)
SELECT
    CAST(StoreKey AS UNSIGNED),
    Country,
    State,
    NULLIF(SquareMeters, ''),
    STR_TO_DATE(OpenDate, '%m/%d/%Y')
FROM stg_stores;

-- ---------------------------------------------------------
-- 4. EXCHANGE RATES
-- ---------------------------------------------------------
INSERT INTO exchange_rates (RateDate, Currency, Exchange)
SELECT
    STR_TO_DATE(RateDate, '%m/%d/%Y'),
    Currency,
    CAST(Exchange AS DECIMAL(10,4))
FROM stg_exchange_rates;

-- ---------------------------------------------------------
-- 5. SALES  (DeliveryDate can be blank -> NULL)
-- ---------------------------------------------------------
INSERT INTO sales (OrderNumber, LineItem, OrderDate, DeliveryDate, CustomerKey, StoreKey, ProductKey, Quantity, CurrencyCode)
SELECT
    CAST(OrderNumber AS UNSIGNED),
    CAST(LineItem AS UNSIGNED),
    STR_TO_DATE(OrderDate, '%m/%d/%Y'),
    CASE WHEN DeliveryDate = '' THEN NULL ELSE STR_TO_DATE(DeliveryDate, '%m/%d/%Y') END,
    CAST(CustomerKey AS UNSIGNED),
    CAST(StoreKey AS UNSIGNED),
    CAST(ProductKey AS UNSIGNED),
    CAST(Quantity AS UNSIGNED),
    CurrencyCode
FROM stg_sales;

-- ---------------------------------------------------------
-- 6. QUICK SANITY CHECKS (run these to confirm row counts match)
-- Expected: customers ~15266, products ~2517, stores 68,
-- exchange_rates ~11215, sales ~62884  (minus 1 for header row)
-- ---------------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'stores', COUNT(*) FROM stores
UNION ALL SELECT 'exchange_rates', COUNT(*) FROM exchange_rates
UNION ALL SELECT 'sales', COUNT(*) FROM sales;

-- ---------------------------------------------------------
-- 7. CLEANUP: once counts look correct, drop staging tables
-- (Run this separately, only after verifying step 6 output)
-- ---------------------------------------------------------
-- DROP TABLE stg_customers, stg_products, stg_stores, stg_exchange_rates, stg_sales;
