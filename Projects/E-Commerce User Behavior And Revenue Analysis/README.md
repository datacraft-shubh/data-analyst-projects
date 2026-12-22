# E-Commerce User Behavior & Sales Analysis

### An end-to-end analysis of revenue, customer behavior, product performance, conversion funnels, and customer retention

**Tools:** Google BigQuery · SQL · Power BI · DAX  
**Dataset:** Google BigQuery Public Dataset — `thelook_ecommerce`  
**Project Type:** End-to-End E-Commerce Data Analytics

---

## The Business Problem

An e-commerce business generates revenue through multiple products, customer segments, and acquisition channels. However, understanding total revenue alone is not enough to evaluate business performance.

Businesses need to understand where revenue comes from, which customers generate the most value, where potential customers leave the purchasing journey, and how effectively the platform retains its customers.

This project uses e-commerce data to investigate:

- What are the key business KPIs, including revenue, profit, orders, customers, and Average Order Value?
- How is revenue performing over time?
- Which countries, brands, age groups, and traffic channels contribute the most revenue?
- Where do users drop off during the purchasing journey?
- Which customer segments generate the highest revenue?
- How does customer retention change after the first purchase?
- What opportunities exist to improve conversion and customer lifetime value?

---

## Dashboard

The Power BI dashboard is divided into four interactive pages, each focusing on a different business area.

### Page 1: Executive Summary

<img width="1152" src="https://raw.githubusercontent.com/datascishubham/data-analyst-projects/a9da013492d0fcac2bf8559a39ff9557b2472fed/Projects/E-Commerce%20User%20Behavior%20And%20Revenue%20Analysis/dashbords/Page%201%3A-%20Executive%20Summary/Page%201-%20Executive%20Summary.png" />

Provides an overview of overall business performance through key KPIs, revenue segmentation, customer acquisition channels, and funnel performance.

**Key KPIs:**
- Total Revenue: 8.13M
- Unique Users: 66K
- Average Order Value: 86.40
- Overall Conversion Rate: 26.68%
- Bounce Rate: 18.31%

### Page 2: Sales & Product Analysis

<img width="1152" src="https://raw.githubusercontent.com/datascishubham/data-analyst-projects/0be01e04a1fa6be276ec13e2c84773681097c966/Projects/E-Commerce%20User%20Behavior%20And%20Revenue%20Analysis/dashbords/Page%202%3A-%20Sales%20%26%20Prodcut/Page%202-%20Sales%20%26%20Product.png" />

Analyzes revenue and profitability across brands, customer age groups, countries, order statuses, and monthly sales trends.

**Key KPIs:**
- Total Revenue: 8.13M
- Unique Customers: 66K
- Total Orders: 94K
- Profit Margin: 51.91%
- Return Rate: 10.04%

### Page 3: Funnel Analysis

<img width="1152" src="https://raw.githubusercontent.com/datascishubham/data-analyst-projects/0be01e04a1fa6be276ec13e2c84773681097c966/Projects/E-Commerce%20User%20Behavior%20And%20Revenue%20Analysis/dashbords/Page%203%3A-Funnel/Page%203-%20Funnel.png" />

Examines customer purchasing behavior and identifies conversion opportunities across the product, cart, and purchase stages.

**Key KPIs:**
- Total Sessions: 682K
- Overall Conversion Rate: 26.68%
- Cart-to-Purchase Rate: 42.09%
- Cart Cancellation Rate: 28.87%

### Page 4: Retention & RFM Analysis

<img width="1152" src="https://raw.githubusercontent.com/datascishubham/data-analyst-projects/0be01e04a1fa6be276ec13e2c84773681097c966/Projects/E-Commerce%20User%20Behavior%20And%20Revenue%20Analysis/dashbords/Page%204%3A-%20Retention%20%26%20RFM/Page%204%20-%20Retention%20%26%20RFM.png" />

Analyzes customer retention using cohort analysis and identifies valuable customer groups through RFM segmentation.

**Key areas:**
- Revenue by customer segment
- Champions vs Lost customer comparison
- Customer acquisition channel distribution
- Cohort retention by month since first purchase
- Customer frequency and monetary contribution

---

## Dataset

| Field | Detail |
|---|---|
| Source | Google BigQuery Public Dataset |
| Dataset | `bigquery-public-data.thelook_ecommerce` |
| Platform | Google BigQuery |
| Tables Used | users, orders, order_items, products, events |
| Data Type | E-Commerce transactional and behavioral data |
| Analysis | Sales, customers, products, funnels, retention and RFM |

The project combines transactional data with customer and behavioral data to understand the complete e-commerce business journey.

---

## Key Findings

### 1. Revenue Is Concentrated Across a Few Countries

China, the United States, and Brazil are the leading revenue-generating markets.

- China contributes approximately 2.77M in revenue.
- United States contributes approximately 1.80M.
- Brazil contributes approximately 1.21M.

**Business Insight:** Revenue is concentrated in a few major markets. Understanding these markets can help businesses prioritize geographical expansion and marketing investments.

### 2. Search Is the Largest Revenue Acquisition Channel

Search contributes approximately 5.67M, accounting for around 69.78% of total revenue.

**Business Insight:** The business relies heavily on the Search channel. Diversifying acquisition channels could help reduce dependency on a single source.

### 3. Customer Conversion Is a Major Opportunity

The dashboard reports an overall conversion rate of 26.68%.

The product-to-cart conversion rate is approximately 63.29%, while cart-to-purchase conversion is approximately 41.91%.

**Business Insight:** A considerable proportion of users who add products to their carts do not complete their purchases. Improving the checkout experience and addressing cart abandonment could increase completed orders.

### 4. Champions Are the Most Valuable Customer Segment

Champions generate approximately 2.8M in revenue, making them the highest revenue-generating RFM segment.

Lost customers also contribute approximately 1.8M in historical revenue.

**Business Insight:** Champions should be targeted with loyalty and VIP programs, while Lost and At Risk customers represent opportunities for re-engagement campaigns.

### 5. Customer Retention Drops After the First Month

Cohort analysis indicates a sharp decline in customer retention after the first month, with subsequent retention generally remaining around 1–2% in the dashboard.

**Business Insight:** Customer acquisition alone is not sufficient for sustainable growth. Businesses should focus on repeat purchases through personalized offers, follow-up campaigns, and loyalty programs.

---

## Business Recommendations

| Priority | Recommendation | Business Metric |
|---|---|---|
| 1 | Improve the checkout experience and reduce cart abandonment | Cart-to-Purchase Rate |
| 2 | Introduce loyalty rewards for Champions | Repeat Purchase Rate |
| 3 | Launch re-engagement campaigns for Lost and At Risk customers | Customer Retention |
| 4 | Diversify acquisition channels beyond Search | Channel Contribution |
| 5 | Prioritize high-performing countries and markets | Revenue Growth |
| 6 | Analyze low-performing brands and product categories | Product Revenue and Profitability |

---

## Project Structure

```text

E-Commerce User Behavior And Revenue Analysis/
│
├── dashboards/
│   ├── Page 1:- Executive Summary/
│   ├── Page 2:- Sales & Prodcut/
│   ├── Page 3:-Funnel/
│   └── Page 4:- Retention & RFM/
│
├── data/
│
├── images/
│
├── python/
│
├── sql_queries/
│   ├── README.md
│   ├── cohort analysis.sql
│   ├── customer segmentation and r...
│   ├── data quality and cleaning .sql
│   ├── funnel analysis.sql
│   └── revenue analysi.sql
│
└── README.md

```

---

## Technical Approach

### SQL – Google BigQuery

SQL was used to extract, transform, clean, and analyze data from multiple e-commerce tables.

Key techniques:

- Data exploration and data quality checks
- Joining multiple tables using primary and foreign key relationships
- Revenue, profit, order, and customer KPI calculations
- Monthly revenue analysis using `DATE_TRUNC()` and `LAG()`
- Customer purchase behavior and segmentation
- Session-level funnel analysis using CTEs and conditional aggregation
- Cohort retention analysis using first purchase dates
- RFM segmentation using `NTILE()` window functions
- Aggregations using `GROUP BY`, `CASE WHEN`, and aggregate functions

### Power BI

Power BI was used to build a four-page interactive business intelligence dashboard.

Key features:

- Executive Summary dashboard
- Sales and Product Performance dashboard
- Customer Funnel Analysis dashboard
- Retention and RFM Segmentation dashboard
- Interactive Month, Category, and Traffic Source slicers
- KPI cards and revenue trend visualizations
- Customer segment comparisons
- Funnel and cohort retention visualizations
- DAX measures for business metrics
- Cross-filtering and interactive report navigation

---

## Data Limitations

- The analysis is based on the available tables and records in the public `thelook_ecommerce` dataset.
- Missing customer identifiers in behavioral event data can affect user-level funnel analysis.
- Funnel conversion metrics depend on the selected session-level event definitions.
- Cohort retention is limited by the available purchase history and observation period.
- RFM segmentation depends on the selected analysis date and customer purchase history.
- Revenue, profit, and conversion metrics should be interpreted according to their respective SQL and DAX definitions.

---

## Author

**Shubham Kumar**

GitHub: [https://github.com/datacraft-shubh](#)  
LinkedIn: [https://www.linkedin.com/in/shubham-kumar-5488a8267/](#)  
Power BI Dashboard: [Add Your Dashboard Link](#)
