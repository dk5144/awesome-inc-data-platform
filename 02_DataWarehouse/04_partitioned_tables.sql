USE awesome_inc_oltp;

-- =========================================================
--  PARTITIONED FACT TABLE
--  fact_sales_partitioned: Partitioned by year_num
--  derived from date_key (YYYYMMDD format)
-- =========================================================
--  MySQL Limitation: Partitioned tables cannot have 
--  foreign key constraints. Therefore, we create a 
--  separate partitioned copy of fact_sales for analytical
--  queries while keeping the original with FK integrity.
-- =========================================================

DROP TABLE IF EXISTS fact_sales_partitioned;

CREATE TABLE fact_sales_partitioned (
    sales_key             INT AUTO_INCREMENT,
    date_key              INT NOT NULL,
    customer_key          INT NOT NULL,
    product_key           INT NOT NULL,
    return_status_key     INT NOT NULL,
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
    year_num              INT NOT NULL,
    PRIMARY KEY (sales_key, year_num)
)
PARTITION BY RANGE (year_num) (
    PARTITION p2011 VALUES LESS THAN (2012),
    PARTITION p2012 VALUES LESS THAN (2013),
    PARTITION p2013 VALUES LESS THAN (2014),
    PARTITION p2014 VALUES LESS THAN (2015),
    PARTITION p2015 VALUES LESS THAN (2016),
    PARTITION p_future VALUES LESS THAN MAXVALUE
);

-- =========================================================
-- POPULATE PARTITIONED TABLE FROM EXISTING FACT + DIM_DATE
-- =========================================================
INSERT INTO fact_sales_partitioned (
    date_key, customer_key, product_key, return_status_key,
    order_id, order_detail_id, ship_date, ship_mode,
    order_priority, quantity, sales_amount, discount,
    profit, shipping_cost, year_num
)
SELECT
    fs.date_key,
    fs.customer_key,
    fs.product_key,
    fs.return_status_key,
    fs.order_id,
    fs.order_detail_id,
    fs.ship_date,
    fs.ship_mode,
    fs.order_priority,
    fs.quantity,
    fs.sales_amount,
    fs.discount,
    fs.profit,
    fs.shipping_cost,
    dd.year_num
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key;

-- =========================================================
-- INDEXES ON PARTITIONED TABLE
-- =========================================================
CREATE INDEX idx_part_date       ON fact_sales_partitioned(date_key);
CREATE INDEX idx_part_customer   ON fact_sales_partitioned(customer_key);
CREATE INDEX idx_part_product    ON fact_sales_partitioned(product_key);
CREATE INDEX idx_part_order      ON fact_sales_partitioned(order_id);

-- =========================================================
-- VERIFY PARTITIONING
-- =========================================================

-- Check total record count matches original
SELECT 
    (SELECT COUNT(*) FROM fact_sales) AS original_count,
    (SELECT COUNT(*) FROM fact_sales_partitioned) AS partitioned_count;

-- Check row distribution across partitions
SELECT 
    PARTITION_NAME,
    TABLE_ROWS,
    AVG_ROW_LENGTH,
    DATA_LENGTH
FROM INFORMATION_SCHEMA.PARTITIONS
WHERE TABLE_SCHEMA = 'awesome_inc_oltp'
  AND TABLE_NAME = 'fact_sales_partitioned'
ORDER BY PARTITION_NAME;

-- Demonstrate partition pruning: query only 2014 data
-- MySQL will only scan partition p2014
EXPLAIN SELECT COUNT(*), SUM(sales_amount)
FROM fact_sales_partitioned
WHERE year_num = 2014;

-- Compare performance: full table vs partition-pruned query
SELECT year_num, COUNT(*) AS order_count, 
       SUM(sales_amount) AS total_sales,
       SUM(profit) AS total_profit
FROM fact_sales_partitioned
WHERE year_num = 2014
GROUP BY year_num;
