-- ============================================================
-- CUSTOMER ANALYSIS
-- Project: thelook_ecommerce
-- Dataset: soy-bridge-515407-a3.ecommerce
-- ============================================================

/*
BUSINESS QUESTIONS

1. How can customers be segmented using RFM analysis?
2. Which customer segments generate the highest revenue?
3. Which traffic sources bring the most valuable customers?
4. Which age groups contribute the most revenue?
5. Who are the top 20 customers based on revenue?
6. What percentage of customers generates 80% of revenue?
7. Which products contribute most of the total product revenue?
8. What proportion of customers are one-time vs repeat customers?
*/

-- IMPORTANT:
-- Revenue is calculated from order_items.sale_price.
-- Cancelled and Returned order items are excluded consistently.
-- This script creates views; it does not execute or validate them
-- against your BigQuery account.


-- ============================================================
-- 1. CUSTOMER PROFILE + RFM ANALYSIS AND SEGMENTATION
-- Business question:
-- Who are our customers, how recently/frequently did they buy,
-- and how much revenue did they generate?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.customers` AS

-- 1. CUSTOMER PROFILE
WITH customer_profile AS (

    SELECT
        u.id AS customer_id,
        u.first_name,
        u.last_name,

        MIN(o.created_at) AS first_purchase,
        MAX(o.created_at) AS last_purchase,

        SUM(oi.sale_price) AS monetary,

        COUNT(DISTINCT o.order_id) AS frequency

    FROM `bigquery-public-data.thelook_ecommerce.users` AS u

    JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
        ON u.id = o.user_id

    JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
        ON o.order_id = oi.order_id

    WHERE
        o.user_id IS NOT NULL
        AND oi.status NOT IN ('Cancelled', 'Returned')

    GROUP BY
        u.id,
        u.first_name,
        u.last_name
),

customer_recency AS (
    SELECT
        *,
     DATE_DIFF(( SELECT DATE_ADD( MAX(DATE(last_purchase)), INTERVAL 1 DAY )  FROM customer_profile ), DATE(last_purchase),  DAY ) AS recency
    FROM customer_profile
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC, customer_id) AS r_score,
        CASE WHEN frequency = 1 THEN 1
             WHEN frequency = 2 THEN 2
             WHEN frequency = 3 THEN 3
             WHEN frequency = 4 THEN 4
             ELSE 5 END AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC, customer_id) AS m_score
    FROM customer_recency
)
SELECT
    *,
    CONCAT( CAST(r_score AS STRING), CAST(f_score AS STRING), CAST(m_score AS STRING) ) AS rfm,
    CASE
        WHEN r_score >= 4 AND f_score >= 4
            THEN 'Champion'
        WHEN r_score = 3 AND f_score >= 4
            THEN 'Loyal'
        WHEN r_score >= 4 AND f_score IN (2, 3)
            THEN 'Potential Loyalist'
        WHEN r_score >= 4 AND f_score = 1
           THEN 'New Customer'
        WHEN r_score = 3 AND f_score <= 3
            THEN 'Need Attention'
        WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4
            THEN 'Cant Lose Them'
        WHEN r_score <= 2 AND f_score >= 3
            THEN 'At Risk'
        ELSE 'Lost'
    END AS segment
FROM rfm_scores;


-- ============================================================
-- 2. CUSTOMER SEGMENT PROFILING
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.customer_segment_profiling` AS
SELECT
    segment,
    COUNT(*) AS customers,
    ROUND( SAFE_DIVIDE( COUNT(*), SUM(COUNT(*)) OVER () ) * 100, 2 ) AS pct_customers,
    ROUND(SUM(monetary), 2) AS revenue,
    ROUND(  SAFE_DIVIDE(  SUM(monetary),  SUM(SUM(monetary)) OVER ()  ) * 100,   2 ) AS pct_revenue,
    ROUND( SAFE_DIVIDE(  SUM(monetary),  SUM(frequency)  ),   2
    ) AS aov,
    ROUND(AVG(recency), 2) AS avg_recency,
    ROUND(AVG(frequency), 2) AS avg_frequency,
    ROUND(AVG(monetary), 2) AS avg_monetary
FROM `soy-bridge-515407-a3.ecommerce.customers`
GROUP BY segment;

-- ============================================================
--   3. TRAFFIC SOURCE AND CUSTOMER SEGMENT ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.traffic_source_segment_revenue` AS

SELECT
    u.traffic_source,
    c.segment,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SAFE_DIVIDE(COUNT(DISTINCT c.customer_id), SUM(COUNT(DISTINCT c.customer_id)) OVER ()) * 100, 2) AS pct_customers,
    ROUND(SUM(c.monetary), 2) AS revenue,
    ROUND(SAFE_DIVIDE(SUM(c.monetary), SUM(SUM(c.monetary)) OVER ()) * 100, 2) AS pct_revenue,
     SUM(c.frequency) AS orders,
    ROUND(SAFE_DIVIDE(SUM(c.monetary), SUM(c.frequency)), 2) AS aov
 
FROM `soy-bridge-515407-a3.ecommerce.customers` AS c

JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
    ON c.customer_id = u.id

GROUP BY
    u.traffic_source,
    c.segment;


-- ============================================================
-- 4. AGE GROUP-WISE REVENUE ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.age_group_revenue` AS

WITH age_groups AS (
    SELECT
        u.id AS user_id,
        o.order_id,
        oi.sale_price,
        CASE
            WHEN u.age IS NULL THEN 'Unknown'
            WHEN u.age < 13 THEN 'Under 13'
            WHEN u.age BETWEEN 13 AND 18 THEN '13-18'
            WHEN u.age BETWEEN 19 AND 24 THEN '19-24'
            WHEN u.age BETWEEN 25 AND 35 THEN '25-35'
            WHEN u.age BETWEEN 36 AND 44 THEN '36-44'
            ELSE '45+'
        END AS age_group
    FROM `bigquery-public-data.thelook_ecommerce.users` AS u
    JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
        ON u.id = o.user_id
    JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
        ON o.order_id = oi.order_id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
)

SELECT
    age_group,
    COUNT(DISTINCT user_id) AS customers,
    ROUND(SUM(sale_price), 2) AS revenue,
    ROUND(SAFE_DIVIDE(SUM(sale_price), SUM(SUM(sale_price)) OVER ()) * 100, 2) AS pct_revenue,
    COUNT(DISTINCT order_id) AS orders,
    SAFE_DIVIDE(SUM(sale_price), COUNT(DISTINCT user_id))AS revenue_per_customer,
    ROUND(SAFE_DIVIDE(SUM(sale_price), COUNT(DISTINCT order_id)), 2) AS aov
FROM age_groups
GROUP BY age_group;


-- ============================================================
-- 5. TOP 20 CUSTOMERS BY REVENUE
-- Business question:
-- Who are the 20 highest-revenue customers?
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.top_20_customers` AS

SELECT
    customer_id,
    first_name,
    last_name,
    frequency AS total_orders,
    ROUND(monetary, 2) AS total_revenue,
    recency AS recency_days,
    segment,
    ROW_NUMBER() OVER (
        ORDER BY monetary DESC, customer_id
    ) AS customer_rank
FROM `soy-bridge-515407-a3.ecommerce.customers`
QUALIFY customer_rank <= 20;


-- ============================================================
-- 6. CUSTOMER-LEVEL PARETO (80/20) ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.customer_pareto_analysis` AS
WITH customer_revenue AS (
    SELECT
        customer_id,
        monetary AS revenue
    FROM `soy-bridge-515407-a3.ecommerce.customers`
),

pareto AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY revenue DESC, customer_id) AS customer_rank,
        COUNT(*) OVER () AS total_customers,
        SAFE_DIVIDE(
            SUM(revenue) OVER (
                ORDER BY revenue DESC, customer_id
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ),
            SUM(revenue) OVER ()
        ) * 100 AS cumulative_revenue_percentage
    FROM customer_revenue
)

SELECT
    ROUND(
        SAFE_DIVIDE(
            MIN(IF(cumulative_revenue_percentage >= 80, customer_rank, NULL)),
            MAX(total_customers)
        ) * 100,
        2
    ) AS customers_percentage_for_80_revenue
FROM pareto;

-- ============================================================
-- 7. PARETO SUMMARY: CUSTOMERS REQUIRED TO REACH 80% REVENUE
-- ============================================================

WITH customer_revenue AS (
    SELECT
        customer_id,
        monetary AS revenue
    FROM `soy-bridge-515407-a3.ecommerce.customers`
),

cumulative_revenue AS (
    SELECT
        customer_id,
        revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC, customer_id) AS customer_rank,
        COUNT(*) OVER () AS total_customers,
        SUM(revenue) OVER (
            ORDER BY revenue DESC, customer_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM customer_revenue
),

pareto_cutoff AS (
    SELECT
        customer_rank,
        total_customers,
        SAFE_DIVIDE(running_revenue, total_revenue) * 100 AS cumulative_revenue_percentage
    FROM cumulative_revenue
)

SELECT
    MIN(customer_rank) AS customers_needed,
    MAX(total_customers) AS total_customers,
    ROUND(SAFE_DIVIDE(MIN(customer_rank), MAX(total_customers)) * 100, 2) AS pct_customers_required_to_reach_80_pct_revenue
FROM pareto_cutoff
WHERE cumulative_revenue_percentage >= 80;
-- ============================================================
-- 8. PRODUCT-LEVEL PARETO (80/20) ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.product_pareto_analysis` AS

WITH product_revenue AS (
    SELECT
        p.id AS product_id,
        p.name AS product_name,
        p.category,
        SUM(oi.sale_price) AS revenue
    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
        ON oi.product_id = p.id
    WHERE oi.status NOT IN ('Cancelled', 'Returned')
    GROUP BY
        p.id,
        p.name,
        p.category
),

cumulative_revenue AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY revenue DESC, product_id) AS product_rank,
        COUNT(*) OVER () AS total_products,
        SUM(revenue) OVER (
            ORDER BY revenue DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_revenue,
        SUM(revenue) OVER () AS total_revenue
    FROM product_revenue
),

pareto_metrics AS (
    SELECT
        *,
        SAFE_DIVIDE(running_revenue, total_revenue) * 100 AS cumulative_revenue_percentage,
        SAFE_DIVIDE(product_rank, total_products) * 100 AS cumulative_product_percentage
    FROM cumulative_revenue
)

SELECT
    product_id,
    product_name,
    category,
    ROUND(revenue, 2) AS revenue,
    product_rank,
    total_products,
    ROUND(running_revenue, 2) AS cumulative_revenue,
    ROUND(cumulative_revenue_percentage, 2) AS cumulative_revenue_percentage,
    ROUND(cumulative_product_percentage, 2) AS cumulative_product_percentage,
    CASE
        WHEN cumulative_revenue_percentage <= 80 THEN 'Within 80% Revenue'
        ELSE 'Beyond 80% Revenue'
    END AS pareto_category
FROM pareto_metrics;

-- ============================================================
-- 9 RFM SEGMENT + PARETO CROSS ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.rfm_segment_pareto` AS

WITH segment_revenue AS (
    SELECT
        segment,
        COUNT(*) AS customers,
        SUM(monetary) AS revenue
    FROM `soy-bridge-515407-a3.ecommerce.customers`
    GROUP BY segment
),

ranked_segments AS (
    SELECT
        segment,
        customers,
        revenue,
        ROUND(SAFE_DIVIDE(revenue, SUM(revenue) OVER ()) * 100, 2) AS pct_revenue,
        ROUND(SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () * 100, 2) AS cumulative_pct_revenue,
        ROW_NUMBER() OVER (ORDER BY revenue DESC) AS segment_rank
    FROM segment_revenue
)

SELECT
    segment,
    customers,
    ROUND(revenue, 2) AS revenue,
    pct_revenue,
    cumulative_pct_revenue,
    CASE 
        WHEN cumulative_pct_revenue <= 80 THEN 'Within 80% Revenue'
        WHEN LAG(cumulative_pct_revenue) OVER (ORDER BY segment_rank) < 80 
             THEN 'Crossing 80% Revenue'
        ELSE 'Beyond 80% Revenue'
    END AS pareto_category
FROM ranked_segments
ORDER BY revenue DESC




