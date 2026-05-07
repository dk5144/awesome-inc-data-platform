# Awesome Inc. — Universal Sales & Returns Data Platform

> **End-to-End Data Engineering Project** | ECE-GY-9941 Advanced Project | NYU Tandon School of Engineering | Spring 2026

**Team:** Dhrity Kachhwaha (dk5144) &nbsp;·&nbsp; Kunaal Vadgama (kv2343)

---

## Table of Contents

- [Project Overview](#project-overview)
- [Business Case](#business-case)
- [System Architecture](#system-architecture)
- [Tech Stack](#tech-stack)
- [Repository Structure](#repository-structure)
- [Database Design](#database-design)
  - [OLTP Schema (3NF)](#oltp-schema-3nf)
  - [Data Warehouse (Star Schema)](#data-warehouse-star-schema)
- [ETL Pipeline](#etl-pipeline)
- [Analytics & Reports](#analytics--reports)
- [Record Counts](#record-counts)
- [Setup & Execution Guide](#setup--execution-guide)
- [Key Results](#key-results)

---

## Project Overview

This project implements a fully integrated, production-style **end-to-end data platform** for Awesome Inc., a global retail company. The platform covers the complete data lifecycle:

1. **OLTP** — Normalized transactional database (MySQL, 3NF) for storing orders, customers, products, and returns
2. **ETL with CDC** — Automated incremental pipeline using timestamp-based Change Data Capture via MySQL stored procedures
3. **Data Warehouse** — Star schema optimized for analytical queries
4. **Analytics** — 15 SQL analytical reports + Tableau KPI dashboards
5. **Audit** — History tables for SCD Type 2 tracking and data lineage
6. **Performance** — Year-partitioned fact table for query optimization

---

## Business Case

Awesome Inc. sells across **Furniture, Office Supplies, and Technology** categories, serving **Consumer, Corporate, and Home Office** segments globally. Without a unified data platform, analysts were forced to query production systems directly — causing performance degradation, inconsistent reporting, and no historical tracking.

**Key business questions this platform answers:**
- Which product categories drive the most profit?
- Which regions and markets are underperforming?
- What is the financial impact of discounting on margins?
- Which customers represent the highest lifetime value?
- What are the return rate patterns and their impact?

---

## System Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        SOURCE DATA                                  │
│   Awesome_Inc_Superstore_Orders.csv   Awesome_Inc_Superstore_       │
│              (51,290 rows)            Returns.csv (2,220 rows)      │
└──────────────────────────┬──────────────────────────────────────────┘
                           │  LOAD DATA LOCAL INFILE
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                     OLTP DATABASE (MySQL 9.4.0)                     │
│   Schema: awesome_inc_oltp                                          │
│                                                                     │
│   segment → customer → orders → order_detail → returns             │
│   category → sub_category → product ──────────────┘                │
│                                                                     │
│   CDC: tbl_last_dt TIMESTAMP  ←  BEFORE INSERT / UPDATE triggers   │
│   Audit: AFTER INSERT / UPDATE triggers → history tables           │
└──────────────────────────┬──────────────────────────────────────────┘
                           │  sp_run_incremental_etl()
                           │  (Extract → Stage → Merge → Update Control)
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                  STAGING LAYER (same MySQL instance)                │
│   stg_dim_date  ·  stg_dim_customer  ·  stg_dim_product            │
│   stg_dim_return_status  ·  stg_fact_sales                         │
│   etl_control  (watermark table)                                   │
└──────────────────────────┬──────────────────────────────────────────┘
                           │  INSERT ... ON DUPLICATE KEY UPDATE
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                DATA WAREHOUSE — Star Schema                         │
│                                                                     │
│         dim_date      dim_customer      dim_product                 │
│              \              |              /                         │
│               └────────► fact_sales ◄────┘                         │
│                              |                                      │
│                       dim_return_status                             │
│                                                                     │
│   fact_sales_partitioned  (RANGE partition by year_num)            │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│              ANALYTICS LAYER                                        │
│   15 SQL Reports (MySQL Workbench)  ·  Tableau KPI Dashboard        │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Tech Stack

| Component | Technology | Version |
|---|---|---|
| OLTP Database | MySQL Server | 9.4.0 |
| Data Warehouse | MySQL Server (same instance, separate schema objects) | 9.4.0 |
| Database IDE | MySQL Workbench | 9.x |
| ETL Method | MySQL Stored Procedures + CDC (timestamp watermarks) | — |
| Reporting | SQL Analytical Queries via MySQL Workbench | — |
| Visualization | Tableau Desktop | — |
| Operating System | macOS | — |
| Deployment | Local (localhost 127.0.0.1:3306) | — |

---

## Repository Structure

```
awesome-inc-data-platform/
│
├── README.md
│
├── 01_OLTP/
│   ├── 01_normalized_tables.sql      # CREATE TABLE for all 8 OLTP tables (3NF)
│   ├── 02_triggers_cdc.sql           # BEFORE INSERT/UPDATE triggers for tbl_last_dt (CDC)
│   ├── 03_trigger_sanity.sql         # Verify triggers are firing correctly
│   ├── 04_load_raw_data.sql          # LOAD DATA LOCAL INFILE for Orders & Returns CSVs
│   ├── 05_populate_normalized.sql    # INSERT from raw tables into normalized schema
│   ├── 06_sanity_check_oltp.sql      # Row count validation for all OLTP tables
│   └── 07_history_tables.sql         # History tables + AFTER triggers for audit/SCD Type 2
│
├── 02_DataWarehouse/
│   ├── 01_create_dimensions.sql      # CREATE TABLE for dim_date, dim_customer, dim_product, dim_return_status
│   ├── 02_create_fact_sales.sql      # CREATE TABLE for fact_sales with FK constraints + indexes
│   ├── 03_load_star_schema.sql       # Initial full load of all DW tables from OLTP
│   ├── 04_partitioned_tables.sql     # fact_sales_partitioned — RANGE partition by year
│   └── 05_sanity_check_dw.sql        # Row count validation for DW tables
│
├── 03_ETL/
│   ├── 01_create_staging.sql         # etl_control table + 5 staging tables
│   ├── 02_etl_cdc_procedures.sql     # All 5 stored procedures for the ETL pipeline
│   ├── 03_run_etl.sql                # One-line runner: CALL sp_run_incremental_etl()
│   └── 04_etl_sanity_check.sql       # ETL validation, CDC test, referential integrity checks
│
├── 04_Analytics/
│   └── analytical_queries.sql        # 15 business intelligence SQL reports
│
└── 05_DataDictionary/
    └── data_dictionary.sql           # INFORMATION_SCHEMA queries: tables, columns, FKs, triggers, partitions
```

---

## Database Design

### OLTP Schema (3NF)

The OLTP schema satisfies **Third Normal Form** — no transitive dependencies, no repeating groups, every non-key attribute depends on the whole primary key.

```
segment ──────────────────────────────────────────────────────────┐
                                                                   │
category                                                           │
    └── sub_category                                               │
            └── product ────────────────────────────────────────┐ │
                                                                 │ │
                                                        customer ◄─┘
                                                            │
                                                         orders
                                                            │
                                                      order_detail ──► returns
```

| Table | Primary Key | Foreign Keys | Key Attributes |
|---|---|---|---|
| `segment` | `row_id` (AI) | — | `segment_name` UNIQUE |
| `category` | `row_id` (AI) | — | `category_name` UNIQUE |
| `sub_category` | `row_id` (AI) | `category_row_id → category` | `sub_category_name` |
| `product` | `row_id` (AI) | `sub_category_row_id → sub_category` | `product_id` UNIQUE, `product_name` |
| `customer` | `row_id` (AI) | `segment_row_id → segment` | `customer_id` UNIQUE, location fields |
| `orders` | `row_id` (AI) | `customer_row_id → customer` | `order_id` UNIQUE, `order_date`, `ship_mode` |
| `order_detail` | `row_id` (AI) | `order_id → orders`, `product_id → product` | `sales`, `quantity`, `discount`, `profit`, `ship_date` |
| `returns` | `row_id` (AI) | `order_detail_row_id → order_detail` | `returned_flag`, `region` |

> Every OLTP table includes a `tbl_last_dt TIMESTAMP` column auto-maintained by `BEFORE INSERT` and `BEFORE UPDATE` triggers to enable CDC-based incremental ETL.

**CDC Trigger Pattern (applied to all 8 tables):**
```sql
DELIMITER $$
CREATE TRIGGER ti_orders_default_date
BEFORE INSERT ON orders FOR EACH ROW
BEGIN
    IF NEW.tbl_last_dt IS NULL THEN
        SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
    END IF;
END$$

CREATE TRIGGER tu_orders_default_date
BEFORE UPDATE ON orders FOR EACH ROW
BEGIN
    SET NEW.tbl_last_dt = CURRENT_TIMESTAMP();
END$$
DELIMITER ;
```

---

### Data Warehouse (Star Schema)

The DW uses a **star schema** — one central fact table connected to four denormalized dimension tables, optimized for analytical query performance.

```
                    ┌─────────────────┐
                    │   dim_date      │
                    │  date_key (PK)  │
                    │  full_date      │
                    │  day/month/qtr  │
                    │  year_num       │
                    │  weekday_name   │
                    │  is_weekend     │
                    └────────┬────────┘
                             │
┌──────────────────┐         │         ┌──────────────────┐
│  dim_customer    │         │         │   dim_product    │
│  customer_key PK │         │         │  product_key PK  │
│  customer_id     ├─────────┼─────────┤  product_id      │
│  customer_name   │         │         │  product_name    │
│  segment_name    │         ▼         │  sub_category    │
│  city/state/     │   ┌───────────┐   │  category_name   │
│  country/region  │   │ fact_sales│   └──────────────────┘
│  market          ├──►│  (grain:  │◄──
└──────────────────┘   │ one row   │
                       │ per order │
┌──────────────────┐   │ line item)│
│ dim_return_status│   └───────────┘
│ return_status_key├──►
│ returned_flag    │     Measures:
│ return_desc      │     sales_amount, profit,
└──────────────────┘     quantity, discount,
                         shipping_cost
```

**Fact Table Grain:** One record per product line within an order (same grain as `order_detail` in OLTP → enables exact count reconciliation: **51,290 = 51,290**).

**DW Record Counts:**

| Table | Records | Description |
|---|---|---|
| `dim_date` | 1,430 | Unique order dates with time attributes |
| `dim_customer` | 17,415 | Distinct customers with segment + location |
| `dim_product` | 3,788 | Distinct products with full category hierarchy |
| `dim_return_status` | 2 | `Yes` (Returned) / `No` (Not Returned) |
| `fact_sales` | 51,290 | Order line items — matches OLTP exactly ✓ |
| `fact_sales_partitioned` | 51,290 | Year-partitioned copy for query optimization |

---

## ETL Pipeline

The ETL pipeline uses **timestamp-based Change Data Capture (CDC)**. Only records modified since the last run are processed — no full table scans.

### How CDC Works

```
OLTP Table (tbl_last_dt)  ──►  etl_control (last_etl_run watermark)
       │                              │
       └──── WHERE tbl_last_dt > last_etl_run ────► Staging ────► DW
```

### Pipeline Stages (all within a single `START TRANSACTION`)

| Step | Stored Procedure | Action |
|---|---|---|
| 1 | `sp_etl_extract_to_staging()` | Read watermarks from `etl_control`; extract only changed OLTP records into 5 staging tables |
| 2 | `sp_etl_load_dimensions()` | Merge staged data into dimension tables using `INSERT ... ON DUPLICATE KEY UPDATE` |
| 3 | `sp_etl_load_fact_sales()` | Delete + reinsert changed fact rows with resolved surrogate keys |
| 4 | `sp_etl_update_control()` | Advance watermarks in `etl_control` to `CURRENT_TIMESTAMP()` |

**Error Handling:** A `DECLARE EXIT HANDLER FOR SQLEXCEPTION` catches any failure, marks `etl_control.last_status = 'FAILED'`, performs `ROLLBACK`, and re-raises the error — preventing any partial loads from corrupting the DW.

### Running the ETL

```sql
-- Full pipeline (incremental by default; first run = full load since watermarks start at epoch)
USE awesome_inc_oltp;
SET SQL_SAFE_UPDATES = 0;
CALL sp_run_incremental_etl();
```

---

## Analytics & Reports

15 SQL business intelligence reports run directly against the star schema.

| # | Report | Key Finding |
|---|---|---|
| 1 | Annual Sales Performance | Revenue grew from $2.26M (2012) → $4.30M (2015); margins stable at 11–12% |
| 2 | Quarterly Revenue Trend | Q4 consistently highest; Q4 2015 reached $1.48M |
| 3 | Top 10 Profitable Products | Canon imageCLASS copier leads at $25.2K profit, 40.91% margin |
| 4 | Bottom 10 Loss-Making Products | Cubify 3D Printer: -$8,880 (-80% margin); Tables dominate losses |
| 5 | Sales by Category & Sub-Category | Phones lead revenue ($1.71M); Tables show -$64K profit (-8.47%) |
| 6 | Customer Segment Analysis | Consumer: most customers (8,986) & revenue ($6.51M); Home Office: best profit/customer ($86.38) |
| 7 | Regional Sales Performance | Western Asia: -17% margin; Western Africa: -29% — require intervention |
| 8 | Top 10 Countries by Revenue | USA leads ($2.30M); China & India best margins (21.51%, 21.89%) |
| 9 | Return Rate by Category | Labels highest return rate (5.27%); Tables: -$4,309 lost profit from returns |
| 10 | Shipping Mode Analysis | Standard Class: most used (30,745); Same Day: highest cost ratio (17.41%) |
| 11 | Monthly Sales Trend (2015) | September: most orders (1,019) & best margin (14.13%) |
| 12 | Top 10 Customers by Lifetime Value | Tamara Chand & Raymond Buch: true high-value despite Sean Miller leading revenue |
| 13 | Discount Impact on Profitability | No discount: 25.32% margin → 50%+ discount: **-111% margin** |
| 14 | Weekday vs Weekend Sales | Weekdays: 73% of line items; Weekend avg sale slightly higher ($251.35 vs $244.68) |
| 15 | Year-over-Year Growth by Category | Technology fastest growth: $828K (2012) → $1.62M (2015) |

**Tableau KPIs:**

| Metric | Value |
|---|---|
| Total Sales | $12,642,507 |
| Total Profit | $1.47M |
| Total Orders | 25,728 |
| Avg. Shipping Time | 4.0 days |

---

## Record Counts

| Layer | Table | Records |
|---|---|---|
| **OLTP** | segment | 3 |
| | category | 3 |
| | sub_category | 17 |
| | product | 3,788 |
| | customer | 17,415 |
| | orders | 25,728 |
| | order_detail | **51,290** |
| | returns | 2,220 |
| **DW** | dim_date | 1,430 |
| | dim_customer | 17,415 |
| | dim_product | 3,788 |
| | dim_return_status | 2 |
| | fact_sales | **51,290** ✓ |
| **History** | customer_history | 1+ |
| | orders_history | 0 |
| | order_detail_history | 0 |
| | product_history | 0 |

> `order_detail` (51,290) = `fact_sales` (51,290) — confirms zero data loss across the full pipeline.

---

## Setup & Execution Guide

### Prerequisites

- MySQL Server 9.x
- MySQL Workbench 9.x
- Source CSV files: `Awesome_Inc_Superstore_Orders.csv` and `Awesome_Inc_Superstore_Returns.csv`

### Step 1 — Create the Database

```sql
CREATE DATABASE awesome_inc_oltp;
USE awesome_inc_oltp;
```

### Step 2 — Enable Local File Loading

```sql
SET GLOBAL local_infile = 1;
SET SQL_SAFE_UPDATES = 0;
```

In MySQL Workbench: **Edit → Preferences → SQL Editor** → enable `OPT_LOCAL_INFILE`.

### Step 3 — Build OLTP Schema

Execute in order inside MySQL Workbench:

```
01_OLTP/01_normalized_tables.sql    ← creates all 8 OLTP tables
01_OLTP/02_triggers_cdc.sql         ← installs CDC triggers (tbl_last_dt)
01_OLTP/07_history_tables.sql       ← creates history tables + audit triggers
```

### Step 4 — Load Source Data

Edit `01_OLTP/04_load_raw_data.sql` and update the file paths to point to your CSV files, then run:

```
01_OLTP/04_load_raw_data.sql        ← loads raw CSVs into staging tables
01_OLTP/05_populate_normalized.sql  ← populates normalized OLTP tables
01_OLTP/06_sanity_check_oltp.sql    ← verify row counts
```

Expected counts: `segment=3`, `category=3`, `sub_category=17`, `product=3788`, `customer=17415`, `orders=25728`, `order_detail=51290`, `returns=2220`

### Step 5 — Build Data Warehouse

```
02_DataWarehouse/01_create_dimensions.sql   ← dim_date, dim_customer, dim_product, dim_return_status
02_DataWarehouse/02_create_fact_sales.sql   ← fact_sales with FK constraints + indexes
02_DataWarehouse/03_load_star_schema.sql    ← initial full load from OLTP → DW
02_DataWarehouse/04_partitioned_tables.sql  ← fact_sales_partitioned by year
02_DataWarehouse/05_sanity_check_dw.sql     ← verify DW row counts
```

### Step 6 — Set Up ETL Pipeline

```
03_ETL/01_create_staging.sql          ← etl_control table + 5 staging tables
03_ETL/02_etl_cdc_procedures.sql      ← create all 5 stored procedures
```

### Step 7 — Run Incremental ETL

```
03_ETL/03_run_etl.sql                 ← CALL sp_run_incremental_etl()
03_ETL/04_etl_sanity_check.sql        ← validate ETL output + test CDC
```

### Step 8 — Run Analytics

```
04_Analytics/analytical_queries.sql   ← execute all 15 BI reports
```

### Step 9 — Data Dictionary

```
05_DataDictionary/data_dictionary.sql ← full schema metadata from INFORMATION_SCHEMA
```

---

## Key Results

- **Zero data loss** — OLTP `order_detail` count (51,290) matches `fact_sales` exactly
- **CDC validated** — single-record OLTP update correctly propagated to DW in next incremental run
- **Referential integrity confirmed** — zero orphan keys across all 4 fact-to-dimension joins
- **Partition pruning verified** — `fact_sales_partitioned` correctly routes year-filtered queries to single partition
- **15 analytical reports** — covering revenue, profitability, customer segments, regional performance, return rates, discount erosion, and shipping efficiency
- **Discount finding** — discounts above 50% produce a **-111% profit margin**, confirming heavy discounting destroys value

---

*NYU Tandon School of Engineering · ECE-GY-9941 Advanced Project · Spring 2026*
