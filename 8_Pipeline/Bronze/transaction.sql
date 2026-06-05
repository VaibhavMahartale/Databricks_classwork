create or refresh streaming table banking_analytics.bronze_schema.bronze_transactions_realtime
as 
select * from stream ( read_files(
  '/Volumes/banking_analytics/bronze_schema/input_data/Realtime_data/transaction_data/transactions_data/',
  format => 'csv',
  header => true
) )