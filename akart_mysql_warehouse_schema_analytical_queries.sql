-- ============================================================================
-- AKart — Multi-Brand E-Commerce Sales Intelligence Database (MySQL)
-- Star Schema DDL & Business Intelligence Analytical Queries
-- ============================================================================

CREATE DATABASE IF NOT EXISTS akart_ecommerce_bi;
USE akart_ecommerce_bi;

-- 1. Dimension Table: 20-Product Catalogue
CREATE TABLE IF NOT EXISTS dim_products (
    product_id VARCHAR(10) PRIMARY KEY,
    brand VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    colour VARCHAR(40) NOT NULL,
    unit_price_inr DECIMAL(12, 2) NOT NULL,
    unit_cost_inr DECIMAL(12, 2) NOT NULL,
    image_url TEXT
);

-- 2. Fact Table: 100 E-Commerce Sales Transactions
CREATE TABLE IF NOT EXISTS fact_sales (
    order_id VARCHAR(15) PRIMARY KEY,
    order_date DATE NOT NULL,
    city VARCHAR(50) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    colour VARCHAR(40) NOT NULL,
    unit_price_inr DECIMAL(12, 2) NOT NULL,
    quantity INT NOT NULL,
    discount_pct DECIMAL(5, 2) NOT NULL,
    net_revenue_inr DECIMAL(12, 2) NOT NULL,
    profit_inr DECIMAL(12, 2) NOT NULL,
    order_status ENUM('Delivered', 'Shipped', 'Returned') NOT NULL,
    FOREIGN KEY (product_id) REFERENCES dim_products(product_id)
);

-- ============================================================================
-- QUERY 1: Executive Overview KPI Scorecard
-- ============================================================================
SELECT
    COUNT(order_id) AS total_orders,
    SUM(CASE WHEN order_status <> 'Returned' THEN quantity ELSE 0 END) AS units_sold,
    ROUND(SUM(CASE WHEN order_status <> 'Returned' THEN net_revenue_inr ELSE 0 END), 2) AS total_revenue_inr,
    ROUND(SUM(profit_inr), 2) AS total_profit_inr,
    ROUND(
        SUM(profit_inr) / NULLIF(SUM(CASE WHEN order_status <> 'Returned' THEN net_revenue_inr ELSE 0 END), 0) * 100,
        2
    ) AS profit_margin_pct,
    ROUND(AVG(CASE WHEN order_status <> 'Returned' THEN net_revenue_inr END), 2) AS avg_order_value_inr,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS return_rate_pct,
    ROUND(AVG(discount_pct), 2) AS avg_discount_pct
FROM fact_sales;

-- ============================================================================
-- QUERY 2: Brand Intelligence & Profitability Ranking (Window Function)
-- ============================================================================
SELECT
    p.brand,
    COUNT(f.order_id) AS total_orders,
    SUM(CASE WHEN f.order_status <> 'Returned' THEN f.quantity ELSE 0 END) AS units_sold,
    ROUND(SUM(CASE WHEN f.order_status <> 'Returned' THEN f.net_revenue_inr ELSE 0 END), 2) AS revenue_inr,
    ROUND(SUM(f.profit_inr), 2) AS profit_inr,
    ROUND(
        SUM(f.profit_inr) / NULLIF(SUM(CASE WHEN f.order_status <> 'Returned' THEN f.net_revenue_inr ELSE 0 END), 0) * 100,
        2
    ) AS profit_margin_pct,
    RANK() OVER (
        ORDER BY SUM(CASE WHEN f.order_status <> 'Returned' THEN f.net_revenue_inr ELSE 0 END) DESC
    ) AS revenue_rank
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.brand
ORDER BY revenue_inr DESC;

-- ============================================================================
-- QUERY 3: Product Catalogue Sales Velocity
-- ============================================================================
SELECT
    p.product_id,
    p.brand,
    p.category,
    p.model_name,
    p.colour,
    p.unit_price_inr,
    COALESCE(SUM(CASE WHEN f.order_status <> 'Returned' THEN f.quantity ELSE 0 END), 0) AS units_sold,
    ROUND(COALESCE(SUM(CASE WHEN f.order_status <> 'Returned' THEN f.net_revenue_inr ELSE 0 END), 0), 2) AS total_revenue_inr
FROM dim_products p
LEFT JOIN fact_sales f ON p.product_id = f.product_id
GROUP BY p.product_id, p.brand, p.category, p.model_name, p.colour, p.unit_price_inr
ORDER BY total_revenue_inr DESC;

-- ============================================================================
-- QUERY 4: City-Wise Sales, Discounts & Return Rate Diagnostics
-- ============================================================================
SELECT
    city,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(CASE WHEN order_status <> 'Returned' THEN net_revenue_inr ELSE 0 END), 2) AS revenue_inr,
    ROUND(AVG(discount_pct), 2) AS avg_discount_pct,
    ROUND(SUM(CASE WHEN order_status = 'Returned' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS return_rate_pct
FROM fact_sales
GROUP BY city
ORDER BY revenue_inr DESC;