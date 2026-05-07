 USE awesome_inc_oltp;
DELIMITER $$

CREATE TRIGGER ti_segment_default_date
BEFORE INSERT ON segment
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_segment_default_date
BEFORE UPDATE ON segment
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_category_default_date
BEFORE INSERT ON category
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_category_default_date
BEFORE UPDATE ON category
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_sub_category_default_date
BEFORE INSERT ON sub_category
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_sub_category_default_date
BEFORE UPDATE ON sub_category
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_product_default_date
BEFORE INSERT ON product
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_product_default_date
BEFORE UPDATE ON product
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_customer_default_date
BEFORE INSERT ON customer
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_customer_default_date
BEFORE UPDATE ON customer
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_orders_default_date
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_orders_default_date
BEFORE UPDATE ON orders
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_order_detail_default_date
BEFORE INSERT ON order_detail
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_order_detail_default_date
BEFORE UPDATE ON order_detail
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$


CREATE TRIGGER ti_returns_default_date
BEFORE INSERT ON returns
FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_returns_default_date
BEFORE UPDATE ON returns
FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$

DELIMITER ;