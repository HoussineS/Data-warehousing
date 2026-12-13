CREATE VIEW gold.fact_sales as

SELECT  [sls_ord_num] as order_number
      ,pr.product_key
      ,c.customer_key
      ,[sls_quantity] as quantity
      ,[sls_price] as price
      ,[sls_sales] as sales_amount
      ,[sls_order_dt] as order_date
      ,[sls_ship_dt] as shipping_date
      ,[sls_due_dt] as due_date
  FROM [DataWarehouse].[silver].[crm_sales_details] sl
  left join gold.dim_products pr
  on sl.sls_prd_key = pr.product_number
  left join gold.dim_customers c
  on sl.sls_cust_id = c.customer_id
