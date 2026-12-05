
insert into silver.erp_px_cat_g1v2 
(ID,CAT,SUBCAT,MAINTENANCE)
SELECT  [ID]
      ,[CAT]
      ,[SUBCAT]
      ,[MAINTENANCE]
  FROM [DataWarehouse].[branze].[erp_px_cat_g1v2]
