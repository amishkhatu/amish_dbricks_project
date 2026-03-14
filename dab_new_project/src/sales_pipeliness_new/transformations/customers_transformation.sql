CREATE STREAMING TABLE customers_bronze
as
SELECT *,
_metadata.file_name as filename,
current_timestamp() as load_time
FROM cloud_files('abfss://retail@amishsa.dfs.core.windows.net/input/customers', 'csv', map("cloudFiles.inferColumnTypes","True"));

CREATE STREAMING TABLE customers_silver_cleaned(
	CONSTRAINT valid_customer EXPECT (customer_id is NOT NULL) ON VIOLATION DROP ROW
) as
SELECT customer_id as customer_id,
customer_name as customer_name,
city,
created_date as dob,
created_date as customer_since,
filename as file_name,
load_time
from STREAM(customers_bronze);

CREATE STREAMING TABLE customers_silver;

APPLY CHANGES into customers_silver
from STREAM(customers_silver_cleaned)
keys(customer_id)
sequence by load_time
stored as scd type 2;

