-- 03_cohorts.sql
-- Monthly cohort retention: of the customers who first bought in month X,
-- what share bought again 1, 2, 3 ... months later?

CREATE OR REPLACE TABLE cohort_retention AS
WITH first_month AS (
    SELECT customer_id, MIN(invoice_month) AS cohort_month
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT s.customer_id, f.cohort_month,
           DATE_DIFF('month', f.cohort_month, s.invoice_month) AS months_since_first
    FROM sales s
    JOIN first_month f USING (customer_id)
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS customers
    FROM first_month GROUP BY cohort_month
)
SELECT a.cohort_month, c.customers AS cohort_customers, a.months_since_first,
       COUNT(*) AS active_customers,
       ROUND(100.0 * COUNT(*) / c.customers, 1) AS retention_pct
FROM activity a
JOIN cohort_size c USING (cohort_month)
GROUP BY a.cohort_month, c.customers, a.months_since_first
ORDER BY a.cohort_month, a.months_since_first;
