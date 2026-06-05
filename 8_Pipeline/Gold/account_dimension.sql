CREATE OR REFRESH MATERIALIZED VIEW mv_account_realtime

AS
SELECT
  account_id AS account_key,
  account_id,
  account_type,
  account_open_date,
  account_status,
  current_balance,
  account_age_years,
  CASE 
    WHEN account_status = 'ACTIVE' THEN TRUE 
    ELSE FALSE 
  END AS is_active,
  CASE
    WHEN current_balance < 10000 THEN 'LOW'
    WHEN current_balance < 100000 THEN 'MEDIUM'
    WHEN current_balance < 500000 THEN 'HIGH'
    ELSE 'VERY HIGH'
  END AS balance_category,
  CURRENT_TIMESTAMP() AS dim_load_timestamp
FROM banking_analytics.silver_schema.silver_accounts_realtime
