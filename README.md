# Global Electronics Retailer — Sales & Revenue Analytics

End-to-end data analytics project covering database design, SQL analysis, and an interactive Power BI dashboard for a global electronics retailer. Built on the [Maven Analytics Global Electronics Retailer](https://mavenanalytics.io/data-playground) dataset.

## 📊 Project Overview

This project simulates a real-world business intelligence workflow: raw CSV data → cleaned relational database → SQL-driven insights → executive dashboard.

**Business questions answered:**
- What is our overall revenue, profit, and margin performance?
- Which products, categories, and countries drive the most revenue?
- How has revenue trended year-over-year, and what explains the changes?
- Which customers are most valuable, and which high-value customers are at risk of churning?

## 🗂️ Dataset

| Table | Rows | Description |
|---|---|---|
| Customers | 15,266 | Demographics, location, birthday |
| Products | 2,517 | Category, brand, cost, price |
| Stores | 67 | Location, size, open date |
| Exchange Rates | 11,215 | Daily currency rates |
| Sales | 62,884 | Order-level transactions |

## 🛠️ Tech Stack

- **Database:** MySQL (via XAMPP/phpMyAdmin)
- **Analysis:** SQL (joins, window functions, CTEs, aggregations)
- **Visualization:** Power BI Desktop (DAX measures, star schema modeling)

## 🔧 Process

### 1. Data Cleaning & Database Design
- Fixed encoding issues (UTF-8 conversion for special characters in international customer names)
- Loaded raw CSVs into staging tables, then transformed into typed, production tables
- Converted string dates (`M/D/YYYY`) to proper `DATE` types
- Stripped currency symbols and cast prices to `DECIMAL`
- Built a star schema: `sales` (fact table) joined to `customers`, `products`, `stores` (dimension tables) via foreign keys

### 2. SQL Analysis
Key techniques demonstrated:
- Multi-table `JOIN`s to calculate revenue (`Quantity × UnitPrice`) since price lives in the Products dimension, not the fact table
- Window function (`LAG`) for year-over-year growth calculation without self-joins
- `CASE`/`SWITCH` logic for RFM-based customer segmentation (Recency, Frequency, Monetary)
- Aggregate queries across category, country, and customer dimensions

Sample insight query (YoY growth):
```sql
SELECT
    Sales_Year,
    Revenue,
    LAG(Revenue) OVER (ORDER BY Sales_Year) AS Prev_Year_Revenue,
    ROUND((Revenue - LAG(Revenue) OVER (ORDER BY Sales_Year))
        / LAG(Revenue) OVER (ORDER BY Sales_Year) * 100, 2) AS YoY_Growth_Pct
FROM yearly_revenue;
```

### 3. Power BI Dashboard
- Connected Power BI to MySQL via ODBC
- Built a star-schema data model with relationships across all 5 tables
- Created 5 core DAX measures (Total Revenue, Total Cost, Total Profit, Profit Margin %, Total Orders)
- Built a calculated column for customer segmentation directly in DAX
- Designed an interactive dashboard with 4 slicers (Date, Category, Country, Gender)

- ![Dashboard Screenshot](Dashboard.1.png)

## 📈 Key Insights

- **$55.8M total revenue** with a **58.6% profit margin** across **62,884 orders**
- **Computers** is the leading category by both revenue ($19.3M) and profit
- The **United States** leads by country, but the **Online channel outperforms every physical country except the US**
- Revenue grew steadily from 2016–2019 (peaking with 42.8% YoY growth), before declining in 2020–2021 (attributable to incomplete data in the final period, not a real business downturn)
- RFM segmentation identified **163 high-value "at-risk" customers** (avg. spend $25,368) — a **$4.1M win-back opportunity** for targeted retention campaigns

## 📁 Repository Structure

```
├── sql/
│   ├── 01_setup_database.sql       # Schema creation (staging + production tables)
│   ├── 02_transform_and_load.sql   # Data cleaning & transformation
│   └── analysis_queries.sql        # All analytical SQL queries
├── data/                            # Cleaned CSV files (UTF-8)
├── dashboard/
│   └── Global_Electronics_Dashboard.pbix
└── README.md
```

## 🚀 How to Run

1. Import CSVs into MySQL using `01_setup_database.sql` and `02_transform_and_load.sql`
2. Open `Global_Electronics_Dashboard.pbix` in Power BI Desktop
3. Update the data source connection to point to your local MySQL instance
4. Refresh the data

## 📬 Contact

Feel free to reach out with questions or feedback on this project!
