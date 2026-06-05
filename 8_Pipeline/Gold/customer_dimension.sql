CREATE OR REFRESH MATERIALIZED VIEW mv_customer_realtime
AS
SELECT
  customer_id AS customer_key,
  customer_id,
  full_name,
  first_name,
  last_name,
  gender,
  dob,
  age,
  city AS customer_city,
  state AS customer_state,
  country,
  customer_since_date,
  customer_tenure_days,
  status AS customer_status,
  email,
  mobile_number,
  CURRENT_TIMESTAMP() AS dim_load_timestamp
FROM banking_analytics.silver_schema.silver_customers_realtime
