USE awesome_inc_oltp;

-- =========================================================
-- LOAD STAR SCHEMA
-- =========================================================
INSERT INTO dim_date (
    date_key,
    full_date,
    day_num,
    month_num,
    month_name,
    quarter_num,
    year_num,
    weekday_num,
    weekday_name,
    is_weekend
)
SELECT DISTINCT
    CAST(DATE_FORMAT(o.order_date, '%Y%m%d') AS UNSIGNED) AS date_key,
    o.order_date AS full_date,
    DAY(o.order_date) AS day_num,
    MONTH(o.order_date) AS month_num,
    MONTHNAME(o.order_date) AS month_name,
    QUARTER(o.order_date) AS quarter_num,
    YEAR(o.order_date) AS year_num,
    DAYOFWEEK(o.order_date) AS weekday_num,
    DAYNAME(o.order_date) AS weekday_name,
    CASE
        WHEN DAYOFWEEK(o.order_date) IN (1, 7) THEN 'Y'
        ELSE 'N'
    END AS is_weekend
FROM orders o
WHERE o.order_date IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM dim_date d
      WHERE d.date_key = CAST(DATE_FORMAT(o.order_date, '%Y%m%d') AS UNSIGNED)
  );

-- =========================================================
-- DIM_CUSTOMER
-- =========================================================
INSERT INTO dim_customer (
    customer_id,
    customer_name,
    segment_name,
    city,
    state,
    country,
    region,
    market,
    postal_code
)
SELECT
    c.customer_id,
    c.customer_name,
    s.segment_name,
    c.city,
    c.state,
    c.country,
    c.region,
    c.market,
    c.postal_code
FROM customer c
LEFT JOIN segment s
    ON c.segment_row_id = s.row_id
WHERE NOT EXISTS (
    SELECT 1
    FROM dim_customer dc
    WHERE dc.customer_id = c.customer_id
);

-- =========================================================
-- DIM_PRODUCT
-- =========================================================
INSERT INTO dim_product (
    product_id,
    product_name,
    sub_category_name,
    category_name
)
SELECT
    p.product_id,
    p.product_name,
    sc.sub_category_name,
    cat.category_name
FROM product p
LEFT JOIN sub_category sc
    ON p.sub_category_row_id = sc.row_id
LEFT JOIN category cat
    ON sc.category_row_id = cat.row_id
WHERE NOT EXISTS (
    SELECT 1
    FROM dim_product dp
    WHERE dp.product_id = p.product_id
);

-- =========================================================
-- DIM_RETURN_STATUS
-- =========================================================
INSERT INTO dim_return_status (returned_flag, return_description)
SELECT 'Yes', 'Returned'
WHERE NOT EXISTS (
    SELECT 1 FROM dim_return_status WHERE returned_flag = 'Yes'
);

INSERT INTO dim_return_status (returned_flag, return_description)
SELECT 'No', 'Not Returned'
WHERE NOT EXISTS (
    SELECT 1 FROM dim_return_status WHERE returned_flag = 'No'
);

-- =========================================================
-- FACT_SALES
-- Grain = one row per order_detail
-- =========================================================
INSERT INTO fact_sales (
    date_key,
    customer_key,
    product_key,
    return_status_key,
    order_id,
    order_detail_id,
    ship_date,
    ship_mode,
    order_priority,
    quantity,
    sales_amount,
    discount,
    profit,
    shipping_cost
)
SELECT
    CAST(DATE_FORMAT(o.order_date, '%Y%m%d') AS UNSIGNED) AS date_key,
    dc.customer_key,
    dp.product_key,
    drs.return_status_key,
    o.order_id,
    od.row_id,
    od.ship_date,
    o.ship_mode,
    o.order_priority,
    od.quantity,
    od.sales,
    od.discount,
    od.profit,
    od.shipping_cost
FROM order_detail od
JOIN orders o
    ON od.order_id = o.order_id
JOIN customer c
    ON o.customer_row_id = c.row_id
JOIN dim_customer dc
    ON dc.customer_id = c.customer_id
JOIN dim_product dp
    ON dp.product_id = od.product_id
LEFT JOIN returns r
    ON r.order_detail_row_id = od.row_id
JOIN dim_return_status drs
    ON drs.returned_flag = CASE
                              WHEN r.order_detail_row_id IS NOT NULL THEN 'Yes'
                              ELSE 'No'
                           END;