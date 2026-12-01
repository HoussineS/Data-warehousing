insert into silver.crm_sales_details

(sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,sls_sales,sls_quantity,sls_price)

SELECT [sls_ord_num]
      ,[sls_prd_key]
      ,[sls_cust_id]
      ,TRY_CONVERT(date,cast(sls_order_dt as varchar(10))) as sls_order_dt
      ,TRY_CONVERT(date,cast(sls_ship_dt as varchar(10))) as sls_ship_dt
      ,TRY_CONVERT(date,cast(sls_due_dt as varchar(10))) as sls_due_dt
      ,case 
            when sls_sales is null then ABS(sls_price*sls_quantity)
            when sls_sales != sls_quantity * sls_price then ABS(sls_price*sls_quantity)
            else ABS(sls_sales) 
      end as sls_sales
      ,[sls_quantity]
      ,case 
        when sls_price is null then sls_sales / sls_quantity
        when sls_price <0 then ABS(sls_price)
        else sls_price
      end as sls_price  
FROM [DataWarehouse].[branze].[crm_sales_details] as t where (t.sls_sales is not null) or (t.sls_price is not null);
