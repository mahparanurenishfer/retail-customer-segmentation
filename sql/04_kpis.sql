-- 04_kpis.sql
-- Headline business KPIs.

-- Monthly revenue, orders and average order value
CREATE OR REPLACE TABLE monthly_kpis AS
SELECT invoice_month,
       ROUND(SUM(revenue))                                 AS revenue,
       COUNT(DISTINCT invoice)                             AS orders,
       COUNT(DISTINCT customer_id)                         AS active_customers,
       ROUND(SUM(revenue) / COUNT(DISTINCT invoice), 2)    AS avg_order_value
FROM sales
GROUP BY invoice_month
ORDER BY invoice_month;

-- Revenue concentration: what share of revenue comes from the top 20% of customers?
CREATE OR REPLACE TABLE pareto AS
WITH ranked AS (
    SELECT customer_id, monetary,
           PERCENT_RANK() OVER (ORDER BY monetary DESC) AS pct_rank
    FROM rfm
)
SELECT ROUND(100.0 * SUM(CASE WHEN pct_rank < 0.20 THEN monetary END) / SUM(monetary), 1)
       AS top20_revenue_pct
FROM ranked;

-- Revenue by country (top 10)
CREATE OR REPLACE TABLE country_revenue AS
SELECT country, ROUND(SUM(revenue)) AS revenue,
       COUNT(DISTINCT customer_id) AS customers
FROM sales GROUP BY country ORDER BY revenue DESC LIMIT 10;
