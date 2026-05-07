 USE awesome_inc_oltp;
INSERT INTO segment (segment_name)
SELECT DISTINCT segment
FROM raw_orders
WHERE segment IS NOT NULL;

INSERT INTO category (category_name)
SELECT DISTINCT category
FROM raw_orders
WHERE category IS NOT NULL;

INSERT INTO sub_category (sub_category_name, category_row_id)
SELECT DISTINCT ro.sub_category, c.row_id
FROM raw_orders ro
JOIN category c ON c.category_name = ro.category
WHERE ro.sub_category IS NOT NULL;

INSERT INTO product (product_id, product_name, sub_category_row_id)
SELECT DISTINCT ro.product_id, ro.product_name, sc.row_id
FROM raw_orders ro
JOIN category c
  ON c.category_name = ro.category
JOIN sub_category sc
  ON sc.sub_category_name = ro.sub_category
 AND sc.category_row_id = c.row_id
WHERE ro.product_id IS NOT NULL;

INSERT IGNORE INTO customer (
  customer_id,
  customer_name,
  segment_row_id,
  city,
  state,
  country,
  region,
  market,
  postal_code
)
SELECT DISTINCT
  ro.customer_id,
  ro.customer_name,
  s.row_id,
  ro.city,
  ro.state,
  ro.country,
  ro.region,
  ro.market,
  ro.postal_code
FROM raw_orders ro
JOIN segment s 
  ON s.segment_name = ro.segment
WHERE ro.customer_id IS NOT NULL;

INSERT INTO orders (
  order_id,
  order_date,
  ship_mode,
  order_priority,
  customer_row_id
)
SELECT
  ro.order_id,
  STR_TO_DATE(MIN(ro.order_date), '%m/%d/%Y') AS order_date,
  MIN(ro.ship_mode) AS ship_mode,
  MIN(ro.order_priority) AS order_priority,
  MIN(c.row_id) AS customer_row_id
FROM raw_orders ro
JOIN customer c
  ON c.customer_id = ro.customer_id
LEFT JOIN orders o
  ON o.order_id = ro.order_id
WHERE ro.order_id IS NOT NULL
  AND o.order_id IS NULL
GROUP BY ro.order_id;

INSERT INTO order_detail (
  order_id, product_id, ship_date, sales, quantity, discount, profit, shipping_cost
)
SELECT
  ro.order_id,
  ro.product_id,
  STR_TO_DATE(ro.ship_date, '%m/%d/%Y'),
  CAST(REPLACE(REPLACE(ro.sales, '$', ''), ',', '') AS DECIMAL(12,2)),
  ro.quantity,
  ro.discount,
  CAST(REPLACE(REPLACE(ro.profit, '$', ''), ',', '') AS DECIMAL(12,2)),
  ro.shipping_cost
FROM raw_orders ro
WHERE ro.order_id IS NOT NULL
  AND ro.product_id IS NOT NULL;

INSERT INTO returns (order_detail_row_id, returned_flag, region)
SELECT
  od.row_id,
  rr.returned,
  rr.region
FROM raw_returns rr
JOIN order_detail od
  ON od.order_id = rr.order_id;