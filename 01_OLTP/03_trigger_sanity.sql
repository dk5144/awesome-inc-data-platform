 USE awesome_inc_oltp;
SHOW TRIGGERS;

SELECT row_id, segment_name, tbl_last_dt
FROM segment
LIMIT 1;

UPDATE segment
SET segment_name = segment_name
WHERE row_id = 1;

SELECT row_id, segment_name, tbl_last_dt
FROM segment
WHERE row_id = 1;