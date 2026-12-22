-- ============================================================
-- FUNNEL ANALYSIS
-- ============================================================

/*
BUSINESS QUESTIONS:

1. How many sessions reach each funnel stage?
2. How many sessions drop off at each stage?
3. What is the conversion rate between funnel stages?
4. How does the closed funnel perform when users follow
   the correct event sequence?
5. How does funnel performance differ by traffic source?
6. How much time do customers take to complete a purchase?
*/


-- ============================================================
-- 1. EVENT DISTRIBUTION AND SESSION OVERVIEW
-- ============================================================

SELECT
    event_type,

    COUNT(*) AS total_events,

    COUNT(DISTINCT session_id) AS total_sessions

FROM `bigquery-public-data.thelook_ecommerce.events`

GROUP BY event_type

ORDER BY total_events DESC;



SELECT *,
FROM `bigquery-public-data.thelook_ecommerce.events`;


SELECT event_type,COUNT(*) AS users
FROM `bigquery-public-data.thelook_ecommerce.events`
GROUP BY event_type
ORDER BY users DESC;

-- ============================================================
-- 1. OPEN FUNNEL ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.open_fun` AS

WITH open_fun AS (
  SELECT
    session_id,
    MIN(CASE WHEN event_type = 'home' THEN created_at END) AS home_time,
    MIN(CASE WHEN event_type = 'department' THEN created_at END) AS department_time,
    MIN(CASE WHEN event_type = 'product' THEN created_at END) AS product_time,
    MIN(CASE WHEN event_type = 'cart' THEN created_at END) AS cart_time,
    MIN(CASE WHEN event_type = 'purchase' THEN created_at END) AS purchase_time
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id
)

SELECT 'home' AS events, COUNTIF(home_time IS NOT NULL) AS sessions
FROM open_fun

UNION ALL

SELECT 'department', COUNTIF(department_time IS NOT NULL)
FROM open_fun

UNION ALL

SELECT 'product', COUNTIF(product_time IS NOT NULL)
FROM open_fun

UNION ALL

SELECT 'cart', COUNTIF(cart_time IS NOT NULL)
FROM open_fun

UNION ALL

SELECT 'purchase', COUNTIF(purchase_time IS NOT NULL)
FROM open_fun;

-- ============================================================
-- 2. OPEN FUNNEL DROP-OFF AND CONVERSION ANALYSIS
-- ============================================================


CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.open_funnel_metrics` AS

WITH open_funnel AS (
    SELECT
        *,
        CASE
            WHEN events = 'home' THEN 1
            WHEN events = 'department' THEN 2
            WHEN events = 'product' THEN 3
            WHEN events = 'cart' THEN 4
            WHEN events = 'purchase' THEN 5
        END AS funnel_steps
    FROM `soy-bridge-515407-a3.ecommerce.open_fun`
),

funnel_metrics AS (
    SELECT
        *,
        LAG(sessions) OVER (ORDER BY funnel_steps) AS previous_sessions
    FROM open_funnel
)

SELECT
    events,
    sessions,
    funnel_steps,
    COALESCE(previous_sessions, 0) AS previous_sessions,

    CASE
        WHEN funnel_steps = 1 THEN 0
        ELSE ROUND(
            SAFE_DIVIDE(previous_sessions - sessions, previous_sessions) * 100,
            2
        )
    END AS drop_off_rate,

    CASE
        WHEN funnel_steps = 1 THEN 100
        ELSE ROUND(
            SAFE_DIVIDE(sessions, previous_sessions) * 100,
            2
        )
    END AS conversion_rate

FROM funnel_metrics
ORDER BY funnel_steps;


-- ============================================================
-- 3. CLOSED FUNNEL ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.closed_fun` AS

WITH close_fun AS (
  SELECT
    session_id,
    MIN(CASE WHEN event_type = 'home' THEN created_at END) AS home_time,
    MIN(CASE WHEN event_type = 'department' THEN created_at END) AS department_time,
    MIN(CASE WHEN event_type = 'product' THEN created_at END) AS product_time,
    MIN(CASE WHEN event_type = 'cart' THEN created_at END) AS cart_time,
    MIN(CASE WHEN event_type = 'purchase' THEN created_at END) AS purchase_time
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id
)

SELECT 'home' AS events, COUNTIF(home_time IS NOT NULL) AS sessions
FROM close_fun

UNION ALL

SELECT 'department', COUNTIF(
  home_time IS NOT NULL AND department_time > home_time
)
FROM close_fun

UNION ALL

SELECT 'product', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
)
FROM close_fun

UNION ALL

SELECT 'cart', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
  AND cart_time > product_time
)
FROM close_fun

UNION ALL

SELECT 'purchase', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
  AND cart_time > product_time
  AND purchase_time > cart_time
)
FROM close_fun;


-- ============================================================
-- 4. CLOSED FUNNEL DROP-OFF AND CONVERSION ANALYSIS
-- ============================================================


CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.closed_funnel` AS

WITH close_funnel AS (
    SELECT
        *,
        CASE
            WHEN events = 'home' THEN 1
            WHEN events = 'department' THEN 2
            WHEN events = 'product' THEN 3
            WHEN events = 'cart' THEN 4
            WHEN events = 'purchase' THEN 5
        END AS funnel_steps
    FROM `soy-bridge-515407-a3.ecommerce.closed_fun`
),

funnel_metrics AS (
    SELECT
        *,
        LAG(sessions) OVER (ORDER BY funnel_steps) AS previous_sessions
    FROM close_funnel
)

SELECT
    events,
    sessions,
    funnel_steps,
    COALESCE(previous_sessions, 0) AS previous_sessions,

    CASE
        WHEN funnel_steps = 1 THEN 0
        ELSE ROUND(
            SAFE_DIVIDE(previous_sessions - sessions, previous_sessions) * 100,
            2
        )
    END AS drop_off_rate,

    CASE
        WHEN funnel_steps = 1 THEN 100
        ELSE ROUND(
            SAFE_DIVIDE(sessions, previous_sessions) * 100,
            2
        )
    END AS conversion_rate

FROM funnel_metrics
ORDER BY funnel_steps;


-- ============================================================
-- 5. TRAFFIC SOURCE-WISE CLOSED FUNNEL ANALYSIS
-- ============================================================

CREATE OR REPLACE VIEW
`soy-bridge-515407-a3.ecommerce.segment_funnel` AS

WITH close_fun AS (
  SELECT
    session_id,
    traffic_source,
    MIN(CASE WHEN event_type = 'home' THEN created_at END) AS home_time,
    MIN(CASE WHEN event_type = 'department' THEN created_at END) AS department_time,
    MIN(CASE WHEN event_type = 'product' THEN created_at END) AS product_time,
    MIN(CASE WHEN event_type = 'cart' THEN created_at END) AS cart_time,
    MIN(CASE WHEN event_type = 'purchase' THEN created_at END) AS purchase_time
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id, traffic_source
)

SELECT traffic_source, 'home' AS events, COUNTIF(home_time IS NOT NULL) AS sessions
FROM close_fun
GROUP BY traffic_source

UNION ALL

SELECT traffic_source, 'department', COUNTIF(
  home_time IS NOT NULL AND department_time > home_time
)
FROM close_fun
GROUP BY traffic_source

UNION ALL

SELECT traffic_source, 'product', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
)
FROM close_fun
GROUP BY traffic_source

UNION ALL

SELECT traffic_source, 'cart', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
  AND cart_time > product_time
)
FROM close_fun
GROUP BY traffic_source

UNION ALL

SELECT traffic_source, 'purchase', COUNTIF(
  home_time IS NOT NULL
  AND department_time > home_time
  AND product_time > department_time
  AND cart_time > product_time
  AND purchase_time > cart_time
)
FROM close_fun
GROUP BY traffic_source;

-- ============================================================
-- 6. Funnel:Prodcut to purchase With Conversion And Droff-off
-- ============================================================


CREATE OR REPLACE VIEW `soy-bridge-515407-a3.ecommerce.funnel_sessions1` AS

WITH session_events AS (
  SELECT
    session_id,
    COUNTIF(event_type = 'product') > 0 AS has_product,
    COUNTIF(event_type = 'cart') > 0 AS has_cart,
    COUNTIF(event_type = 'purchase') > 0 AS has_purchase,
    COUNTIF(event_type = 'cancel') > 0 AS has_cancel
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id
),

funnel_counts AS (
  SELECT
    COUNTIF(has_product) AS product_sessions,
    COUNTIF(has_product AND has_cart) AS cart_sessions,
    COUNTIF(has_product AND has_purchase) AS purchase_sessions,
    COUNTIF(has_product AND has_cancel) AS cancel_sessions
  FROM session_events
),

stages AS (
  SELECT 'Product' AS events, 1 AS funnel_steps, product_sessions AS sessions,
         cancel_sessions
  FROM funnel_counts
  UNION ALL
  SELECT 'Cart', 2, cart_sessions, cancel_sessions
  FROM funnel_counts
  UNION ALL
  SELECT 'Purchase', 3, purchase_sessions, cancel_sessions
  FROM funnel_counts
),

funnel_metrics AS (
  SELECT *,
    LAG(sessions) OVER (ORDER BY funnel_steps) AS previous_sessions
  FROM stages
)

SELECT
  events,
  funnel_steps,
  sessions,
  COALESCE(previous_sessions, 0) AS previous_sessions,
  cancel_sessions,
  CASE
    WHEN funnel_steps = 1 THEN 0
    ELSE ROUND(
      SAFE_DIVIDE(previous_sessions - sessions, previous_sessions) * 100, 2
    )
  END AS drop_off_rate,
  CASE
    WHEN funnel_steps = 1 THEN 100
    ELSE ROUND(
      SAFE_DIVIDE(sessions, previous_sessions) * 100, 2
    )
  END AS conversion_rate
FROM funnel_metrics;


-- ============================================================
-- 7. Funnel:Prodcut to purchase 
-- ============================================================

CREATE OR REPLACE VIEW `soy-bridge-515407-a3.ecommerce.funnel_sessions` AS
SELECT
  traffic_source,
  COUNT(*) AS product_sessions,
  COUNTIF(has_cart) AS cart_sessions,
  COUNTIF(has_purchase) AS purchase_sessions,
  COUNTIF(has_cancel) AS cancel_sessions
FROM (
  SELECT
    session_id,
    ANY_VALUE(traffic_source) AS traffic_source,
    COUNTIF(event_type = 'product')  > 0 AS has_product,
    COUNTIF(event_type = 'cart')     > 0 AS has_cart,
    COUNTIF(event_type = 'purchase') > 0 AS has_purchase,
    COUNTIF(event_type = 'cancel')   > 0 AS has_cancel
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id
)
WHERE has_product
GROUP BY traffic_source;

-- ============================================================
-- 8. DEVICE-WISE FUNNEL DROP-OFF AND CONVERSION
-- ============================================================
CREATE OR REPLACE VIEW `soy-bridge-515407-a3.ecommerce.segment_traffic_funnel` AS
WITH stages AS (
  SELECT traffic_source, 'Product View' AS stage, 1 AS stage_order, product_sessions AS sessions
  FROM `soy-bridge-515407-a3.ecommerce.funnel_sessions`
  UNION ALL
  SELECT traffic_source, 'Added to Cart', 2, cart_sessions
  FROM `soy-bridge-515407-a3.ecommerce.funnel_sessions`
  UNION ALL
  SELECT traffic_source, 'Purchase', 3, purchase_sessions
  FROM `soy-bridge-515407-a3.ecommerce.funnel_sessions`
),
m AS (
  SELECT *,
    LAG(sessions) OVER (PARTITION BY traffic_source ORDER BY stage_order) AS previous_sessions
  FROM stages
)
SELECT
  traffic_source,
  stage,
  stage_order,
  sessions,
  previous_sessions,
  IF(previous_sessions IS NULL, 0, ROUND(SAFE_DIVIDE(previous_sessions - sessions, previous_sessions) * 100, 2)) AS drop_off_rate,
  IF(previous_sessions IS NULL, 100, ROUND(SAFE_DIVIDE(sessions, previous_sessions) * 100, 2)) AS conversion_rate,
  ROUND(SAFE_DIVIDE(sessions, FIRST_VALUE(sessions) OVER (PARTITION BY traffic_source ORDER BY stage_order)) * 100, 2) AS pct_of_product_sessions
FROM m
ORDER BY traffic_source, stage_order;

-- ============================================================
-- 9. Hourly_Conversion
-- ============================================================


CREATE OR REPLACE VIEW `soy-bridge-515407-a3.ecommerce.hourly_conversion` AS
WITH s AS (
  SELECT
    session_id,
    MIN(created_at) AS session_start,
    COUNTIF(event_type = 'product')  > 0 AS has_product,
    COUNTIF(event_type = 'cart')     > 0 AS has_cart,
    COUNTIF(event_type = 'purchase') > 0 AS has_purchase
  FROM `bigquery-public-data.thelook_ecommerce.events`
  WHERE session_id IS NOT NULL
  GROUP BY session_id
)
SELECT
  EXTRACT(HOUR FROM session_start) AS hour_of_day,
  COUNT(*) AS sessions,
  COUNTIF(has_cart) AS cart_sessions,
  COUNTIF(has_purchase) AS purchase_sessions,
  ROUND(SAFE_DIVIDE(COUNTIF(has_purchase), COUNT(*)) * 100, 2) AS cvr_pct
FROM s
WHERE has_product
GROUP BY hour_of_day
ORDER BY hour_of_day;
