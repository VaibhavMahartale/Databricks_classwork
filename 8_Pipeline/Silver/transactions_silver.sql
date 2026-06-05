CREATE OR REFRESH STREAMING TABLE banking_analytics.silver_schema.silver_transactions_realtime
AS
 SELECT DISTINCT
  TRIM(transaction_id) AS transaction_id,
  TRIM(account_id) AS account_id,
  transaction_date,
  TRIM(transaction_type) AS transaction_type,
  amount,
  TRIM(merchant_category) AS merchant_category,
  TRIM(channel) AS channel,
  TRIM(transaction_status) AS transaction_status,
  CASE
    WHEN amount IS NULL THEN 'MISSING_AMOUNT'
    WHEN amount <= 0 THEN 'INVALID_AMOUNT'
    ELSE 'VALID'
  END AS amount_validation,
  CASE
    WHEN transaction_type NOT IN ('Credit', 'Debit') THEN 'INVALID_TYPE'
    WHEN transaction_type IS NULL THEN 'MISSING_TYPE'
    ELSE 'VALID'
  END AS type_validation,
  CASE
    WHEN transaction_status NOT IN ('Success', 'Failed', 'Pending') THEN 'INVALID_STATUS'
    WHEN transaction_status IS NULL THEN 'MISSING_STATUS'
    ELSE 'VALID'
  END AS status_validation,
  CASE
    WHEN (amount IS NULL OR amount <= 0) OR
         (transaction_type NOT IN ('Credit', 'Debit') OR transaction_type IS NULL) OR
         (transaction_status NOT IN ('Success', 'Failed', 'Pending') OR transaction_status IS NULL) THEN 'NEEDS_REVIEW'
    WHEN merchant_category IS NULL OR channel IS NULL THEN 'INCOMPLETE'
    ELSE 'COMPLETE'
  END AS data_quality_flag,
  YEAR(transaction_date) AS transaction_year,
  MONTH(transaction_date) AS transaction_month,
  QUARTER(transaction_date) AS transaction_quarter,
  DAYOFWEEK(transaction_date) AS transaction_day_of_week,
  DATE_FORMAT(transaction_date, 'EEEE') AS transaction_day_name,
  CASE
    WHEN transaction_type = 'Debit' THEN -1
    WHEN transaction_type = 'Credit' THEN 1
    ELSE 0
  END AS transaction_sign,
  amount * CASE
    WHEN transaction_type = 'Debit' THEN -1
    WHEN transaction_type = 'Credit' THEN 1
    ELSE 0
  END AS signed_amount,
  CURRENT_TIMESTAMP() AS load_timestamp,
  'bronze_transactions_realtime' AS source_system
FROM STREAM(banking_analytics.bronze_schema.bronze_transactions_realtime)
WHERE transaction_id IS NOT NULL
  AND account_id IS NOT NULL
  AND transaction_date IS NOT NULL
