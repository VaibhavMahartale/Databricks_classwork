create or refresh streaming table banking_analytics.silver_schema.silver_accounts_realtime
as
 SELECT DISTINCT
  TRIM(account_id) AS account_id,
  TRIM(customer_id) AS customer_id,
  TRIM(UPPER(account_type)) AS account_type,
  account_open_date,
  TRIM(UPPER(account_status)) AS account_status,
  current_balance,
  TRIM(branch_id) AS branch_id,
  ROUND(DATEDIFF(CURRENT_DATE(), account_open_date) / 365.25, 2) AS account_age_years,
  CASE
    WHEN TRIM(UPPER(account_status)) = 'CLOSED' AND current_balance > 100000
    THEN 'Y'
    ELSE 'N'
  END AS high_balance_closed_flag
FROM STREAM(banking_analytics.bronze_schema.bronze_accounts_realtime)
WHERE current_balance > 0
