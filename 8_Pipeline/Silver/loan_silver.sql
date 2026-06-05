CREATE OR REFRESH STREAMING TABLE banking_analytics.silver_schema.silver_loans_realtime
AS
 SELECT DISTINCT
  TRIM(loan_id) AS loan_id,
  TRIM(customer_id) AS customer_id,
  TRIM(loan_type) AS loan_type,
  sanctioned_amount,
  disbursed_amount,
  interest_rate,
  loan_start_date,
  loan_end_date,
  TRIM(loan_status) AS loan_status,
  TRIM(branch_id) AS branch_id,
  CASE
    WHEN disbursed_amount > sanctioned_amount THEN 'DISBURSED_EXCEEDS_SANCTIONED'
    WHEN sanctioned_amount <= 0 OR disbursed_amount < 0 THEN 'INVALID_AMOUNT'
    ELSE 'VALID'
  END AS amount_validation,
  CASE
    WHEN loan_end_date <= loan_start_date THEN 'INVALID_DATE_RANGE'
    WHEN loan_start_date IS NULL OR loan_end_date IS NULL THEN 'MISSING_DATES'
    ELSE 'VALID'
  END AS date_validation,
  CASE
    WHEN interest_rate <= 0 OR interest_rate > 30 THEN 'INVALID_RATE'
    WHEN interest_rate IS NULL THEN 'MISSING_RATE'
    ELSE 'VALID'
  END AS rate_validation,
  CASE
    WHEN (disbursed_amount > sanctioned_amount OR sanctioned_amount <= 0 OR disbursed_amount < 0) OR
         (loan_end_date <= loan_start_date OR loan_start_date IS NULL OR loan_end_date IS NULL) OR
         (interest_rate <= 0 OR interest_rate > 30 OR interest_rate IS NULL) THEN 'NEEDS_REVIEW'
    WHEN loan_status IS NULL OR branch_id IS NULL THEN 'INCOMPLETE'
    ELSE 'COMPLETE'
  END AS data_quality_flag,
  MONTHS_BETWEEN(loan_end_date, loan_start_date) AS loan_tenure_months,
  CURRENT_TIMESTAMP() AS load_timestamp,
  'bronze_loans_realtime' AS source_system
FROM STREAM(banking_analytics.bronze_schema.bronze_loans_realtime)
WHERE loan_id IS NOT NULL
  AND customer_id IS NOT NULL
  AND loan_type IS NOT NULL
