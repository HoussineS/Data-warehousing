--create  dimention tables 
-- data integration for the gender column
-- clean and real columns names
-- add a primary key unique for the diemtion usign window function
-- customer details
-- create the view
CREATE VIEW gold.dim_customers AS
select
Row_Number() over(order by ci.cst_id) as customer_key,
ci.cst_id as customer_id,
ci.cst_key as customer_number,
ci.cst_firstname as first_name,
ci.cst_lastname as last_name,
case
	when ci.cst_gndr != 'n/a' then ci.cst_gndr
	else coalesce(ce.gen,'n/a')
end as gender,
ci.cst_martial_status as materila_status,
ce.BDATE as birthdate,
cl.CNTRY as country,
ci.cst_create_date as create_date
from silver.crm_cust_info ci
left join silver.erp_cust_az12 ce 
on ci.cst_key = ce.CID
left join silver.erp_loc_a101 cl
on ci.cst_key = cl.CID

