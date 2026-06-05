create or refresh streaming table banking_analytics.bronze_schema.bronze_customers_realtime
as 
select * from stream ( read_files(
  '/Volumes/banking_analytics/bronze_schema/input_data/Realtime_data/customer_data/',
  format => 'csv',
  header => true
) )