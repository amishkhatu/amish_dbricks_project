CREATE STREAMING TABLE orders_bronze
as
SELECT *,
_metadata.file_name as filename,
current_timestamp() as load_time
FROM cloud_files('abfss://retail@amishsa.dfs.core.windows.net/input/orders', 'csv', map("cloudFiles.inferColumnTypes","True"));

CREATE STREAMING TABLE orders_silver_cleaned (
	CONSTRAINT valid_order EXPECT (order_id is NOT NULL) ON VIOLATION DROP ROW,
	CONSTRAINT valid_customer EXPECT (customer_id is NOT NULL) ON VIOLATION DROP ROW	
) as 
SELECT orderid as order_id,
orderdate as order_date,
customerid as customer_id,
order_amount as total_amount,
order_status,
filename as file_name,
load_time
FROM STREAM(orders_bronze);


CREATE STREAMING TABLE orders_silver;

CREATE FLOW orders_silver_flow AS AUTO CDC
into orders_silver
from STREAM(orders_silver_cleaned)
keys(order_id)
sequence by load_time;
