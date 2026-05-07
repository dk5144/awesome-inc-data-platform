USE awesome_inc_oltp;

-- =========================================================
--  HISTORY TABLES (Audit / SCD Type 2)
--  Track all changes to key OLTP entities for auditing
--  and historical analysis. Each history table captures
--  the old and new values along with the change timestamp.
-- =========================================================

-- ---------------------------------------------------------
-- CUSTOMER HISTORY
-- Tracks changes to customer name, segment, location
-- ---------------------------------------------------------
DROP TABLE IF EXISTS customer_history;

CREATE TABLE customer_history (
    history_id          INT AUTO_INCREMENT PRIMARY KEY,
    customer_row_id     INT NOT NULL,
    customer_id         VARCHAR(50) NOT NULL,
    customer_name_old   VARCHAR(100),
    customer_name_new   VARCHAR(100),
    segment_row_id_old  INT,
    segment_row_id_new  INT,
    city_old            VARCHAR(100),
    city_new            VARCHAR(100),
    state_old           VARCHAR(100),
    state_new           VARCHAR(100),
    country_old         VARCHAR(100),
    country_new         VARCHAR(100),
    region_old          VARCHAR(100),
    region_new          VARCHAR(100),
    market_old          VARCHAR(50),
    market_new          VARCHAR(50),
    action_type         VARCHAR(10) NOT NULL,
    action_timestamp    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action_user         VARCHAR(100) DEFAULT (CURRENT_USER())
);

-- ---------------------------------------------------------
-- ORDERS HISTORY
-- Tracks changes to order header information
-- ---------------------------------------------------------
DROP TABLE IF EXISTS orders_history;

CREATE TABLE orders_history (
    history_id              INT AUTO_INCREMENT PRIMARY KEY,
    order_row_id            INT NOT NULL,
    order_id                VARCHAR(50) NOT NULL,
    order_date_old          DATE,
    order_date_new          DATE,
    ship_mode_old           VARCHAR(50),
    ship_mode_new           VARCHAR(50),
    order_priority_old      VARCHAR(50),
    order_priority_new      VARCHAR(50),
    customer_row_id_old     INT,
    customer_row_id_new     INT,
    action_type             VARCHAR(10) NOT NULL,
    action_timestamp        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action_user             VARCHAR(100) DEFAULT (CURRENT_USER())
);

-- ---------------------------------------------------------
-- ORDER_DETAIL HISTORY
-- Tracks changes to line-item transactional data
-- ---------------------------------------------------------
DROP TABLE IF EXISTS order_detail_history;

CREATE TABLE order_detail_history (
    history_id          INT AUTO_INCREMENT PRIMARY KEY,
    detail_row_id       INT NOT NULL,
    order_id            VARCHAR(50),
    product_id          VARCHAR(50),
    ship_date_old       DATE,
    ship_date_new       DATE,
    sales_old           DECIMAL(12,2),
    sales_new           DECIMAL(12,2),
    quantity_old        INT,
    quantity_new        INT,
    discount_old        DECIMAL(10,4),
    discount_new        DECIMAL(10,4),
    profit_old          DECIMAL(12,2),
    profit_new          DECIMAL(12,2),
    shipping_cost_old   DECIMAL(12,2),
    shipping_cost_new   DECIMAL(12,2),
    action_type         VARCHAR(10) NOT NULL,
    action_timestamp    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action_user         VARCHAR(100) DEFAULT (CURRENT_USER())
);

-- ---------------------------------------------------------
-- PRODUCT HISTORY
-- Tracks changes to product details
-- ---------------------------------------------------------
DROP TABLE IF EXISTS product_history;

CREATE TABLE product_history (
    history_id              INT AUTO_INCREMENT PRIMARY KEY,
    product_row_id          INT NOT NULL,
    product_id              VARCHAR(50) NOT NULL,
    product_name_old        VARCHAR(255),
    product_name_new        VARCHAR(255),
    sub_category_row_id_old INT,
    sub_category_row_id_new INT,
    action_type             VARCHAR(10) NOT NULL,
    action_timestamp        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    action_user             VARCHAR(100) DEFAULT (CURRENT_USER())
);

-- =========================================================
--  HISTORY TRIGGERS
--  Capture INSERT and UPDATE actions into history tables
-- =========================================================

DELIMITER $$

-- ----- CUSTOMER HISTORY TRIGGERS -----

CREATE TRIGGER trg_customer_history_insert
AFTER INSERT ON customer
FOR EACH ROW
BEGIN
    INSERT INTO customer_history (
        customer_row_id, customer_id,
        customer_name_old, customer_name_new,
        segment_row_id_old, segment_row_id_new,
        city_old, city_new, state_old, state_new,
        country_old, country_new, region_old, region_new,
        market_old, market_new, action_type
    ) VALUES (
        NEW.row_id, NEW.customer_id,
        NULL, NEW.customer_name,
        NULL, NEW.segment_row_id,
        NULL, NEW.city, NULL, NEW.state,
        NULL, NEW.country, NULL, NEW.region,
        NULL, NEW.market, 'INSERT'
    );
END$$

CREATE TRIGGER trg_customer_history_update
AFTER UPDATE ON customer
FOR EACH ROW
BEGIN
    INSERT INTO customer_history (
        customer_row_id, customer_id,
        customer_name_old, customer_name_new,
        segment_row_id_old, segment_row_id_new,
        city_old, city_new, state_old, state_new,
        country_old, country_new, region_old, region_new,
        market_old, market_new, action_type
    ) VALUES (
        OLD.row_id, OLD.customer_id,
        OLD.customer_name, NEW.customer_name,
        OLD.segment_row_id, NEW.segment_row_id,
        OLD.city, NEW.city, OLD.state, NEW.state,
        OLD.country, NEW.country, OLD.region, NEW.region,
        OLD.market, NEW.market, 'UPDATE'
    );
END$$

-- ----- ORDERS HISTORY TRIGGERS -----

CREATE TRIGGER trg_orders_history_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO orders_history (
        order_row_id, order_id,
        order_date_old, order_date_new,
        ship_mode_old, ship_mode_new,
        order_priority_old, order_priority_new,
        customer_row_id_old, customer_row_id_new,
        action_type
    ) VALUES (
        NEW.row_id, NEW.order_id,
        NULL, NEW.order_date,
        NULL, NEW.ship_mode,
        NULL, NEW.order_priority,
        NULL, NEW.customer_row_id,
        'INSERT'
    );
END$$

CREATE TRIGGER trg_orders_history_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    INSERT INTO orders_history (
        order_row_id, order_id,
        order_date_old, order_date_new,
        ship_mode_old, ship_mode_new,
        order_priority_old, order_priority_new,
        customer_row_id_old, customer_row_id_new,
        action_type
    ) VALUES (
        OLD.row_id, OLD.order_id,
        OLD.order_date, NEW.order_date,
        OLD.ship_mode, NEW.ship_mode,
        OLD.order_priority, NEW.order_priority,
        OLD.customer_row_id, NEW.customer_row_id,
        'UPDATE'
    );
END$$

-- ----- ORDER_DETAIL HISTORY TRIGGERS -----

CREATE TRIGGER trg_order_detail_history_insert
AFTER INSERT ON order_detail
FOR EACH ROW
BEGIN
    INSERT INTO order_detail_history (
        detail_row_id, order_id, product_id,
        ship_date_old, ship_date_new,
        sales_old, sales_new,
        quantity_old, quantity_new,
        discount_old, discount_new,
        profit_old, profit_new,
        shipping_cost_old, shipping_cost_new,
        action_type
    ) VALUES (
        NEW.row_id, NEW.order_id, NEW.product_id,
        NULL, NEW.ship_date,
        NULL, NEW.sales,
        NULL, NEW.quantity,
        NULL, NEW.discount,
        NULL, NEW.profit,
        NULL, NEW.shipping_cost,
        'INSERT'
    );
END$$

CREATE TRIGGER trg_order_detail_history_update
AFTER UPDATE ON order_detail
FOR EACH ROW
BEGIN
    INSERT INTO order_detail_history (
        detail_row_id, order_id, product_id,
        ship_date_old, ship_date_new,
        sales_old, sales_new,
        quantity_old, quantity_new,
        discount_old, discount_new,
        profit_old, profit_new,
        shipping_cost_old, shipping_cost_new,
        action_type
    ) VALUES (
        OLD.row_id, OLD.order_id, OLD.product_id,
        OLD.ship_date, NEW.ship_date,
        OLD.sales, NEW.sales,
        OLD.quantity, NEW.quantity,
        OLD.discount, NEW.discount,
        OLD.profit, NEW.profit,
        OLD.shipping_cost, NEW.shipping_cost,
        'UPDATE'
    );
END$$

-- ----- PRODUCT HISTORY TRIGGERS -----

CREATE TRIGGER trg_product_history_insert
AFTER INSERT ON product
FOR EACH ROW
BEGIN
    INSERT INTO product_history (
        product_row_id, product_id,
        product_name_old, product_name_new,
        sub_category_row_id_old, sub_category_row_id_new,
        action_type
    ) VALUES (
        NEW.row_id, NEW.product_id,
        NULL, NEW.product_name,
        NULL, NEW.sub_category_row_id,
        'INSERT'
    );
END$$

CREATE TRIGGER trg_product_history_update
AFTER UPDATE ON product
FOR EACH ROW
BEGIN
    INSERT INTO product_history (
        product_row_id, product_id,
        product_name_old, product_name_new,
        sub_category_row_id_old, sub_category_row_id_new,
        action_type
    ) VALUES (
        OLD.row_id, OLD.product_id,
        OLD.product_name, NEW.product_name,
        OLD.sub_category_row_id, NEW.sub_category_row_id,
        'UPDATE'
    );
END$$

DELIMITER ;

-- =========================================================
-- VERIFY HISTORY TABLES
-- =========================================================
SELECT 'customer_history' AS table_name, COUNT(*) AS row_count FROM customer_history
UNION ALL
SELECT 'orders_history', COUNT(*) FROM orders_history
UNION ALL
SELECT 'order_detail_history', COUNT(*) FROM order_detail_history
UNION ALL
SELECT 'product_history', COUNT(*) FROM product_history;

-- Test: update a customer and check history
UPDATE customer SET customer_name = customer_name WHERE row_id = 1;

SELECT * FROM customer_history WHERE customer_row_id = 1 ORDER BY history_id DESC LIMIT 5;
