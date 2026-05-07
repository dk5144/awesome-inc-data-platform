USE awesome_inc_oltp;
SET SQL_SAFE_UPDATES = 0;

-- =========================================================
--  ETL & CDC SANITY CHECK
-- =========================================================

-- ---------------------------------------------------------
-- 1. ETL Control Table Status
-- ---------------------------------------------------------
SELECT '--- ETL CONTROL STATUS ---' AS section;
SELECT table_name, last_etl_run, last_status, rows_processed, updated_at
FROM etl_control
ORDER BY table_name;

-- ---------------------------------------------------------
-- 2. Staging Table Counts (should be 0 after first full load,
--    >0 only if there are new changes to process)
-- ---------------------------------------------------------
SELECT '--- STAGING TABLE COUNTS ---' AS section;
SELECT 'stg_dim_date'          AS table_name, COUNT(*) AS row_count FROM stg_dim_date
UNION ALL
SELECT 'stg_dim_customer',     COUNT(*) FROM stg_dim_customer
UNION ALL
SELECT 'stg_dim_product',      COUNT(*) FROM stg_dim_product
UNION ALL
SELECT 'stg_dim_return_status', COUNT(*) FROM stg_dim_return_status
UNION ALL
SELECT 'stg_fact_sales',       COUNT(*) FROM stg_fact_sales;

-- ---------------------------------------------------------
-- 3. Data Warehouse Table Counts
-- ---------------------------------------------------------
SELECT '--- DW TABLE COUNTS ---' AS section;
SELECT 'dim_date'          AS table_name, COUNT(*) AS row_count FROM dim_date
UNION ALL
SELECT 'dim_customer',     COUNT(*) FROM dim_customer
UNION ALL
SELECT 'dim_product',      COUNT(*) FROM dim_product
UNION ALL
SELECT 'dim_return_status', COUNT(*) FROM dim_return_status
UNION ALL
SELECT 'fact_sales',       COUNT(*) FROM fact_sales;

-- ---------------------------------------------------------
-- 4. CDC Test: Simulate a change and verify incremental load
-- ---------------------------------------------------------

-- Step A: Check current state of a customer
SELECT '--- CDC TEST: BEFORE UPDATE ---' AS section;
SELECT customer_id, customer_name, tbl_last_dt
FROM customer
WHERE row_id = 1;

SELECT customer_id, customer_name
FROM dim_customer
WHERE customer_id = (SELECT customer_id FROM customer WHERE row_id = 1);

-- Step B: Update a customer record in OLTP (triggers update tbl_last_dt)
UPDATE customer
SET customer_name = CONCAT(customer_name, '')  -- no-op change triggers tbl_last_dt update
WHERE row_id = 1;

-- Step C: Verify tbl_last_dt changed
SELECT '--- CDC TEST: AFTER OLTP UPDATE ---' AS section;
SELECT customer_id, customer_name, tbl_last_dt
FROM customer
WHERE row_id = 1;

-- Step D: Run incremental ETL
CALL sp_run_incremental_etl();

-- Step E: Verify the change flowed through
SELECT '--- CDC TEST: AFTER ETL RUN ---' AS section;
SELECT table_name, last_etl_run, last_status, rows_processed
FROM etl_control
WHERE table_name = 'customer';

-- ---------------------------------------------------------
-- 5. Referential Integrity Check
-- ---------------------------------------------------------
SELECT '--- REFERENTIAL INTEGRITY CHECK ---' AS section;

-- Fact rows with missing dimension keys
SELECT 'Orphan date keys' AS check_name,
       COUNT(*) AS orphan_count
FROM fact_sales fs
LEFT JOIN dim_date dd ON fs.date_key = dd.date_key
WHERE dd.date_key IS NULL;

SELECT 'Orphan customer keys' AS check_name,
       COUNT(*) AS orphan_count
FROM fact_sales fs
LEFT JOIN dim_customer dc ON fs.customer_key = dc.customer_key
WHERE dc.customer_key IS NULL;

SELECT 'Orphan product keys' AS check_name,
       COUNT(*) AS orphan_count
FROM fact_sales fs
LEFT JOIN dim_product dp ON fs.product_key = dp.product_key
WHERE dp.product_key IS NULL;

SELECT 'Orphan return status keys' AS check_name,
       COUNT(*) AS orphan_count
FROM fact_sales fs
LEFT JOIN dim_return_status drs ON fs.return_status_key = drs.return_status_key
WHERE drs.return_status_key IS NULL;

-- ---------------------------------------------------------
-- 6. OLTP vs DW Count Reconciliation
-- ---------------------------------------------------------
SELECT '--- OLTP vs DW RECONCILIATION ---' AS section;

SELECT
    (SELECT COUNT(DISTINCT order_date) FROM orders WHERE order_date IS NOT NULL) AS oltp_distinct_dates,
    (SELECT COUNT(*) FROM dim_date) AS dw_dim_date_count;

SELECT
    (SELECT COUNT(*) FROM customer) AS oltp_customer_count,
    (SELECT COUNT(*) FROM dim_customer) AS dw_dim_customer_count;

SELECT
    (SELECT COUNT(*) FROM product) AS oltp_product_count,
    (SELECT COUNT(*) FROM dim_product) AS dw_dim_product_count;

SELECT
    (SELECT COUNT(*) FROM order_detail) AS oltp_order_detail_count,
    (SELECT COUNT(*) FROM fact_sales) AS dw_fact_sales_count;
