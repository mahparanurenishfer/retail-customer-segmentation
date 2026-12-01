-- 02_rfm.sql
-- RFM segmentation: score every known customer on Recency, Frequency, Monetary value.
-- Snapshot date = the day after the last invoice in the data.

CREATE OR REPLACE TABLE rfm AS
WITH snapshot AS (
    SELECT MAX(invoice_date) + INTERVAL 1 DAY AS snap FROM sales
),
base AS (
    SELECT
        customer_id,
        DATE_DIFF('day', MAX(invoice_date), (SELECT snap FROM snapshot)) AS recency_days,
        COUNT(DISTINCT invoice)                                          AS frequency,
        SUM(revenue)                                                     AS monetary
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
scored AS (
    SELECT *,
        6 - NTILE(5) OVER (ORDER BY recency_days, customer_id)AS r_score,   -- recent buyers score 5 (customer_id breaks ties so results are repeatable)
        NTILE(5) OVER (ORDER BY frequency, monetary, customer_id)AS f_score,   -- frequent buyers score 5
        NTILE(5) OVER (ORDER BY monetary, customer_id)AS m_score    -- big spenders score 5
    FROM base
)
SELECT *,
    CASE
        WHEN r_score >= 4 AND f_score >= 4                 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3                 THEN 'Loyal'
        WHEN r_score >= 4 AND f_score <= 2                 THEN 'New / promising'
        WHEN r_score <= 2 AND f_score >= 4                 THEN 'Can''t lose them'
        WHEN r_score <= 2 AND f_score = 3                  THEN 'At risk'
        WHEN r_score = 3  AND f_score <= 2                 THEN 'Needs attention'
        ELSE                                                    'Hibernating'
    END AS segment
FROM scored;

-- Segment summary used in the README
CREATE OR REPLACE TABLE segment_summary AS
SELECT
    segment,
    COUNT(*)                                         AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)               AS pct_customers,
    ROUND(SUM(monetary))                             AS revenue,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1)     AS pct_revenue,
    ROUND(MEDIAN(recency_days))                      AS median_recency_days,
    ROUND(MEDIAN(frequency), 1)                      AS median_orders,
    ROUND(MEDIAN(monetary))                          AS median_spend
FROM rfm
GROUP BY segment
ORDER BY revenue DESC;
