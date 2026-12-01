-- 01_clean.sql
-- Turn the raw transaction lines into a clean sales table.
-- Input:  raw   (one row per invoice line, loaded from online_retail_II.csv)
-- Output: sales (valid product sales), cancellations (returned/cancelled lines)

-- 1. Remove exact duplicate lines (the same line was recorded twice)
CREATE OR REPLACE TABLE dedup AS
SELECT DISTINCT * FROM raw;

-- 2. Cancellations: invoice numbers starting with 'C'
CREATE OR REPLACE TABLE cancellations AS
SELECT *, Quantity * Price AS line_value
FROM dedup
WHERE Invoice LIKE 'C%';

-- 3. Clean sales lines
CREATE OR REPLACE TABLE sales AS
SELECT
    Invoice                                  AS invoice,
    StockCode                                AS stock_code,
    TRIM(Description)                        AS description,
    Quantity                                 AS quantity,
    InvoiceDate                              AS invoice_ts,
    CAST(InvoiceDate AS DATE)                AS invoice_date,
    DATE_TRUNC('month', InvoiceDate)::DATE   AS invoice_month,
    Price                                    AS unit_price,
    Quantity * Price                         AS revenue,
    CAST("Customer ID" AS INTEGER)           AS customer_id,   -- NULL = guest checkout
    Country                                  AS country
FROM dedup
WHERE Invoice NOT LIKE 'C%'                  -- not a cancellation
  AND Quantity > 0                           -- no stock adjustments
  AND Price > 0                              -- no free/zero-priced lines
  AND (regexp_matches(StockCode, '^[0-9]{5}')   -- real products only:
       OR StockCode LIKE 'DCGS%');              -- drops POSTAGE, fees, manual adjustments, tests
