CREATE OR REFRESH MATERIALIZED VIEW banking_analytics.gold_schema.mv_loan_status_realtime
AS
SELECT 
  ROW_NUMBER() OVER (ORDER BY loan_status) AS loan_status_key,
  loan_status,
  CASE 
    WHEN loan_status = 'Active' THEN 'Loan is currently active with ongoing payments'
    WHEN loan_status = 'Closed' THEN 'Loan has been fully paid and closed'
    WHEN loan_status = 'Overdue' THEN 'Loan payment is overdue'
    WHEN loan_status = 'Defaulted' THEN 'Loan has defaulted'
    WHEN loan_status = 'Written-Off' THEN 'Loan has been written off'
    WHEN loan_status = 'Restructured' THEN 'Loan has been restructured'
    ELSE 'Unknown loan status'
  END AS loan_status_description,
  CASE 
    WHEN loan_status IN ('Active', 'Closed') THEN 'Performing'
    WHEN loan_status IN ('Overdue', 'Defaulted', 'Written-Off') THEN 'Non-Performing'
    WHEN loan_status = 'Restructured' THEN 'Special'
    ELSE 'Uncategorized'
  END AS loan_status_category,
  CASE 
    WHEN loan_status IN ('Active', 'Closed', 'Restructured') THEN TRUE
    ELSE FALSE
  END AS is_performing,
  CURRENT_TIMESTAMP() AS dim_load_timestamp
FROM (
  SELECT DISTINCT loan_status
  FROM banking_analytics.bronze_schema.bronze_loans_realtime
  WHERE loan_status IS NOT NULL
)
