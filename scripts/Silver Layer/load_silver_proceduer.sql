

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @t0 DATETIME2 = SYSDATETIME();   -- total start
    DECLARE @t1 DATETIME2;
    DECLARE @t2 DATETIME2;
    DECLARE @t3 DATETIME2;
    DECLARE @t4 DATETIME2;
    DECLARE @t5 DATETIME2;
    DECLARE @t6 DATETIME2;
    DECLARE @t7 DATETIME2;

    BEGIN TRY
        PRINT '============================================';
        PRINT '   STARTING SILVER LAYER LOAD';
        PRINT '   Start Time: ' + CONVERT(VARCHAR(19), @t0, 120);
        PRINT '============================================';
        PRINT '';

        -- ============================================
        -- TRUNCATE ALL SILVER TABLES (one by one)
        -- ============================================
        PRINT '>>> Truncating all silver tables...';

        TRUNCATE TABLE silver.crm_prd_info;
        PRINT '    [OK] silver.crm_prd_info truncated';

        TRUNCATE TABLE silver.crm_sales_details;
        PRINT '    [OK] silver.crm_sales_details truncated';

        TRUNCATE TABLE silver.crm_cust_info;
        PRINT '    [OK] silver.crm_cust_info truncated';

        TRUNCATE TABLE silver.erp_px_cat_g1v2;
        PRINT '    [OK] silver.erp_px_cat_g1v2 truncated';

        TRUNCATE TABLE silver.erp_cust_az12;
        PRINT '    [OK] silver.erp_cust_az12 truncated';

        TRUNCATE TABLE silver.erp_loc_a101;
        PRINT '    [OK] silver.erp_loc_a101 truncated';

        PRINT '';
        PRINT '============================================';
        PRINT '   TRUNCATE COMPLETE - STARTING INSERTS';
        PRINT '============================================';
        PRINT '';

        -- ============================================
        -- 1. silver.crm_prd_info
        -- ============================================
        SET @t1 = SYSDATETIME();
        PRINT '>>> [1/6] Loading silver.crm_prd_info...';

        INSERT INTO silver.crm_prd_info
        (
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT TOP 100
            [prd_id],
            REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
            SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
            [prd_nm],
            ISNULL(prd_cost, 0) AS prd_cost,
            CASE UPPER(TRIM(prd_line))
                WHEN 'R' THEN 'Road'
                WHEN 'M' THEN 'Mountain'
                WHEN 'S' THEN 'Other sales'
                ELSE 'n/a'
            END AS prd_line,
            [prd_start_dt],
            DATEADD(DAY, -1, LEAD(prd_start_dt, 1, NULL) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt
        FROM [DataWarehouse].[branze].[crm_prd_info];

        SET @t2 = SYSDATETIME();
        PRINT '    [DONE] silver.crm_prd_info  -> ' + CAST(DATEDIFF(MILLISECOND, @t1, @t2) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- 2. silver.crm_sales_details
        -- ============================================
        SET @t2 = SYSDATETIME();
        PRINT '>>> [2/6] Loading silver.crm_sales_details...';

        INSERT INTO silver.crm_sales_details
        (
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            sls_order_dt,
            sls_ship_dt,
            sls_due_dt,
            sls_sales,
            sls_quantity,
            sls_price
        )
        SELECT
            [sls_ord_num],
            [sls_prd_key],
            [sls_cust_id],
            TRY_CONVERT(DATE, CAST(sls_order_dt AS VARCHAR(10))) AS sls_order_dt,
            TRY_CONVERT(DATE, CAST(sls_ship_dt  AS VARCHAR(10))) AS sls_ship_dt,
            TRY_CONVERT(DATE, CAST(sls_due_dt   AS VARCHAR(10))) AS sls_due_dt,
            CASE
                WHEN sls_sales IS NULL THEN ABS(sls_price * sls_quantity)
                WHEN sls_sales != sls_quantity * sls_price THEN ABS(sls_price * sls_quantity)
                ELSE ABS(sls_sales)
            END AS sls_sales,
            [sls_quantity],
            CASE
                WHEN sls_price IS NULL THEN sls_sales / sls_quantity
                WHEN sls_price < 0 THEN ABS(sls_price)
                ELSE sls_price
            END AS sls_price
        FROM [DataWarehouse].[branze].[crm_sales_details] AS t
        WHERE (t.sls_sales IS NOT NULL) OR (t.sls_price IS NOT NULL);

        SET @t3 = SYSDATETIME();
        PRINT '    [DONE] silver.crm_sales_details -> ' + CAST(DATEDIFF(MILLISECOND, @t2, @t3) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- 3. silver.crm_cust_info
        -- ============================================
        SET @t3 = SYSDATETIME();
        PRINT '>>> [3/6] Loading silver.crm_cust_info...';

        -- Ensure cst_gndr is wide enough (idempotent-safe)
        ALTER TABLE silver.crm_cust_info
        ALTER COLUMN cst_gndr VARCHAR(20);

        INSERT INTO silver.crm_cust_info
        (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_martial_status,
            cst_gndr,
            cst_create_date
        )
        SELECT
            cst_id,
            cst_key,
            TRIM(cst_firstname) AS cst_firstname,
            TRIM(cst_lastname)  AS cst_lastname,
            CASE
                WHEN UPPER(TRIM(cst_martial_status)) = 'S' THEN 'Single'
                WHEN UPPER(TRIM(cst_martial_status)) = 'M' THEN 'Married'
                ELSE 'n/a'
            END AS cst_martial_status,
            CASE
                WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
                WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
                ELSE 'n/a'
            END AS cst_gndr,
            cst_create_date
        FROM (
            SELECT *,
                   ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS rn
            FROM branze.crm_cust_info
        ) AS last_fig
        WHERE rn = 1
          AND cst_id IS NOT NULL;

        SET @t4 = SYSDATETIME();
        PRINT '    [DONE] silver.crm_cust_info -> ' + CAST(DATEDIFF(MILLISECOND, @t3, @t4) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- 4. silver.erp_px_cat_g1v2
        -- ============================================
        SET @t4 = SYSDATETIME();
        PRINT '>>> [4/6] Loading silver.erp_px_cat_g1v2...';

        INSERT INTO silver.erp_px_cat_g1v2
        (ID, CAT, SUBCAT, MAINTENANCE)
        SELECT
            [ID],
            [CAT],
            [SUBCAT],
            [MAINTENANCE]
        FROM [DataWarehouse].[branze].[erp_px_cat_g1v2];

        SET @t5 = SYSDATETIME();
        PRINT '    [DONE] silver.erp_px_cat_g1v2 -> ' + CAST(DATEDIFF(MILLISECOND, @t4, @t5) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- 5. silver.erp_cust_az12
        -- ============================================
        SET @t5 = SYSDATETIME();
        PRINT '>>> [5/6] Loading silver.erp_cust_az12...';

        INSERT INTO silver.erp_cust_az12
        (CID, BDATE, GEN)
        SELECT
            CASE
                WHEN CID LIKE 'NASA%' THEN SUBSTRING(CID, 4, LEN(CID))
                ELSE CID
            END AS CID,
            CASE
                WHEN BDATE > GETDATE() THEN NULL
                ELSE BDATE
            END AS BDATE,
            CASE
                WHEN UPPER(GEN) = 'F' THEN 'Female'
                WHEN UPPER(GEN) = 'M' THEN 'Male'
                WHEN LEN(GEN) = 0 THEN NULL
                ELSE GEN
            END AS GEN
        FROM [DataWarehouse].[branze].[erp_cust_az12];

        SET @t6 = SYSDATETIME();
        PRINT '    [DONE] silver.erp_cust_az12 -> ' + CAST(DATEDIFF(MILLISECOND, @t5, @t6) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- 6. silver.erp_loc_a101
        -- ============================================
        SET @t6 = SYSDATETIME();
        PRINT '>>> [6/6] Loading silver.erp_loc_a101...';

        INSERT INTO silver.erp_loc_a101
        (CID, CNTRY)
        SELECT
            REPLACE(CID, '-', '') AS CID,
            CASE
                WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
                WHEN CNTRY IN ('US', 'USA') THEN 'United States'
                WHEN CNTRY IS NULL OR LEN(CNTRY) = 0 THEN 'n/a'
                ELSE CNTRY
            END AS CNTRY
        FROM branze.erp_loc_a101;

        SET @t7 = SYSDATETIME();
        PRINT '    [DONE] silver.erp_loc_a101 -> ' + CAST(DATEDIFF(MILLISECOND, @t6, @t7) AS VARCHAR(20)) + ' ms';

        -- ============================================
        -- TOTAL TIMING SUMMARY
        -- ============================================
        DECLARE @total BIGINT = DATEDIFF(MILLISECOND, @t0, @t7);

        PRINT '';
        PRINT '============================================';
        PRINT '   SILVER LAYER LOAD COMPLETE';
        PRINT '============================================';
        PRINT '   Total elapsed: ' + CAST(@total AS VARCHAR(20)) + ' ms (' +
              CAST(@total / 1000.0 AS VARCHAR(20)) + ' sec)';
        PRINT '   End Time: ' + CONVERT(VARCHAR(19), @t7, 120);
        PRINT '============================================';

    END TRY
    BEGIN CATCH
        DECLARE @err_time DATETIME2 = SYSDATETIME();
        DECLARE @total_fail BIGINT = DATEDIFF(MILLISECOND, @t0, @err_time);

        PRINT '';
        PRINT '============================================';
        PRINT '   !!! SILVER LAYER LOAD FAILED !!!';
        PRINT '============================================';
        PRINT '   Error Number : ' + CAST(ERROR_NUMBER() AS VARCHAR(20));
        PRINT '   Error Message: ' + ERROR_MESSAGE();
        PRINT '   Error Line   : ' + CAST(ERROR_LINE() AS VARCHAR(20));
        PRINT '   Failed after : ' + CAST(@total_fail AS VARCHAR(20)) + ' ms';
        PRINT '   End Time     : ' + CONVERT(VARCHAR(19), @err_time, 120);
        PRINT '============================================';

        THROW;   -- re-raise so the caller sees the error
    END CATCH
END;
GO