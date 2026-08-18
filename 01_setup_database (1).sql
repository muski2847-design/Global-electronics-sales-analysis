-- =========================================================
-- GLOBAL ELECTRONICS RETAILER - DATABASE SETUP
-- Step 1: Run this file FIRST in phpMyAdmin (SQL tab)
-- =========================================================

CREATE DATABASE IF NOT EXISTS global_electronics
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE global_electronics;

-- =========================================================
-- SECTION 1: STAGING TABLES (raw import - everything as TEXT)
-- These match the CSV column order exactly.
-- We import CSVs into these first, then clean the data.
-- =========================================================

CREATE TABLE stg_customers (
    CustomerKey VARCHAR(20),
    Gender      VARCHAR(20),
    Name        VARCHAR(255),
    City        VARCHAR(100),
    StateCode   VARCHAR(20),
    State       VARCHAR(100),
    ZipCode     VARCHAR(20),
    Country     VARCHAR(100),
    Continent   VARCHAR(50),
    Birthday    VARCHAR(20)
);

CREATE TABLE stg_products (
    ProductKey      VARCHAR(20),
    ProductName     VARCHAR(255),
    Brand           VARCHAR(100),
    Color           VARCHAR(50),
    UnitCostUSD     VARCHAR(20),
    UnitPriceUSD    VARCHAR(20),
    SubcategoryKey  VARCHAR(20),
    Subcategory     VARCHAR(100),
    CategoryKey     VARCHAR(20),
    Category        VARCHAR(100)
);

CREATE TABLE stg_stores (
    StoreKey      VARCHAR(20),
    Country       VARCHAR(100),
    State         VARCHAR(100),
    SquareMeters  VARCHAR(20),
    OpenDate      VARCHAR(20)
);

CREATE TABLE stg_exchange_rates (
    RateDate  VARCHAR(20),
    Currency  VARCHAR(10),
    Exchange  VARCHAR(20)
);

CREATE TABLE stg_sales (
    OrderNumber   VARCHAR(20),
    LineItem      VARCHAR(20),
    OrderDate     VARCHAR(20),
    DeliveryDate  VARCHAR(20),
    CustomerKey   VARCHAR(20),
    StoreKey      VARCHAR(20),
    ProductKey    VARCHAR(20),
    Quantity      VARCHAR(20),
    CurrencyCode  VARCHAR(10)
);

-- =========================================================
-- SECTION 2: FINAL CLEAN TABLES (correct data types)
-- Data will be loaded into these in step 3 (02_transform_and_load.sql)
-- =========================================================

CREATE TABLE customers (
    CustomerKey INT PRIMARY KEY,
    Gender      VARCHAR(20),
    Name        VARCHAR(255),
    City        VARCHAR(100),
    StateCode   VARCHAR(20),
    State       VARCHAR(100),
    ZipCode     VARCHAR(20),
    Country     VARCHAR(100),
    Continent   VARCHAR(50),
    Birthday    DATE
);

CREATE TABLE products (
    ProductKey      INT PRIMARY KEY,
    ProductName     VARCHAR(255),
    Brand           VARCHAR(100),
    Color           VARCHAR(50),
    UnitCostUSD     DECIMAL(10,2),
    UnitPriceUSD    DECIMAL(10,2),
    SubcategoryKey  VARCHAR(20),
    Subcategory     VARCHAR(100),
    CategoryKey     VARCHAR(20),
    Category        VARCHAR(100)
);

CREATE TABLE stores (
    StoreKey      INT PRIMARY KEY,
    Country       VARCHAR(100),
    State         VARCHAR(100),
    SquareMeters  INT NULL,
    OpenDate      DATE
);

CREATE TABLE exchange_rates (
    RateDate  DATE,
    Currency  VARCHAR(10),
    Exchange  DECIMAL(10,4),
    PRIMARY KEY (RateDate, Currency)
);

CREATE TABLE sales (
    OrderNumber   INT,
    LineItem      INT,
    OrderDate     DATE,
    DeliveryDate  DATE NULL,
    CustomerKey   INT,
    StoreKey      INT,
    ProductKey    INT,
    Quantity      INT,
    CurrencyCode  VARCHAR(10),
    PRIMARY KEY (OrderNumber, LineItem),
    FOREIGN KEY (CustomerKey) REFERENCES customers(CustomerKey),
    FOREIGN KEY (StoreKey) REFERENCES stores(StoreKey),
    FOREIGN KEY (ProductKey) REFERENCES products(ProductKey)
);
