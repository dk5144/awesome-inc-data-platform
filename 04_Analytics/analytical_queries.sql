USE awesome_inc_oltp;

-- =========================================================
--  DW ANALYTICAL QUERIES & REPORTS
--  SQL analytics against the star schema for Phase 5
-- =========================================================

-- =========================================================
-- REPORT 1: Annual Sales Performance Summary
-- Purpose: Track year-over-year revenue, profit, and 
--          order volume trends
-- =========================================================
SELECT 
    dd.year_num AS year,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    COUNT(*) AS total_line_items,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.shipping_cost), 2) AS total_shipping_cost,
    FORMAT(AVG(fs.sales_amount), 2) AS avg_sale_per_item,
    FORMAT(AVG(fs.discount), 4) AS avg_discount,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS profit_margin_pct
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.year_num
ORDER BY dd.year_num;

-- =========================================================
-- REPORT 2: Quarterly Revenue Trend
-- Purpose: Identify seasonal patterns in sales
-- =========================================================
SELECT 
    dd.year_num AS year,
    dd.quarter_num AS quarter,
    FORMAT(SUM(fs.sales_amount), 2) AS quarterly_revenue,
    FORMAT(SUM(fs.profit), 2) AS quarterly_profit,
    COUNT(DISTINCT fs.order_id) AS order_count
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.year_num, dd.quarter_num
ORDER BY dd.year_num, dd.quarter_num;

-- =========================================================
-- REPORT 3: Top 10 Most Profitable Products
-- Purpose: Identify highest-performing products for 
--          inventory and marketing decisions
-- =========================================================
SELECT 
    dp.product_name,
    dp.category_name,
    dp.sub_category_name,
    SUM(fs.quantity) AS units_sold,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS profit_margin_pct
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.product_key, dp.product_name, dp.category_name, dp.sub_category_name
ORDER BY SUM(fs.profit) DESC
LIMIT 10;

-- =========================================================
-- REPORT 4: Bottom 10 Products (Loss-Making)
-- Purpose: Flag products that are losing money
-- =========================================================
SELECT 
    dp.product_name,
    dp.category_name,
    dp.sub_category_name,
    SUM(fs.quantity) AS units_sold,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_loss,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS profit_margin_pct
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.product_key, dp.product_name, dp.category_name, dp.sub_category_name
HAVING SUM(fs.profit) < 0
ORDER BY SUM(fs.profit) ASC
LIMIT 10;

-- =========================================================
-- REPORT 5: Sales by Category and Sub-Category
-- Purpose: Category-level performance for strategic planning
-- =========================================================
SELECT 
    dp.category_name,
    dp.sub_category_name,
    COUNT(*) AS line_items,
    SUM(fs.quantity) AS units_sold,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(AVG(fs.discount), 4) AS avg_discount,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS margin_pct
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category_name, dp.sub_category_name
ORDER BY dp.category_name, SUM(fs.sales_amount) DESC;

-- =========================================================
-- REPORT 6: Customer Segment Analysis
-- Purpose: Compare performance across consumer segments
-- =========================================================
SELECT 
    dc.segment_name,
    COUNT(DISTINCT dc.customer_key) AS customer_count,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.sales_amount) / COUNT(DISTINCT dc.customer_key), 2) AS revenue_per_customer,
    FORMAT(SUM(fs.profit) / COUNT(DISTINCT dc.customer_key), 2) AS profit_per_customer
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.segment_name
ORDER BY SUM(fs.sales_amount) DESC;

-- =========================================================
-- REPORT 7: Regional Sales Performance
-- Purpose: Geographic analysis for resource allocation
-- =========================================================
SELECT 
    dc.region,
    dc.market,
    COUNT(DISTINCT dc.customer_key) AS customers,
    COUNT(DISTINCT fs.order_id) AS orders,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS margin_pct
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.region, dc.market
ORDER BY SUM(fs.sales_amount) DESC;

-- =========================================================
-- REPORT 8: Top 10 Countries by Revenue
-- Purpose: Country-level revenue ranking
-- =========================================================
SELECT 
    dc.country,
    dc.market,
    COUNT(DISTINCT dc.customer_key) AS customers,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS margin_pct
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.country, dc.market
ORDER BY SUM(fs.sales_amount) DESC
LIMIT 10;

-- =========================================================
-- REPORT 9: Return Rate Analysis
-- Purpose: Understand return patterns by category
-- =========================================================
SELECT 
    dp.category_name,
    dp.sub_category_name,
    COUNT(*) AS total_items,
    SUM(CASE WHEN drs.returned_flag = 'Yes' THEN 1 ELSE 0 END) AS returned_items,
    FORMAT(SUM(CASE WHEN drs.returned_flag = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS return_rate_pct,
    FORMAT(SUM(CASE WHEN drs.returned_flag = 'Yes' THEN fs.sales_amount ELSE 0 END), 2) AS returned_revenue,
    FORMAT(SUM(CASE WHEN drs.returned_flag = 'Yes' THEN fs.profit ELSE 0 END), 2) AS returned_profit_impact
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
JOIN dim_return_status drs ON fs.return_status_key = drs.return_status_key
GROUP BY dp.category_name, dp.sub_category_name
ORDER BY SUM(CASE WHEN drs.returned_flag = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) DESC;

-- =========================================================
-- REPORT 10: Shipping Mode Analysis
-- Purpose: Evaluate shipping efficiency and cost
-- =========================================================
SELECT 
    fs.ship_mode,
    COUNT(*) AS shipment_count,
    FORMAT(AVG(DATEDIFF(fs.ship_date, dd.full_date)), 1) AS avg_days_to_ship,
    FORMAT(SUM(fs.shipping_cost), 2) AS total_shipping_cost,
    FORMAT(AVG(fs.shipping_cost), 2) AS avg_shipping_cost,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.shipping_cost) / SUM(fs.sales_amount) * 100, 2) AS shipping_cost_pct
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
WHERE fs.ship_date IS NOT NULL
GROUP BY fs.ship_mode
ORDER BY SUM(fs.shipping_cost) DESC;

-- =========================================================
-- REPORT 11: Monthly Sales Trend (Latest Year)
-- Purpose: Granular trend for recent performance monitoring
-- =========================================================
SELECT 
    dd.month_num,
    dd.month_name,
    COUNT(DISTINCT fs.order_id) AS orders,
    FORMAT(SUM(fs.sales_amount), 2) AS monthly_revenue,
    FORMAT(SUM(fs.profit), 2) AS monthly_profit,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS margin_pct
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
WHERE dd.year_num = (SELECT MAX(year_num) FROM dim_date)
GROUP BY dd.month_num, dd.month_name
ORDER BY dd.month_num;

-- =========================================================
-- REPORT 12: Top 10 Customers by Lifetime Value
-- Purpose: Identify most valuable customers for retention
-- =========================================================
SELECT 
    dc.customer_id,
    dc.customer_name,
    dc.segment_name,
    dc.country,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    FORMAT(SUM(fs.sales_amount), 2) AS lifetime_revenue,
    FORMAT(SUM(fs.profit), 2) AS lifetime_profit,
    FORMAT(AVG(fs.sales_amount), 2) AS avg_order_value
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_key, dc.customer_id, dc.customer_name, dc.segment_name, dc.country
ORDER BY SUM(fs.sales_amount) DESC
LIMIT 10;

-- =========================================================
-- REPORT 13: Discount Impact on Profitability
-- Purpose: Analyze whether heavy discounting erodes profit
-- =========================================================
SELECT 
    CASE 
        WHEN fs.discount = 0 THEN 'No Discount'
        WHEN fs.discount > 0 AND fs.discount <= 0.1 THEN '1-10%'
        WHEN fs.discount > 0.1 AND fs.discount <= 0.2 THEN '11-20%'
        WHEN fs.discount > 0.2 AND fs.discount <= 0.3 THEN '21-30%'
        WHEN fs.discount > 0.3 AND fs.discount <= 0.5 THEN '31-50%'
        ELSE '50%+'
    END AS discount_band,
    COUNT(*) AS line_items,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(SUM(fs.profit) / SUM(fs.sales_amount) * 100, 2) AS margin_pct,
    FORMAT(AVG(fs.profit), 2) AS avg_profit_per_item
FROM fact_sales fs
GROUP BY discount_band
ORDER BY MIN(fs.discount);

-- =========================================================
-- REPORT 14: Weekday vs Weekend Sales
-- Purpose: Determine if order timing affects volume/profit
-- =========================================================
SELECT 
    dd.is_weekend,
    CASE dd.is_weekend WHEN 'Y' THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    COUNT(*) AS line_items,
    COUNT(DISTINCT fs.order_id) AS orders,
    FORMAT(SUM(fs.sales_amount), 2) AS total_revenue,
    FORMAT(SUM(fs.profit), 2) AS total_profit,
    FORMAT(AVG(fs.sales_amount), 2) AS avg_sale_amount
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.is_weekend
ORDER BY dd.is_weekend;

-- =========================================================
-- REPORT 15: Year-over-Year Growth by Category
-- Purpose: Identify growing vs declining categories
-- =========================================================
SELECT 
    dp.category_name,
    dd.year_num,
    FORMAT(SUM(fs.sales_amount), 2) AS annual_revenue,
    FORMAT(SUM(fs.profit), 2) AS annual_profit
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category_name, dd.year_num
ORDER BY dp.category_name, dd.year_num;
