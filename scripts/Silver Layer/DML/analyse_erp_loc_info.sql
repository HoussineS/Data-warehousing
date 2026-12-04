SELECT TOP (1000) [CID]
      ,[CNTRY]
  FROM [DataWarehouse].[branze].[erp_loc_a101]




  select distinct cntry from branze.erp_loc_a101;

  SELECT * FROM branze.erp_loc_a101 WHERE CID not in (
  SELECT  
  distinct [cst_key]
  FROM [DataWarehouse].[branze].[crm_cust_info])


  select CID , replace(CID,'-','') as new_cid , cntry ,
  case 
  WHEN tRIM(CNTRY) = 'DE' THEN 'Germany'
  when CNTRY in ('US','USA') then 'United States'
  when CNTRY is null or len(CNTRY) = 0 THEN 'n/a'
  else CNTRY
  END AS CNTRY_N
 
  from  branze.erp_loc_a101;

  select distinct cntry from branze.erp_loc_a101;



