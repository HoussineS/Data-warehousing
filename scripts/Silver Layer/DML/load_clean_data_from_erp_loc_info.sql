
  
  
  INSERT INTO silver.erp_loc_a101 
  (CID,CNTRY)
  select 
  replace(CID,'-','') as CID,
  case 
  WHEN tRIM(CNTRY) = 'DE' THEN 'Germany'
  when CNTRY in ('US','USA') then 'United States'
  when CNTRY is null or len(CNTRY) = 0 THEN 'n/a'
  else CNTRY
  END AS CNTRY
  from  branze.erp_loc_a101;
