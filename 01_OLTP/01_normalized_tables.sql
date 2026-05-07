 USE awesome_inc_oltp;
CREATE TABLE segment (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  segment_name VARCHAR(50) UNIQUE,
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE category (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) UNIQUE,
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE sub_category (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  sub_category_name VARCHAR(100),
  category_row_id INT,
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (sub_category_name, category_row_id),
  FOREIGN KEY (category_row_id) REFERENCES category(row_id)
);

CREATE TABLE product (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  product_id VARCHAR(50) UNIQUE,
  product_name VARCHAR(255),
  sub_category_row_id INT,
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (sub_category_row_id) REFERENCES sub_category(row_id)
);

CREATE TABLE customer (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id VARCHAR(50) UNIQUE,
  customer_name VARCHAR(100),
  segment_row_id INT,
  city VARCHAR(100),
  state VARCHAR(100),
  country VARCHAR(100),
  region VARCHAR(100),
  market VARCHAR(50),
  postal_code VARCHAR(20),
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (segment_row_id) REFERENCES segment(row_id)
);

CREATE TABLE orders (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id VARCHAR(50) UNIQUE,
  order_date DATE,
  ship_mode VARCHAR(50),
  order_priority VARCHAR(50),
  customer_row_id INT,
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_row_id) REFERENCES customer(row_id)
);

CREATE TABLE order_detail (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id VARCHAR(50),
  product_id VARCHAR(50),
  ship_date DATE,
  sales DECIMAL(12,2),
  quantity INT,
  discount DECIMAL(10,4),
  profit DECIMAL(12,2),
  shipping_cost DECIMAL(12,2),
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES product(product_id)
);

CREATE TABLE returns (
  row_id INT AUTO_INCREMENT PRIMARY KEY,
  order_detail_row_id INT,
  returned_flag VARCHAR(10),
  region VARCHAR(100),
  tbl_last_dt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (order_detail_row_id) REFERENCES order_detail(row_id)
);