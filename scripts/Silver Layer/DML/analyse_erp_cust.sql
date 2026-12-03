SELECT [CID]
      ,[BDATE]
      ,[GEN],
      case 
        wheN CID like 'NAS%' THEN
        SUBSTRING(CID,4)
        ELSE CID
      end as CID_NEW    
  FROM [DataWarehouse].[branze].[erp_cust_az12]




  -- WE HAVE SOME CID GOT NASA IN THE START OF THEIER ID SOW WE REMOVED



  SELECT [CID]
      ,[BDATE]
      ,[GEN],
      case 
        wheN CID like 'NAS%' THEN
        SUBSTRING(CID,4)
        ELSE CID
      end as CID_NEW    
  FROM [DataWarehouse].[branze].[erp_cust_az12] where  (
        case 
        wheN CID like 'NAS%' THEN
        SUBSTRING(CID,4)
        ELSE CID end) not in (select distinct cst_key from silver.crm_cust_info);
--vaild

-- BARDATE

SELECT [CID]
      ,[BDATE]
      ,[GEN] ,
      CASE 
            WHEN BDATE > GETDATE() THEN NULL
            ELSE BDATE 
      END
  FROM [DataWarehouse].[branze].[erp_cust_az12] 
  -- WE HAVE 16 UNLOGIC BIRTH DATE WE MAKE IT NULL


  -- GENDER
  SELECT * FROM [DataWarehouse].[branze].[erp_cust_az12] WHERE GEN not in ('Male','Female') and gen is not null;
 

  -- we got gen F M and empty as redult so we fixed 
    SELECT CID,BDATE,
             CASE when Upper(GEN) = 'F' then 'Female'
                  when Upper(GEN) = 'M' then 'Male'
                  when len(GEN) = 0 then NULL
                  else GEN
            end as gen2
    
    FROM [DataWarehouse].[branze].[erp_cust_az12];






