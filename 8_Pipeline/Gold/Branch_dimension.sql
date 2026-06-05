CREATE OR REFRESH MATERIALIZED VIEW mv_branch_realtime
AS
SELECT
  branch_id AS branch_key,
  branch_id,
  branch_name,
  city AS branch_city,
  state AS branch_state,
  region,
  branch_open_date,
  CURRENT_TIMESTAMP() AS dim_load_timestamp
FROM banking_analytics.silver_schema.silver_branches
