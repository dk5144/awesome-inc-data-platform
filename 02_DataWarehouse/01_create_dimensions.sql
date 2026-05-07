 USE awesome_inc_oltp;
-- =========================================================
--  STAR SCHEMA DIMENSIONS
-- =========================================================
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_return_status;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;
DROP TABLE IF EXISTS dim_date;

-- =========================================================
-- DIM_DATE
-- =========================================================
CREATE TABLE dim_date (
    date_key         INT PRIMARY KEY,
    full_date        DATE NOT NULL,
    day_num          INT NOT NULL,
    month_num        INT NOT NULL,
    month_name       VARCHAR(20) NOT NULL,
    quarter_num      INT NOT NULL,
    year_num         INT NOT NULL,
    weekday_num      INT NOT NULL,
    weekday_name     VARCHAR(20) NOT NULL,
    is_weekend       CHAR(1) CHECK (is_weekend IN ('Y','N'))
);

-- =========================================================
-- DIM_CUSTOMER
-- Source: customer + segment
-- =========================================================
CREATE TABLE dim_customer (
    customer_key     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id      VARCHAR(50) NOT NULL,
    customer_name    VARCHAR(100),
    segment_name     VARCHAR(50),
    city             VARCHAR(100),
    state            VARCHAR(100),
    country          VARCHAR(100),
    region           VARCHAR(100),
    market           VARCHAR(50),
    postal_code      VARCHAR(20),
    CONSTRAINT uq_dim_customer UNIQUE (customer_id)
);

-- =========================================================
-- DIM_PRODUCT
-- Source: product + sub_category + category
-- Flattened hierarchy for analytics
-- =========================================================
CREATE TABLE dim_product (
    product_key          INT AUTO_INCREMENT PRIMARY KEY,
    product_id           VARCHAR(50) NOT NULL,
    product_name         VARCHAR(255),
    sub_category_name    VARCHAR(100),
    category_name        VARCHAR(100),
    CONSTRAINT uq_dim_product UNIQUE (product_id)
);

-- =========================================================
-- DIM_RETURN_STATUS
-- Simple dimension for return analytics
-- =========================================================
CREATE TABLE dim_return_status (
    return_status_key    INT AUTO_INCREMENT PRIMARY KEY,
    returned_flag        VARCHAR(10) NOT NULL,
    return_description   VARCHAR(30),
    CONSTRAINT uq_dim_return_status UNIQUE (returned_flag)
);