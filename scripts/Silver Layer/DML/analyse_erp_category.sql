
select  ID from branze.erp_px_cat_g1v2 where ID not in 
(SELECT distinct
      [cat_id]
FROM [DataWarehouse].[silver].[crm_prd_info])


SELECT distinct
      [cat_id]
FROM [DataWarehouse].[silver].[crm_prd_info] where cat_id = 'CO_PD';

-- so we have one categorie not in the crm_prd_info

select  ID from branze.erp_px_cat_g1v2 where TRIM(ID) != ID;
--all good for the space
select  ID from branze.erp_px_cat_g1v2 where ID is null or len(id) = 0;
-- ID all good no changes

-- CAT

select CAT from branze.erp_px_cat_g1v2 where cat != trim(cat);
-- all good
select CAT from branze.erp_px_cat_g1v2 where cat is null;
--all good


-- SUBCAT

select SUBCAT from branze.erp_px_cat_g1v2 where SUBCAT != trim(SUBCAT);

--ALL GOOD ALSO

-- maintenance

select MAINTENANCE from branze.erp_px_cat_g1v2 where MAINTENANCE != trim(MAINTENANCE);

--all good

select MAINTENANCE from branze.erp_px_cat_g1v2 where MAINTENANCE Not IN('Yes','No');
--all good

--this table is good table has no issue
