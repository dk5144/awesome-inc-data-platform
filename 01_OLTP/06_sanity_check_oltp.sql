 USE awesome_inc_oltp;
SELECT COUNT(*) AS segment_count FROM segment;
SELECT COUNT(*) AS category_count FROM category;
SELECT COUNT(*) AS sub_category_count FROM sub_category;
SELECT COUNT(*) AS product_count FROM product;
SELECT COUNT(*) AS customer_count FROM customer;
SELECT COUNT(*) AS orders_count FROM orders;
SELECT COUNT(*) AS order_detail_count FROM order_detail;
SELECT COUNT(*) AS returns_count FROM returns;

SELECT * FROM order_detail LIMIT 5;
SELECT * FROM returns LIMIT 5;