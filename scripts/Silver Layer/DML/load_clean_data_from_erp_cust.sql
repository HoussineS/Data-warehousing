insert into silver.erp_cust_az12
(CID,BDATE,GEN)

SELECT 
      case 
        wheN CID like 'NASA%' THEN
        SUBSTRING(CID,4)
        ELSE CID
      end as CID,
      CASE 
            WHEN BDATE > GETDATE() THEN NULL
            ELSE BDATE 
      END as BDATE,
      CASE when Upper(GEN) = 'F' then 'Female'
                  when Upper(GEN) = 'M' then 'Male'
                  when len(GEN) = 0 then NULL
                  else GEN
       end as GEN
  FROM [DataWarehouse].[branze].[erp_cust_az12]


