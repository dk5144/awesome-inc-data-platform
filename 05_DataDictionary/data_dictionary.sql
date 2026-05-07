USE awesome_inc_oltp;

-- =========================================================
--  DATA DICTIONARY
--  Queries against INFORMATION_SCHEMA for project appendix
-- =========================================================

-- ---------------------------------------------------------
-- 1. List of All Tables in the Database
-- ---------------------------------------------------------
SELECT 
    TABLE_NAME,
    TABLE_TYPE,
    ENGINE,
    TABLE_ROWS,
    CREATE_TIME,
    TABLE_COMMENT
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'awesome_inc_oltp'
ORDER BY TABLE_NAME;

-- ---------------------------------------------------------
-- 2. Column Details for Each Table
-- ---------------------------------------------------------
SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    ORDINAL_POSITION AS col_position,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_KEY,
    COLUMN_DEFAULT,
    EXTRA
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'awesome_inc_oltp'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- ---------------------------------------------------------
-- 3. Primary Key Constraints
-- ---------------------------------------------------------
SELECT 
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    kcu.COLUMN_NAME,
    tc.CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
    AND tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
    AND tc.TABLE_NAME = kcu.TABLE_NAME
WHERE tc.TABLE_SCHEMA = 'awesome_inc_oltp'
  AND tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY tc.TABLE_NAME;

-- ---------------------------------------------------------
-- 4. Foreign Key Constraints
-- ---------------------------------------------------------
SELECT 
    kcu.TABLE_NAME AS child_table,
    kcu.COLUMN_NAME AS fk_column,
    kcu.CONSTRAINT_NAME AS fk_name,
    kcu.REFERENCED_TABLE_NAME AS parent_table,
    kcu.REFERENCED_COLUMN_NAME AS parent_column
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
WHERE kcu.TABLE_SCHEMA = 'awesome_inc_oltp'
  AND kcu.REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY kcu.TABLE_NAME, kcu.COLUMN_NAME;

-- ---------------------------------------------------------
-- 5. Unique Constraints
-- ---------------------------------------------------------
SELECT 
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    kcu.COLUMN_NAME,
    tc.CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
    AND tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
    AND tc.TABLE_NAME = kcu.TABLE_NAME
WHERE tc.TABLE_SCHEMA = 'awesome_inc_oltp'
  AND tc.CONSTRAINT_TYPE = 'UNIQUE'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_NAME;

-- ---------------------------------------------------------
-- 6. All Indexes
-- ---------------------------------------------------------
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    NON_UNIQUE,
    SEQ_IN_INDEX
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'awesome_inc_oltp'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- ---------------------------------------------------------
-- 7. All Triggers
-- ---------------------------------------------------------
SELECT 
    TRIGGER_NAME,
    EVENT_OBJECT_TABLE AS table_name,
    EVENT_MANIPULATION AS event,
    ACTION_TIMING AS timing,
    CREATED
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = 'awesome_inc_oltp'
ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION;

-- ---------------------------------------------------------
-- 8. All Stored Procedures
-- ---------------------------------------------------------
SELECT 
    ROUTINE_NAME,
    ROUTINE_TYPE,
    CREATED,
    LAST_ALTERED
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'awesome_inc_oltp'
ORDER BY ROUTINE_NAME;

-- ---------------------------------------------------------
-- 9. Partition Information
-- ---------------------------------------------------------
SELECT 
    TABLE_NAME,
    PARTITION_NAME,
    PARTITION_METHOD,
    PARTITION_EXPRESSION,
    PARTITION_DESCRIPTION,
    TABLE_ROWS
FROM INFORMATION_SCHEMA.PARTITIONS
WHERE TABLE_SCHEMA = 'awesome_inc_oltp'
  AND PARTITION_NAME IS NOT NULL
ORDER BY TABLE_NAME, PARTITION_ORDINAL_POSITION;

-- ---------------------------------------------------------
-- 10. Record Counts for All Tables
-- ---------------------------------------------------------
SELECT 'segment' AS table_name, COUNT(*) AS row_count FROM segment
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'sub_category', COUNT(*) FROM sub_category
UNION ALL SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'customer', COUNT(*) FROM customer
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_detail', COUNT(*) FROM order_detail
UNION ALL SELECT 'returns', COUNT(*) FROM returns
UNION ALL SELECT '--- DW ---', 0
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_return_status', COUNT(*) FROM dim_return_status
UNION ALL SELECT 'fact_sales', COUNT(*) FROM fact_sales
UNION ALL SELECT '--- HISTORY ---', 0
UNION ALL SELECT 'customer_history', COUNT(*) FROM customer_history
UNION ALL SELECT 'orders_history', COUNT(*) FROM orders_history
UNION ALL SELECT 'order_detail_history', COUNT(*) FROM order_detail_history
UNION ALL SELECT 'product_history', COUNT(*) FROM product_history;
