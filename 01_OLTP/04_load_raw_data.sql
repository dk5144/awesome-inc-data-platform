 USE awesome_inc_oltp;
LOAD DATA LOCAL INFILE '/path/to/your/data/Awesome_Inc_Superstore_Orders.csv'
INTO TABLE raw_orders
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(row_id,
 order_id,
 order_date,
 ship_date,
 ship_mode,
 customer_id,
 customer_name,
 segment,
 postal_code,
 city,
 state,
 country,
 region,
 market,
 product_id,
 category,
 sub_category,
 product_name,
 sales,
 quantity,
 discount,
 profit,
 shipping_cost,
 order_priority);


LOAD DATA LOCAL INFILE '/path/to/your/data/Awesome_Inc_Superstore_Returns.csv'
INTO TABLE raw_returns
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(returned,
 order_id,
 region);



Use awesome_inc_oltp;
SELECT COUNT(*) AS orders_raw_count FROM raw_orders;
SELECT COUNT(*) AS returns_raw_count FROM raw_returns;