USE awesome_inc_oltp;

-- =========================================================
--  PHASE 4: ETL STAGING TABLES & CDC CONTROL
-- =========================================================

-- ---------------------------------------------------------
-- ETL CONTROL TABLE
-- Tracks the last successful ETL run timestamp per table
-- CDC uses this to pull only changed/new records
-- ---------------------------------------------------------
DROP TABLE IF EXISTS etl_control;

CREATE TABLE etl_control (
    table_name       VARCHAR(50) PRIMARY KEY,
    last_etl_run     TIMESTAMP NOT NULL DEFAULT '1970-01-01 00:00:00',
    last_status      VARCHAR(20) DEFAULT 'SUCCESS',
    rows_processed   INT DEFAULT 0,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Initialize control rows for each OLTP source table
INSERT INTO etl_control (table_name) VALUES
    ('segment'),
    ('category'),
    ('sub_category'),
    ('product'),
    ('customer'),
    ('orders'),
    ('order_detail'),
    ('returns');

-- ---------------------------------------------------------
-- STAGING TABLE: STG_DIM_DATE
-- ---------------------------------------------------------
DROP TABLE IF EXISTS stg_dim_date;

CREATE TABLE stg_dim_date (
    date_key         INT PRIMARY KEY,
    full_date        DATE NOT NULL,
    day_num          INT NOT NULL,
    month_num        INT NOT NULL,
    month_name       VARCHAR(20) NOT NULL,
    quarter_num      INT NOT NULL,
    year_num         INT NOT NULL,
    weekday_num      INT NOT NULL,
    weekday_name     VARCHAR(20) NOT NULL,
    is_weekend       CHAR(1)
);

-- ---------------------------------------------------------
-- STAGING TABLE: STG_DIM_CUSTOMER
-- ---------------------------------------------------------
DROP TABLE IF EXISTS stg_dim_customer;

CREATE TABLE stg_dim_customer (
    customer_id      VARCHAR(50) PRIMARY KEY,
    customer_name    VARCHAR(100),
    segment_name     VARCHAR(50),
    city             VARCHAR(100),
    state            VARCHAR(100),
    country          VARCHAR(100),
    region           VARCHAR(100),
    market           VARCHAR(50),
    postal_code      VARCHAR(20)
);

-- ---------------------------------------------------------
-- STAGING TABLE: STG_DIM_PRODUCT
-- ---------------------------------------------------------
DROP TABLE IF EXISTS stg_dim_product;

CREATE TABLE stg_dim_product (
    product_id           VARCHAR(50) PRIMARY KEY,
    product_name         VARCHAR(255),
    sub_category_name    VARCHAR(100),
    category_name        VARCHAR(100)
);

-- ---------------------------------------------------------
-- STAGING TABLE: STG_DIM_RETURN_STATUS
-- ---------------------------------------------------------
DROP TABLE IF EXISTS stg_dim_return_status;

CREATE TABLE stg_dim_return_status (
    returned_flag        VARCHAR(10) PRIMARY KEY,
    return_description   VARCHAR(30)
);

-- ---------------------------------------------------------
-- STAGING TABLE: STG_FACT_SALES
-- ---------------------------------------------------------
DROP TABLE IF EXISTS stg_fact_sales;

CREATE TABLE stg_fact_sales (
    date_key              INT NOT NULL,
    customer_id           VARCHAR(50) NOT NULL,
    product_id            VARCHAR(50) NOT NULL,
    returned_flag         VARCHAR(10) NOT NULL,
    order_id              VARCHAR(50) NOT NULL,
    order_detail_id       INT NOT NULL,
    ship_date             DATE,
    ship_mode             VARCHAR(50),
    order_priority        VARCHAR(50),
    quantity              INT,
    sales_amount          DECIMAL(12,2),
    discount              DECIMAL(10,4),
    profit                DECIMAL(12,2),
    shipping_cost         DECIMAL(12,2),
    PRIMARY KEY (order_detail_id)
);
