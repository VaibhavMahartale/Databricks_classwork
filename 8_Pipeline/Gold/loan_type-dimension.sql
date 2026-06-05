CREATE OR REFRESH MATERIALIZED VIEW mv_loan_type_realtime 
AS
SELECT 
  ROW_NUMBER() OVER (ORDER BY loan_type) AS loan_type_key,
  loan_type,
  CASE 
    WHEN loan_type = 'Home' THEN 'Home Loan / Mortgage'
    WHEN loan_type = 'Personal' THEN 'Personal Loan'
    WHEN loan_type = 'Education' THEN 'Education Loan'
    WHEN loan_type = 'Vehicle' THEN 'Vehicle Loan / Auto Loan'
    WHEN loan_type = 'Business' THEN 'Business Loan'
    WHEN loan_type = 'Gold' THEN 'Gold Loan'
    ELSE 'Unknown Loan Type'
  END AS loan_type_description,
  CASE 
    WHEN loan_type IN ('Home', 'Vehicle', 'Gold') THEN 'Secured Loan'
    WHEN loan_type IN ('Personal', 'Education', 'Business') THEN 'Unsecured Loan'
    ELSE 'Uncategorized'
  END AS loan_category,
  CURRENT_TIMESTAMP() AS dim_load_timestamp
FROM (
  SELECT DISTINCT loan_type
  FROM banking_analytics.bronze_schema.bronze_loans_realtime
  WHERE loan_type IS NOT NULL
)
