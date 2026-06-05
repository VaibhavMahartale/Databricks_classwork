CREATE OR REFRESH STREAMING TABLE banking_analytics.silver_schema.silver_branches
AS
 SELECT DISTINCT
  TRIM(branch_id) AS branch_id,
  TRIM(branch_name) AS branch_name,
  TRIM(city) AS city,
  TRIM(state) AS state,
  TRIM(UPPER(region)) AS region,
  CONCAT(TRIM(city), ', ', TRIM(state)) AS full_location,
  branch_open_date,
  DATEDIFF(CURRENT_DATE(), branch_open_date) AS branch_age_days,
  CAST(DATEDIFF(CURRENT_DATE(), branch_open_date) / 365.25 AS INT) AS branch_age_years,
  CASE
    WHEN DATEDIFF(CURRENT_DATE(), branch_open_date) / 365.25 >= 15 THEN 'LEGACY'
    WHEN DATEDIFF(CURRENT_DATE(), branch_open_date) / 365.25 >= 5 THEN 'ESTABLISHED'
    ELSE 'NEW'
  END AS branch_category,
  TRUE AS is_operational,
  CASE
    WHEN city IS NULL OR state IS NULL OR region IS NULL OR branch_open_date IS NULL THEN 'INCOMPLETE'
    ELSE 'COMPLETE'
  END AS data_quality_flag,
  CURRENT_TIMESTAMP() AS load_timestamp,
  'bronze_branches_realtime' AS source_system
FROM STREAM(banking_analytics.bronze_schema.bronze_branches_realtime)
WHERE branch_id IS NOT NULL
  AND branch_name IS NOT NULL
