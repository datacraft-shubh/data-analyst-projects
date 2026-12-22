-- ============================================================
-- E-COMMERCE REVENUE ANALYSIS
-- Dataset: bigquery-public-data.thelook_ecommerce
-- Project: soy-bridge-515407-a3
-- Dataset: ecommerce
-- ============================================================

-- BUSINESS QUESTIONS:
-- 1. What are the key revenue KPIs: revenue, profit, orders,
--    customers, AOV and cancellation rate?
-- 2. How is revenue performing month over month (MoM)?
-- 3. Which product categories generate the highest revenue
--    and profit?
-- 4. Which products generate the highest revenue within
--    each product category?
-- 5. Which countries contribute the most revenue?
-- 6. How much revenue comes from one-time versus repeat customers?
-- 7. Who are the top 20 customers by revenue?
-- 8. Which customer acquisition sources are associated with
--    the highest revenue?
-- 9. What percentage of total revenue does each category contribute?

-- REVENUE DEFINITION USED IN THIS SCRIPT:
-- Revenue includes order items whose status is neither
-- 'Cancelled' nor 'Returned'.
-- Profit = sale_price - product cost.
-- Note: product cost is the current cost in the products table;
-- validate whether historical cost is available before treating
-- this as accounting-grade historical profit.

-- ============================================================
-- 1. REVENUE KPIs
-- Business question:
-- What are the overall revenue, profit, order, customer,
-- average order value (AOV), and cancellation KPIs?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.revenue_kpi` AS

WITH valid_sales AS (
    SELECT
        oi.order_id,
        oi.user_id,
        oi.sale_price,
        p.cost
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
        ON oi.product_id = p.id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
),
sales_kpis AS (
    SELECT
        ROUND(SUM(sale_price), 2) AS total_revenue,
        ROUND(SUM(sale_price - cost), 2) AS total_profit,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT user_id) AS total_customers,
        ROUND(
            SAFE_DIVIDE(SUM(sale_price), COUNT(DISTINCT order_id)),
            2
        ) AS aov
    FROM valid_sales
),
order_kpis AS (
    SELECT
        COUNT(DISTINCT order_id) AS all_orders,
        COUNT(DISTINCT IF(status = 'Cancelled', order_id, NULL))
            AS cancelled_orders
    FROM `bigquery-public-data.thelook_ecommerce.orders`
)
SELECT
    s.total_revenue,
    s.total_profit,
    s.total_orders,
    s.total_customers,
    s.aov,
    o.all_orders,
    o.cancelled_orders,
    ROUND(
        SAFE_DIVIDE(o.cancelled_orders, o.all_orders) * 100,
        2
    ) AS cancellation_rate_percentage
FROM sales_kpis AS s
CROSS JOIN order_kpis AS o;


-- ============================================================
-- 2. MONTHLY REVENUE AND MONTH-OVER-MONTH (MoM) GROWTH
-- Business question:
-- How does revenue change month over month?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.monthly_revenue` AS

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC(DATE(oi.created_at), MONTH) AS month_start,
        SUM(oi.sale_price) AS revenue
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
    GROUP BY month_start
),
monthly_growth AS (
    SELECT
        month_start,
        revenue,
        LAG(revenue) OVER (ORDER BY month_start)
            AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    FORMAT_DATE('%Y-%m', month_start) AS year_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        SAFE_DIVIDE(
            revenue - previous_month_revenue,
            previous_month_revenue
        ) * 100,
        2
    ) AS mom_growth_percentage
FROM monthly_growth;


-- ============================================================
-- 3. CATEGORY-WISE REVENUE AND PROFIT ANALYSIS
-- Business question:
-- Which product categories generate the highest revenue
-- and profit?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.category_wise_revenue` AS

SELECT
    p.category,
    ROUND(SUM(oi.sale_price), 2) AS revenue,
    ROUND(SUM(oi.sale_price - p.cost), 2) AS profit,
    ROUND(
        SAFE_DIVIDE(
            SUM(oi.sale_price - p.cost),
            SUM(oi.sale_price)
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
    ON oi.product_id = p.id
WHERE oi.status NOT IN ('Cancelled', 'Returned')
GROUP BY p.category;


-- ============================================================
-- 4. TOP 10 PRODUCTS BY REVENUE WITHIN EACH CATEGORY
-- Business question:
-- Which 10 products generate the highest revenue in each category?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.top_products_by_category` AS

WITH product_revenue AS (
    SELECT
        p.id AS product_id,
        p.category,
        p.name AS product_name,
        SUM(oi.sale_price) AS revenue
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
        ON oi.product_id = p.id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
    GROUP BY p.id, p.category, p.name
),
ranked_products AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY revenue DESC, product_id
        ) AS product_rank
    FROM product_revenue
)
SELECT
    product_id,
    category,
    product_name,
    ROUND(revenue, 2) AS revenue,
    product_rank
FROM ranked_products
WHERE product_rank <= 10;


-- ============================================================
-- 5. COUNTRY-WISE REVENUE ANALYSIS
-- Business question:
-- Which countries contribute the most revenue?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.country_revenue` AS

SELECT
    u.country,
    ROUND(SUM(oi.sale_price), 2) AS revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(DISTINCT oi.user_id) AS total_customers
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
    ON oi.user_id = u.id
WHERE oi.status NOT IN ('Cancelled', 'Returned')
GROUP BY u.country;


-- ============================================================
-- 6. ONE-TIME VS REPEAT CUSTOMER REVENUE ANALYSIS
-- Business question:
-- How many customers are one-time or repeat customers,
-- and how much revenue does each group generate?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.new_vs_repeat_customers` AS

WITH customer_orders AS (
    SELECT
        oi.user_id AS customer_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.sale_price) AS revenue
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
      AND oi.user_id IS NOT NULL
    GROUP BY oi.user_id
)
SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customers,
    SUM(total_orders) AS total_orders,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(AVG(revenue), 2) AS average_revenue_per_customer
FROM customer_orders
GROUP BY customer_type;


-- ============================================================
-- 7. TOP 20 CUSTOMERS BY REVENUE
-- Business question:
-- Who are the 20 customers generating the highest revenue?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.top_20_customers_revenue` AS

SELECT
    u.id AS customer_id,
    u.first_name,
    u.last_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.sale_price), 2) AS total_revenue
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
    ON oi.user_id = u.id
WHERE oi.status NOT IN ('Cancelled', 'Returned')
GROUP BY u.id, u.first_name, u.last_name
ORDER BY total_revenue DESC, customer_id
LIMIT 20;


-- ============================================================
-- 8. REVENUE BY CUSTOMER ACQUISITION SOURCE
-- Business question:
-- Which customer acquisition sources are associated with
-- the highest revenue, order volume, and customer count?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.revenue_by_traffic_source` AS

WITH traffic_revenue AS (
    SELECT
        u.traffic_source,
        SUM(oi.sale_price) AS revenue,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(DISTINCT oi.user_id) AS total_customers
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
        ON oi.user_id = u.id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
    GROUP BY u.traffic_source
)
SELECT
    traffic_source,
    ROUND(revenue, 2) AS total_revenue,
    total_orders,
    total_customers,
    ROUND(
        SAFE_DIVIDE(revenue, SUM(revenue) OVER ()) * 100,
        2
    ) AS revenue_contribution_percentage,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM traffic_revenue;


-- ============================================================
-- 9. CATEGORY-WISE REVENUE CONTRIBUTION ANALYSIS
-- Business question:
-- What percentage of total revenue does each product category
-- contribute?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.revenue_contribution` AS

WITH category_revenue AS (
    SELECT
        p.category,
        SUM(oi.sale_price) AS revenue
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
        ON oi.product_id = p.id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
    GROUP BY p.category
)
SELECT
    category,
    ROUND(revenue, 2) AS total_revenue,
    ROUND(
        SAFE_DIVIDE(revenue, SUM(revenue) OVER ()) * 100,
        2
    ) AS revenue_contribution_percentage
FROM category_revenue;


-- ============================================================
-- 10. SALES FACT TABLE FOR POWER BI
-- Purpose:
-- Create a transaction-level fact table containing sales,
-- product, customer, geography, acquisition and age attributes.
--
-- IMPORTANT:
-- This view intentionally retains all order-item statuses.
-- Use revenue_eligible = TRUE (or net_revenue) for revenue
-- measures that exclude Cancelled and Returned items.
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.fact_sales` AS

SELECT
    oi.id AS order_item_id,
    oi.order_id,
    oi.user_id AS user_id,
    DATE(oi.created_at) AS order_date,
    oi.status,

    oi.sale_price AS gross_item_sales,
    p.cost,

    oi.sale_price - p.cost AS gross_item_profit,

    oi.status NOT IN ('Cancelled', 'Returned') AS revenue_eligible,

    CASE
        WHEN oi.status NOT IN ('Cancelled', 'Returned')
            THEN oi.sale_price
        ELSE 0
    END AS revenue,

    CASE
        WHEN oi.status NOT IN ('Cancelled', 'Returned')
            THEN oi.sale_price - p.cost
        ELSE 0
    END AS profit,

    p.id AS product_id,
    p.name AS product_name,
    p.category,
    p.brand,

    u.country,
    u.traffic_source,

    CASE
        WHEN u.age IS NULL THEN 'Unknown'
        WHEN u.age < 19 THEN 'Under 19'
        WHEN u.age BETWEEN 19 AND 24 THEN '19-24'
        WHEN u.age BETWEEN 25 AND 35 THEN '25-35'
        WHEN u.age BETWEEN 36 AND 44 THEN '36-44'
        ELSE '45+'
    END AS age_group

FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
    ON oi.product_id = p.id
LEFT JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
    ON oi.user_id = u.id;

