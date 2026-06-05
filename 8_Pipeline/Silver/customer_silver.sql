CREATE OR REFRESH STREAMING TABLE banking_analytics.silver_schema.silver_customers_realtime
AS
 SELECT DISTINCT
  TRIM(customer_id) AS customer_id,
  TRIM(INITCAP(first_name)) AS first_name,
  TRIM(INITCAP(last_name)) AS last_name,
  CONCAT(TRIM(INITCAP(first_name)), ' ', TRIM(INITCAP(last_name))) AS full_name,
  TRIM(UPPER(gender)) AS gender,
  dob,
  FLOOR(DATEDIFF(CURRENT_DATE(), dob) / 365.25) AS age,
  mobile_number,
  CASE
    WHEN mobile_number IS NOT NULL THEN TRUE
    ELSE FALSE
  END AS mobile_valid,
  TRIM(LOWER(email)) AS email,
  CASE
    WHEN TRIM(LOWER(email)) RLIKE '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$' THEN TRUE
    ELSE FALSE
  END AS email_valid,
  TRIM(INITCAP(city)) AS city,
  TRIM(UPPER(state)) AS state,
  TRIM(UPPER(country)) AS country,
  CASE
    WHEN city IS NOT NULL AND state IS NOT NULL AND country IS NOT NULL THEN TRUE
    ELSE FALSE
  END AS has_complete_address,
  customer_since_date,
  DATEDIFF(CURRENT_DATE(), customer_since_date) AS customer_tenure_days,
  TRIM(branch_id) AS branch_id,
  TRIM(UPPER(status)) AS status,
  (CAST(CASE WHEN TRIM(LOWER(email)) RLIKE '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$' THEN TRUE ELSE FALSE END AS INT) +
   CAST(CASE WHEN mobile_number IS NOT NULL THEN TRUE ELSE FALSE END AS INT) +
   CAST(CASE WHEN city IS NOT NULL AND state IS NOT NULL AND country IS NOT NULL THEN TRUE ELSE FALSE END AS INT)) / 3.0 * 100 AS data_quality_score,
  'bronze_customers_realtime' AS source_system,
  CURRENT_TIMESTAMP() AS load_timestamp,
  CURRENT_DATE() AS load_date,
  TRUE AS is_current
FROM STREAM(banking_analytics.bronze_schema.bronze_customers_realtime)
WHERE customer_id IS NOT NULL
  AND first_name IS NOT NULL
  AND last_name IS NOT NULL
