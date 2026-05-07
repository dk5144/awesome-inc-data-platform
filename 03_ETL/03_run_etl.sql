USE awesome_inc_oltp;

-- =========================================================
--  RUN INCREMENTAL ETL
-- =========================================================

-- Execute the full ETL pipeline
CALL sp_run_incremental_etl();
