 USE awesome_inc_oltp;
-- =========================================================
--  FACT TABLE
-- =========================================================
CREATE TABLE fact_sales (
    sales_key             INT AUTO_INCREMENT PRIMARY KEY,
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
    CONSTRAINT fk_fact_sales_date
        FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fact_sales_customer
        FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    CONSTRAINT fk_fact_sales_product
        FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    CONSTRAINT fk_fact_sales_return_status
        FOREIGN KEY (return_status_key) REFERENCES dim_return_status(return_status_key)
);
CREATE INDEX idx_fact_sales_date           ON fact_sales(date_key);
CREATE INDEX idx_fact_sales_customer       ON fact_sales(customer_key);
CREATE INDEX idx_fact_sales_product        ON fact_sales(product_key);
CREATE INDEX idx_fact_sales_return_status  ON fact_sales(return_status_key);
CREATE INDEX idx_fact_sales_order_id       ON fact_sales(order_id);