-- in our busbiess logic we going to work on the actual product that mean the end date is null
-- prd_key and prd_id is unique 

CREATE VIEW gold.dim_products as

SELECT
       ROW_NUMBER() OVER(ORDER BY cp.prd_start_dt,cp.prd_key) as product_key
      ,cp.prd_id as product_id
      ,cp.prd_key as product_number
      ,cp.prd_nm as product_name
      ,cp.prd_cost as product_cost
      ,cp.prd_line as product_line
      ,cp.cat_id as category_id
      ,cc.CAT as category_name
      ,cc.SUBCAT as sub_category
      ,cc.MAINTENANCE as MAINTENANCE
      ,cp.prd_start_dt as product_start_date
FROM silver.crm_prd_info cp
left join silver.erp_px_cat_g1v2 cc
on cp.cat_id = cc.ID
where cp.prd_end_dt is null -- filter the current products









