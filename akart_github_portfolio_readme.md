# AKart — Multi-Brand E-Commerce Sales Intelligence Dashboard

An end-to-end Business Intelligence and Data Analytics portfolio project evaluating multi-brand e-commerce performance across **100 sales transactions**, **20 flagship products**, **9 international brands**, and **7 Indian metro cities** in **Indian Rupees (₹)**.

## Business Objectives
- Track top-line revenue, net profitability, profit margins, and order fulfillment health in real time.
- Benchmark brand performance using dynamic DAX `RANKX` and profitability matrices.
- Analyze SKU-level sales velocity across 20 unique products with product photography, colour variants, and unit pricing.
- Diagnose regional demand, discount sensitivity, and return rate drivers across Indian metro hubs.

## Tech Stack
- **Data Cleaning & EDA:** Python (`pandas`), CSV
- **Relational Data Warehouse:** MySQL (`dim_products` & `fact_sales` star schema)
- **Business Intelligence & Visualization:** Power BI Desktop, DAX, Custom Obsidian & Lime JSON Theme (`#0F100E` / `#D9EB98`), Interactive Web BI Report (`index.html`)

## Key Business KPIs Tracked
- **Total Revenue (₹)** & **Revenue Variance vs. Target %**
- **Total Profit (₹)** & **Profit Margin %**
- **Total Orders** & **Units Sold**
- **Average Order Value (₹)**
- **Return Rate %** & **Average Discount %**

## Dashboard Pages
1. **Executive Overview:** 8 KPI cards with target variance badges, Monthly Revenue & Profit Combo Column + Line chart, Category & Order Status Donut charts, Top Brands Ranked Bar chart, and City Performance & Return Rate Combo chart.
2. **Brand Intelligence:** Brand-wise revenue, profit, margin %, discount %, return rate %, and `RANKX` leaderboard matrix.
3. **Product Catalogue:** Visual gallery of all 20 unique products with photography, brand badges, colour variants, unit price (`₹`), units sold, and SKU revenue.
4. **Sales Analysis:** City-level performance cards and the 100-record `fact_sales` transactional ledger.

## Repository Files
- `index.html` — Interactive Power BI-styled multi-page web dashboard
- `akart_ecommerce_sales_100.csv` — 100-record synthetic e-commerce sales dataset
- `akart_product_catalog_20.csv` — 20-product SKU catalogue with pricing, cost, and image URLs
- `akart_etl_eda.py` — Python & Pandas validation, cleaning, and KPI audit script
- `akart_mysql_queries.sql` — MySQL DDL and analytical reporting queries
- `akart_powerbi_measures.dax` — Complete DAX measure definitions
- `theme_dark_lime.json` — Custom Power BI JSON report theme