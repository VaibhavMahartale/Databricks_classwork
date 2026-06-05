CREATE OR REFRESH MATERIALIZED VIEW mv_fact_loans_realtime
AS
WITH emi_payments AS (
  SELECT
    ba.customer_id,
    SUM(t.amount) AS total_emi_paid,
    COUNT(t.transaction_id) AS number_of_payments,
    MAX(t.transaction_date) AS last_payment_date,
    AVG(t.amount) AS avg_payment_amount,
    MIN(t.transaction_date) AS first_payment_date
  FROM banking_analytics.silver_schema.silver_transactions_realtime t
  INNER JOIN banking_analytics.silver_schema.silver_accounts_realtime a
    ON t.account_id = a.account_id
  INNER JOIN banking_analytics.bronze_schema.bronze_accounts_realtime ba
    ON a.account_id = ba.account_id
  WHERE t.merchant_category = 'Loan EMI'
    AND t.transaction_status = 'Success'
  GROUP BY ba.customer_id
),
loan_base AS (
  SELECT
    l.loan_id AS loan_key,
    l.loan_id,
    l.customer_id,
    l.loan_type,
    l.sanctioned_amount,
    l.disbursed_amount,
    l.interest_rate,
    l.loan_start_date,
    l.loan_end_date,
    l.loan_status,
    l.branch_id,
    l.loan_tenure_months,
    l.data_quality_flag AS loan_data_quality_flag
  FROM banking_analytics.silver_schema.silver_loans_realtime l
)
SELECT
  lb.*,
  COALESCE(ep.total_emi_paid, 0) AS total_emi_paid,
  COALESCE(ep.number_of_payments, 0) AS number_of_payments,
  ep.last_payment_date,
  ep.avg_payment_amount,
  ep.first_payment_date,
  CASE
    WHEN ep.number_of_payments > 0 THEN ROUND((ep.total_emi_paid / lb.disbursed_amount) * 100, 2)
    ELSE 0
  END AS repayment_percentage,
  CASE
    WHEN ep.last_payment_date IS NOT NULL THEN DATEDIFF(CURRENT_DATE(), ep.last_payment_date)
    ELSE NULL
  END AS days_since_last_payment,
  CURRENT_TIMESTAMP() AS fact_load_timestamp
FROM loan_base lb
LEFT JOIN emi_payments ep
  ON lb.customer_id = ep.customer_id
