SELECT  [sls_ord_num]
      ,[sls_prd_key]
      ,[sls_cust_id]
      ,[sls_order_dt]
      ,TRY_CONVERT(date,cast(sls_order_dt as varchar(10))) as sls_order_date
      ,[sls_ship_dt],
      try_convert(date,cast(sls_ship_dt as varchar(10))) as sls_ship_date
      ,[sls_due_dt]
      ,try_convert(date,cast(sls_due_dt as varchar(10))) as ssls_due_date
      ,[sls_sales],
      case 
            when sls_sales is null then ABS(sls_price*sls_quantity)
            when sls_sales != sls_quantity * sls_price then ABS(sls_price*sls_quantity)
            else ABS(sls_sales) 
      end as sls_sales

      ,[sls_quantity]
      ,[sls_price]
      ,case 
        when sls_price is null then sls_sales / sls_quantity
        when sls_price <0 then ABS(sls_price)
        else sls_price
      end as sls_price  
    FROM [DataWarehouse].[branze].[crm_sales_details] as t where (t.sls_sales is not null) or (t.sls_price is not null);

  select * from branze.crm_sales_details where sls_quantity<0;
  -- no negative sales
   select * from branze.crm_sales_details where sls_quantity is null;
   -- no null quantity
   select * from branze.crm_sales_details where sls_prd_key not in (select prd_key from silver.crm_prd_info);
   -- all macthed there no key does not exist crm_prd_info
   select * from branze.crm_sales_details where sls_cust_id not in (select cst_id from silver.crm_cust_info); 
   -- all macthed there no id does not exist crm_cust_info
   select sls_ord_num from branze.crm_sales_details where sls_ord_num != trim(sls_ord_num)
   -- all clean there is not unwanted sapce


   select * from branze.crm_sales_details where sls_order_dt > sls_ship_dt or sls_order_dt > sls_due_dt
   -- valid there is no unlogic date

   select sls_quantity,sls_price,sls_sales from branze.crm_sales_details 
   where sls_sales != sls_quantity * sls_price 
   or sls_sales is null or sls_quantity is null or sls_price is null
   order by sls_sales , sls_price,sls_quantity
   -- we have a 35 unlogic value and the quantity column is clean so we need a cleaning
   -- on our case we use the formule for the case of prize not null sls_sales = sls_quntity * sls_price if price not null and > 0
   -- if price is null we check if sls_sales is not null and do sls_price = sls_sales / sls_quantity
   -- if sls_price and sls_sales is nulls so don't count it and i our case there is 0 row on this condition

   select sls_quantity,sls_price,sls_sales from branze.crm_sales_details 
   where sls_sales is null and sls_prd_key is null



   select * from (SELECT  [sls_ord_num]
      ,[sls_prd_key]
      ,[sls_cust_id]
      ,[sls_order_dt]
      ,TRY_CONVERT(date,cast(sls_order_dt as varchar(10))) as sls_order_date
      ,[sls_ship_dt],
      try_convert(date,cast(sls_ship_dt as varchar(10))) as sls_ship_date
      ,[sls_due_dt]
      ,try_convert(date,cast(sls_due_dt as varchar(10))) as ssls_due_date
      ,[sls_sales],
      case 
            when sls_sales is null then ABS(sls_price*sls_quantity)
            when sls_sales != sls_quantity * sls_price then ABS(sls_price*sls_quantity)
            else ABS(sls_sales) 
      end as sls_sales2

      ,[sls_quantity]
      ,[sls_price]
      ,case 
        when sls_price is null then sls_sales / sls_quantity
        when sls_price <0 then ABS(sls_price)
        else sls_price
      end as sls_price2  
    FROM [DataWarehouse].[branze].[crm_sales_details] where (sls_sales is not null) or (sls_price is not null)) as t where t.sls_price is null or t.sls_sales is null

-- with this query with check if our result is logic or not and i work successfuly


