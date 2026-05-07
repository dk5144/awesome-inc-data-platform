USE awesome_inc_oltp;

-- =========================================================
--  PHASE 4: INCREMENTAL ETL PROCEDURES WITH CDC
-- =========================================================
-- CDC Strategy: Use tbl_last_dt on OLTP tables to detect
-- new/changed records since the last ETL run.
-- Pattern: Extract → Stage → Merge → Update Control
-- =========================================================

DELIMITER $$

-- =========================================================
-- PROCEDURE: sp_etl_extract_to_staging
-- Extracts changed records from OLTP into staging tables
-- using tbl_last_dt > last_etl_run (CDC logic)
-- =========================================================
DROP PROCEDURE IF EXISTS sp_etl_extract_to_staging$$

CREATE PROCEDURE sp_etl_extract_to_staging()
BEGIN
    DECLARE v_last_run_orders    TIMESTAMP;
    DECLARE v_last_run_customer  TIMESTAMP;
    DECLARE v_last_run_product   TIMESTAMP;
    DECLARE v_last_run_returns   TIMESTAMP;

    -- ---------------------------------------------------------
    -- Get last ETL run timestamps from control table
    -- ---------------------------------------------------------
    SELECT last_etl_run INTO v_last_run_orders
    FROM etl_control WHERE table_name = 'orders';

    SELECT last_etl_run INTO v_last_run_customer
    FROM etl_control WHERE table_name = 'customer';

    SELECT last_etl_run INTO v_last_run_product
    FROM etl_control WHERE table_name = 'product';

    SELECT last_etl_run INTO v_last_run_returns
    FROM etl_control WHERE table_name = 'returns';

    -- ---------------------------------------------------------
    -- STAGE 1: STG_DIM_DATE (from orders with changed dates)
    -- ---------------------------------------------------------
    TRUNCATE TABLE stg_dim_date;

    INSERT INTO stg_dim_date (
        date_key, full_date, day_num, month_num, month_name,
        quarter_num, year_num, weekday_num, weekday_name, is_weekend
    )
    SELECT DISTINCT
        CAST(DATE_FORMAT(o.order_date, '%Y%m%d') AS UNSIGNED),
        o.order_date,
        DAY(o.order_date),
        MONTH(o.order_date),
        MONTHNAME(o.order_date),
        QUARTER(o.order_date),
        YEAR(o.order_date),
        DAYOFWEEK(o.order_date),
        DAYNAME(o.order_date),
        CASE WHEN DAYOFWEEK(o.order_date) IN (1, 7) THEN 'Y' ELSE 'N' END
    FROM orders o
    WHERE o.order_date IS NOT NULL
      AND o.tbl_last_dt > v_last_run_orders;

    -- ---------------------------------------------------------
    -- STAGE 2: STG_DIM_CUSTOMER (changed customers)
    -- ---------------------------------------------------------
    TRUNCATE TABLE stg_dim_customer;

    INSERT INTO stg_dim_customer (
        customer_id, customer_name, segment_name,
        city, state, country, region, market, postal_code
    )
    SELECT
        c.customer_id,
        c.customer_name,
        s.segment_name,
        c.city,
        c.state,
        c.country,
        c.region,
        c.market,
        c.postal_code
    FROM customer c
    LEFT JOIN segment s ON c.segment_row_id = s.row_id
    WHERE c.tbl_last_dt > v_last_run_customer;

    -- ---------------------------------------------------------
    -- STAGE 3: STG_DIM_PRODUCT (changed products)
    -- ---------------------------------------------------------
    TRUNCATE TABLE stg_dim_product;

    INSERT INTO stg_dim_product (
        product_id, product_name, sub_category_name, category_name
    )
    SELECT
        p.product_id,
        p.product_name,
        sc.sub_category_name,
        cat.category_name
    FROM product p
    LEFT JOIN sub_category sc ON p.sub_category_row_id = sc.row_id
    LEFT JOIN category cat    ON sc.category_row_id = cat.row_id
    WHERE p.tbl_last_dt > v_last_run_product;

    -- ---------------------------------------------------------
    -- STAGE 4: STG_DIM_RETURN_STATUS (static, refresh always)
    -- ---------------------------------------------------------
    TRUNCATE TABLE stg_dim_return_status;

    INSERT IGNORE INTO stg_dim_return_status (returned_flag, return_description)
    VALUES ('Yes', 'Returned'), ('No', 'Not Returned');

    -- ---------------------------------------------------------
    -- STAGE 5: STG_FACT_SALES (changed order_details/returns)
    -- ---------------------------------------------------------
    TRUNCATE TABLE stg_fact_sales;

    INSERT INTO stg_fact_sales (
        date_key, customer_id, product_id, returned_flag,
        order_id, order_detail_id, ship_date, ship_mode,
        order_priority, quantity, sales_amount, discount,
        profit, shipping_cost
    )
    SELECT
        CAST(DATE_FORMAT(o.order_date, '%Y%m%d') AS UNSIGNED),
        c.customer_id,
        od.product_id,
        CASE WHEN r.order_detail_row_id IS NOT NULL THEN 'Yes' ELSE 'No' END,
        o.order_id,
        od.row_id,
        od.ship_date,
        o.ship_mode,
        o.order_priority,
        od.quantity,
        od.sales,
        od.discount,
        od.profit,
        od.shipping_cost
    FROM order_detail od
    JOIN orders o    ON od.order_id = o.order_id
    JOIN customer c  ON o.customer_row_id = c.row_id
    LEFT JOIN returns r ON r.order_detail_row_id = od.row_id
    WHERE od.tbl_last_dt > v_last_run_orders
       OR o.tbl_last_dt  > v_last_run_orders
       OR r.tbl_last_dt  > v_last_run_returns;

END$$


-- =========================================================
-- PROCEDURE: sp_etl_load_dimensions
-- Merges staged data into dimension tables
-- Uses INSERT...ON DUPLICATE KEY UPDATE (MySQL MERGE equiv.)
-- =========================================================
DROP PROCEDURE IF EXISTS sp_etl_load_dimensions$$

CREATE PROCEDURE sp_etl_load_dimensions()
BEGIN
    DECLARE v_rows INT;

    -- ---------------------------------------------------------
    -- MERGE into DIM_DATE
    -- ---------------------------------------------------------
    INSERT INTO dim_date (
        date_key, full_date, day_num, month_num, month_name,
        quarter_num, year_num, weekday_num, weekday_name, is_weekend
    )
    SELECT
        date_key, full_date, day_num, month_num, month_name,
        quarter_num, year_num, weekday_num, weekday_name, is_weekend
    FROM stg_dim_date s
    ON DUPLICATE KEY UPDATE
        full_date    = s.full_date,
        day_num      = s.day_num,
        month_num    = s.month_num,
        month_name   = s.month_name,
        quarter_num  = s.quarter_num,
        year_num     = s.year_num,
        weekday_num  = s.weekday_num,
        weekday_name = s.weekday_name,
        is_weekend   = s.is_weekend;

    SELECT ROW_COUNT() INTO v_rows;
    UPDATE etl_control SET last_status = 'SUCCESS', rows_processed = v_rows
    WHERE table_name = 'orders';

    -- ---------------------------------------------------------
    -- MERGE into DIM_CUSTOMER
    -- ---------------------------------------------------------
    INSERT INTO dim_customer (
        customer_id, customer_name, segment_name,
        city, state, country, region, market, postal_code
    )
    SELECT
        customer_id, customer_name, segment_name,
        city, state, country, region, market, postal_code
    FROM stg_dim_customer s
    ON DUPLICATE KEY UPDATE
        customer_name = s.customer_name,
        segment_name  = s.segment_name,
        city          = s.city,
        state         = s.state,
        country       = s.country,
        region        = s.region,
        market        = s.market,
        postal_code   = s.postal_code;

    SELECT ROW_COUNT() INTO v_rows;
    UPDATE etl_control SET last_status = 'SUCCESS', rows_processed = v_rows
    WHERE table_name = 'customer';

    -- ---------------------------------------------------------
    -- MERGE into DIM_PRODUCT
    -- ---------------------------------------------------------
    INSERT INTO dim_product (
        product_id, product_name, sub_category_name, category_name
    )
    SELECT
        product_id, product_name, sub_category_name, category_name
    FROM stg_dim_product s
    ON DUPLICATE KEY UPDATE
        product_name       = s.product_name,
        sub_category_name  = s.sub_category_name,
        category_name      = s.category_name;

    SELECT ROW_COUNT() INTO v_rows;
    UPDATE etl_control SET last_status = 'SUCCESS', rows_processed = v_rows
    WHERE table_name = 'product';

    -- ---------------------------------------------------------
    -- MERGE into DIM_RETURN_STATUS
    -- ---------------------------------------------------------
    INSERT INTO dim_return_status (returned_flag, return_description)
    SELECT returned_flag, return_description
    FROM stg_dim_return_status s
    ON DUPLICATE KEY UPDATE
        return_description = s.return_description;

    SELECT ROW_COUNT() INTO v_rows;
    UPDATE etl_control SET last_status = 'SUCCESS', rows_processed = v_rows
    WHERE table_name = 'returns';

END$$


-- =========================================================
-- PROCEDURE: sp_etl_load_fact_sales
-- Merges staged data into fact_sales table
-- Resolves surrogate keys from dimension tables
-- =========================================================
DROP PROCEDURE IF EXISTS sp_etl_load_fact_sales$$

CREATE PROCEDURE sp_etl_load_fact_sales()
BEGIN
    DECLARE v_rows INT;

    -- Delete existing fact rows for changed order_details
    -- (handles updates to existing transactions)
    DELETE fs FROM fact_sales fs
    INNER JOIN stg_fact_sales stg
        ON fs.order_detail_id = stg.order_detail_id;

    -- Re-insert with current data and resolved surrogate keys
    INSERT INTO fact_sales (
        date_key, customer_key, product_key, return_status_key,
        order_id, order_detail_id, ship_date, ship_mode,
        order_priority, quantity, sales_amount, discount,
        profit, shipping_cost
    )
    SELECT
        stg.date_key,
        dc.customer_key,
        dp.product_key,
        drs.return_status_key,
        stg.order_id,
        stg.order_detail_id,
        stg.ship_date,
        stg.ship_mode,
        stg.order_priority,
        stg.quantity,
        stg.sales_amount,
        stg.discount,
        stg.profit,
        stg.shipping_cost
    FROM stg_fact_sales stg
    JOIN dim_customer dc      ON dc.customer_id = stg.customer_id
    JOIN dim_product dp       ON dp.product_id = stg.product_id
    JOIN dim_return_status drs ON drs.returned_flag = stg.returned_flag;

    SELECT ROW_COUNT() INTO v_rows;
    UPDATE etl_control SET last_status = 'SUCCESS', rows_processed = v_rows
    WHERE table_name = 'order_detail';

END$$


-- =========================================================
-- PROCEDURE: sp_etl_update_control
-- Updates the last_etl_run timestamp after successful run
-- =========================================================
DROP PROCEDURE IF EXISTS sp_etl_update_control$$

CREATE PROCEDURE sp_etl_update_control()
BEGIN
    UPDATE etl_control
    SET last_etl_run = CURRENT_TIMESTAMP()
    WHERE last_status = 'SUCCESS';
END$$


-- =========================================================
-- MASTER PROCEDURE: sp_run_incremental_etl
-- Orchestrates the full ETL pipeline
-- =========================================================
DROP PROCEDURE IF EXISTS sp_run_incremental_etl$$

CREATE PROCEDURE sp_run_incremental_etl()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Log failure on any error
        UPDATE etl_control SET last_status = 'FAILED';
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Step 1: Extract changed records into staging
    CALL sp_etl_extract_to_staging();

    -- Step 2: Load dimensions (merge pattern)
    CALL sp_etl_load_dimensions();

    -- Step 3: Load fact table
    CALL sp_etl_load_fact_sales();

    -- Step 4: Update CDC watermarks
    CALL sp_etl_update_control();

    COMMIT;

    -- Show ETL summary
    SELECT table_name, last_etl_run, last_status, rows_processed, updated_at
    FROM etl_control
    ORDER BY table_name;

END$$

DELIMITER ;
