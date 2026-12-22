
-- ============================================================
-- DATA QUALITY ASSESSMENT AND VALIDATION
-- Dataset: bigquery-public-data.thelook_ecommerce
-- Project: project-ad67d453-82e2-4e49-95e
-- ============================================================

-- OBJECTIVE:
-- 1. Understand dataset and table structure.
-- 2. Check NULL values.
-- 3. Identify duplicate records.
-- 4. Validate IDs and numeric values.
-- 5. Check date ranges and chronological consistency.
-- 6. Validate categorical values and distributions.
--
-- IMPORTANT:
-- This script only checks and validates data.
-- No records are deleted, modified, or cleaned.
-- Original source tables remain unchanged.


-- ============================================================
-- 0. DATASET / TABLE OVERVIEW
-- ============================================================

SELECT
  table_name,
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name IN (
  'events',
  'distribution_centers',
  'inventory_items',
  'products',
  'users',
  'orders',
  'order_items'
)
ORDER BY table_name, ordinal_position;


-- ============================================================
-- 1. DATA VALIDATION: EVENTS TABLE
-- ============================================================

-- 1.1 Row Count and NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(user_id IS NULL) AS user_id_null,
  COUNTIF(sequence_number IS NULL) AS sequence_number_null,
  COUNTIF(session_id IS NULL) AS session_id_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(event_type IS NULL) AS event_type_null,
  COUNTIF(traffic_source IS NULL) AS traffic_source_null
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- 1.2 Duplicate Primary Key Check

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) AS non_null_ids,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- 1.3 Exact Duplicate Row Check

SELECT
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.events` AS t;


-- 1.4 Invalid Values and Event Types

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(sequence_number <= 0) AS invalid_sequence_number,
  COUNTIF(created_at IS NULL) AS missing_created_at,
  COUNTIF(event_type IS NULL) AS missing_event_type,
  COUNTIF(
    event_type IS NOT NULL
    AND event_type NOT IN (
      'home', 'department', 'product',
      'cart', 'purchase', 'cancel'
    )
  ) AS unexpected_event_type
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- 1.5 Event Type Distribution

SELECT
  event_type,
  COUNT(*) AS event_rows
FROM `bigquery-public-data.thelook_ecommerce.events`
GROUP BY event_type
ORDER BY event_rows DESC;


-- 1.6 Event Date Range

SELECT
  MIN(created_at) AS first_event,
  MAX(created_at) AS last_event
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- ============================================================
-- 2. DATA VALIDATION: DISTRIBUTION CENTERS TABLE
-- ============================================================

-- 2.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(name IS NULL) AS name_null,
  COUNTIF(latitude IS NULL) AS latitude_null,
  COUNTIF(longitude IS NULL) AS longitude_null,
  COUNTIF(distribution_center_geom IS NULL) AS geom_null
FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;


-- 2.2 Duplicate Primary Keys and Exact Duplicates

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.distribution_centers` AS t;


-- 2.3 Invalid IDs and Geographic Coordinates

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(latitude < -90 OR latitude > 90) AS invalid_latitude,
  COUNTIF(longitude < -180 OR longitude > 180) AS invalid_longitude
FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;


-- ============================================================
-- 3. DATA VALIDATION: INVENTORY ITEMS TABLE
-- ============================================================

-- 3.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(product_id IS NULL) AS product_id_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(sold_at IS NULL) AS sold_at_null,
  COUNTIF(cost IS NULL) AS cost_null,
  COUNTIF(product_category IS NULL) AS category_null,
  COUNTIF(product_name IS NULL) AS product_name_null,
  COUNTIF(product_retail_price IS NULL) AS retail_price_null,
  COUNTIF(product_distribution_center_id IS NULL)
    AS distribution_center_id_null
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- 3.2 Duplicate Primary Keys and Exact Duplicates

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.inventory_items` AS t;


-- 3.3 Invalid IDs and Prices

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(product_id <= 0) AS invalid_product_id,
  COUNTIF(cost < 0) AS negative_cost,
  COUNTIF(product_retail_price < 0) AS negative_retail_price,
  COUNTIF(product_distribution_center_id <= 0)
    AS invalid_distribution_center_id
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- 3.4 Date Range and Chronology Validation

SELECT
  MIN(created_at) AS first_created_at,
  MAX(created_at) AS last_created_at,
  MIN(sold_at) AS first_sold_at,
  MAX(sold_at) AS last_sold_at,
  COUNTIF(sold_at < created_at) AS sold_before_created
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- ============================================================
-- 4. DATA VALIDATION: PRODUCTS TABLE
-- ============================================================

-- 4.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(cost IS NULL) AS cost_null,
  COUNTIF(category IS NULL) AS category_null,
  COUNTIF(name IS NULL) AS name_null,
  COUNTIF(brand IS NULL) AS brand_null,
  COUNTIF(retail_price IS NULL) AS retail_price_null,
  COUNTIF(department IS NULL) AS department_null,
  COUNTIF(sku IS NULL) AS sku_null,
  COUNTIF(distribution_center_id IS NULL)
    AS distribution_center_id_null
FROM `bigquery-public-data.thelook_ecommerce.products`;


-- 4.2 Duplicate IDs, SKUs and Exact Duplicate Rows

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows,
  COUNT(sku) - COUNT(DISTINCT sku) AS duplicate_sku_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.products` AS t;


-- 4.3 Invalid Values

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(cost < 0) AS negative_cost,
  COUNTIF(retail_price < 0) AS negative_retail_price,
  COUNTIF(distribution_center_id <= 0)
    AS invalid_distribution_center_id
FROM `bigquery-public-data.thelook_ecommerce.products`;


-- ============================================================
-- 5. DATA VALIDATION: USERS TABLE
-- ============================================================

-- 5.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(first_name IS NULL) AS first_name_null,
  COUNTIF(last_name IS NULL) AS last_name_null,
  COUNTIF(email IS NULL) AS email_null,
  COUNTIF(age IS NULL) AS age_null,
  COUNTIF(gender IS NULL) AS gender_null,
  COUNTIF(state IS NULL) AS state_null,
  COUNTIF(city IS NULL) AS city_null,
  COUNTIF(country IS NULL) AS country_null,
  COUNTIF(latitude IS NULL) AS latitude_null,
  COUNTIF(longitude IS NULL) AS longitude_null,
  COUNTIF(traffic_source IS NULL) AS traffic_source_null,
  COUNTIF(created_at IS NULL) AS created_at_null
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- 5.2 Duplicate IDs, Emails and Exact Duplicates

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows,
  COUNT(email) - COUNT(DISTINCT email) AS duplicate_email_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.users` AS t;


-- 5.3 Invalid Values and Email Format

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(age < 0 OR age > 120) AS invalid_age,
  COUNTIF(latitude < -90 OR latitude > 90) AS invalid_latitude,
  COUNTIF(longitude < -180 OR longitude > 180) AS invalid_longitude,
  COUNTIF(
    email IS NOT NULL
    AND NOT REGEXP_CONTAINS(
      email,
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$'
    )
  ) AS invalid_email_format
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- 5.4 User Date Range

SELECT
  MIN(created_at) AS first_user_created,
  MAX(created_at) AS last_user_created
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- ============================================================
-- 6. DATA VALIDATION: ORDERS TABLE
-- ============================================================

-- 6.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(order_id IS NULL) AS order_id_null,
  COUNTIF(user_id IS NULL) AS user_id_null,
  COUNTIF(status IS NULL) AS status_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(returned_at IS NULL) AS returned_at_null,
  COUNTIF(shipped_at IS NULL) AS shipped_at_null,
  COUNTIF(delivered_at IS NULL) AS delivered_at_null
FROM `bigquery-public-data.thelook_ecommerce.orders`;


-- 6.2 Duplicate Order IDs and Exact Duplicates

SELECT
  COUNT(*) AS total_rows,
  COUNT(order_id) - COUNT(DISTINCT order_id)
    AS duplicate_order_id_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.orders` AS t;


-- 6.3 Order Status Distribution

SELECT
  status,
  COUNT(*) AS order_rows
FROM `bigquery-public-data.thelook_ecommerce.orders`
GROUP BY status
ORDER BY order_rows DESC;


-- 6.4 Invalid IDs and Order Item Count

SELECT
  COUNTIF(order_id <= 0) AS invalid_order_id,
  COUNTIF(user_id <= 0) AS invalid_user_id,
  COUNTIF(num_of_item <= 0) AS invalid_num_of_item
FROM `bigquery-public-data.thelook_ecommerce.orders`;


-- 6.5 Order Date Range and Chronology

SELECT
  MIN(created_at) AS first_order,
  MAX(created_at) AS last_order,
  COUNTIF(returned_at < created_at) AS returned_before_created,
  COUNTIF(shipped_at < created_at) AS shipped_before_created,
  COUNTIF(delivered_at < shipped_at) AS delivered_before_shipped
FROM `bigquery-public-data.thelook_ecommerce.orders`;


-- ============================================================
-- 7. DATA VALIDATION: ORDER_ITEMS TABLE
-- ============================================================

-- 7.1 NULL Checks

SELECT
  COUNT(*) AS total_rows,
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(order_id IS NULL) AS order_id_null,
  COUNTIF(user_id IS NULL) AS user_id_null,
  COUNTIF(product_id IS NULL) AS product_id_null,
  COUNTIF(inventory_item_id IS NULL) AS inventory_item_id_null,
  COUNTIF(status IS NULL) AS status_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(shipped_at IS NULL) AS shipped_at_null,
  COUNTIF(delivered_at IS NULL) AS delivered_at_null,
  COUNTIF(returned_at IS NULL) AS returned_at_null,
  COUNTIF(sale_price IS NULL) AS sale_price_null
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- 7.2 Duplicate IDs and Exact Duplicate Rows

SELECT
  COUNT(*) AS total_rows,
  COUNT(id) - COUNT(DISTINCT id) AS duplicate_id_rows,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
    AS exact_duplicate_rows
FROM `bigquery-public-data.thelook_ecommerce.order_items` AS t;


-- 7.3 Invalid IDs and Prices

SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(order_id <= 0) AS invalid_order_id,
  COUNTIF(user_id <= 0) AS invalid_user_id,
  COUNTIF(product_id <= 0) AS invalid_product_id,
  COUNTIF(inventory_item_id <= 0) AS invalid_inventory_item_id,
  COUNTIF(sale_price < 0) AS negative_sale_price
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- 7.4 Order Item Status Distribution

SELECT
  status,
  COUNT(*) AS item_rows
FROM `bigquery-public-data.thelook_ecommerce.order_items`
GROUP BY status
ORDER BY item_rows DESC;


-- 7.5 Date Chronology Validation

SELECT
  COUNTIF(shipped_at < created_at) AS shipped_before_created,
  COUNTIF(delivered_at < shipped_at) AS delivered_before_shipped,
  COUNTIF(returned_at < delivered_at) AS returned_before_delivered
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- 7.6 Order Item Date Range

SELECT
  MIN(created_at) AS first_order_item,
  MAX(created_at) AS last_order_item,
  MIN(shipped_at) AS first_shipped_at,
  MAX(shipped_at) AS last_shipped_at,
  MIN(delivered_at) AS first_delivered_at,
  MAX(delivered_at) AS last_delivered_at
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


