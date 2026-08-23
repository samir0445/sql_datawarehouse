SELECT current_database();

CREATE OR REPLACE PROCEDURE silver.load_silver()
LANGUAGE plpgsql
AS $$
BEGIN
    TRUNCATE TABLE silver.crm_cust_info;
    RAISE NOTICE'>> Insertng Data Into Silver.crm_cust_info';
    INSERT INTO silver.crm_cust_info(cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date)
    SELECT
            cst_id ,
            cst_key,
            TRIM(cst_firstname) as cst_firstname,
            TRIM(cst_lastname) as cst_lastname ,
            CASE 
                WHEN upper(trim(cst_marital_status))='S' THEN 'Single' 
                WHEN upper(trim(cst_marital_status))='M' THEN 'Married' 
                else 'N/A'
            END as cst_marital_status ,
            
            CASE 
                WHEN upper(trim(cst_gndr))='F' THEN 'Female' 
                WHEN upper(trim(cst_gndr))='M' THEN 'Male' 
                else 'N/A'
            END as cst_gndr,
            cst_create_date 
    FROM (
        
    SELECT * , ROW_NUMBER() OVER( PARTITION BY cst_id ORDER BY cst_create_date DEsc )  as flag
    FROM bronze.crm_cust_info 
    where cst_id is not NULL
    ) t
    where flag =1; 



    TRUNCATE TABLE silver.crm_prd_info;
    RAISE NOTICE'>> Insertng Data Into Silver.crm_prd_info';
    INSERT INTO silver.crm_prd_info (
            prd_id ,
            cat_id,
            prd_key,
            prd_nm ,
            prd_cost ,
            prd_line ,
            prd_start_dt  ,
            prd_end_dt 
    )
    SELECT
            prd_id ,
            replace(substring(prd_key,1,5),'-','_' )as cat_id,
            substring(prd_key,7,length(prd_key))as prd_key,
            prd_nm  ,
            COALESCE(prd_cost,0) as prd_cost ,        
            CASE  upper(trim(prd_line))
            WHEN'M' THEN 'Mountain' 
            WHEN 'R' THEN  'Road'
            WHEN 'T' THEN 'Touring'  
            WHEN 'S' THEN  'Other Sales'
            ELSE  'N/A'
            END as prd_line,
            prd_start_dt  ,
            lead(prd_start_dt) OVER(PARTITION BY prd_key ORDER BY prd_start_dt)-1 as prd_end_dt
    FROM  bronze.crm_prd_info;


    TRUNCATE TABLE silver.crm_sales_details;

    RAISE NOTICE'>> Insertng Data Into Silver.crm_sales_details';
    INSERT INTO silver.crm_sales_details(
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
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        CASE 
            WHEN sls_order_dt = 0
                OR LENGTH(CAST(sls_order_dt AS VARCHAR)) != 8
            THEN NULL
            ELSE TO_DATE(CAST(sls_order_dt AS VARCHAR), 'YYYYMMDD')
        END AS sls_order_dt,
        CASE 
            WHEN sls_ship_dt = 0
                OR LENGTH(CAST(sls_ship_dt AS VARCHAR)) != 8
            THEN NULL
            ELSE TO_DATE(CAST(sls_ship_dt AS VARCHAR), 'YYYYMMDD')
        END AS sls_ship_dt,
        CASE 
            WHEN sls_due_dt = 0
                OR LENGTH(CAST(sls_due_dt AS VARCHAR)) != 8
            THEN NULL
            ELSE TO_DATE(CAST(sls_due_dt AS VARCHAR), 'YYYYMMDD')
        END AS sls_due_dt,
        CASE 
        WHEN sls_sales is NULL or sls_sales <=0 or sls_sales !=  sls_quantity * ABS(sls_price)  
            THEN   sls_quantity * ABS(sls_price) 
        ELSE sls_sales
        END as sls_sales,
        sls_quantity,
        CASE 
        WHEN sls_price is NULL or sls_price <=0 
            THEN    ABS(sls_sales)  /NULLIF(sls_quantity,0)
        ELSE sls_price
        END as sls_price
    FROM  bronze.crm_sales_details;

    TRUNCATE TABLE silver.erp_cust_az12;
    RAISE NOTICE'>> Insertng Data Into Silver.erp_cust_az12';
    INSERT INTO silver.erp_cust_az12 (   
    cid,bdate,gen
    )
    SELECT 
    CASE 
        WHEN cid LIKE 'NAS%' THEN  substring(cid,4,length(cid))
        ELSE  cid
    END as cid,
    CASE 
        WHEN bdate > now() THEN NULL  
        ELSE  bdate
    END as bdate,
    CASE 
        WHEN upper(trim(gen)) in ('F','FEMALE') THEN 'Female'
        WHEN upper(trim(gen)) in ('M','MALE')  THEN 'Male'
        ELSE  'N/A'
    END as gen
    FROM bronze.erp_cust_az12;


    TRUNCATE TABLE silver.erp_loc_a101;
    RAISE NOTICE'>> Insertng Data Into Silver.erp_loc_a101';
    INSERT INTO silver.erp_loc_a101 ( cid , cntry)
    SELECT 
    REPLACE(cid,'-','') as cid,
    CASE
        WHEN trim(cntry)='DE'THEN  'Germany'
        WHEN trim(cntry) in ('USA' ,'US') THEN  'United States'
        WHEN trim(cntry)='' or cntry is NULL THEN  'N/A'
        ELSE  trim(cntry)
    END as cntry
    FROM  bronze.erp_loc_a101;

    TRUNCATE TABLE silver.erp_px_cat_g1v2;
    RAISE NOTICE'>> Insertng Data Into Silver.erp_px_cat_g1v2';
    INSERT INTO silver.erp_px_cat_g1v2 (
        id ,
    cat ,
    subcat ,
    maintenance
    )
    SELECT
        id ,
    cat ,
    subcat ,
    maintenance
    FROM bronze.erp_px_cat_g1v2;

EXCEPTION
    WHEN OTHERS THEN

        RAISE NOTICE '========================================';
        RAISE NOTICE 'ERROR OCCURRED WHILE LOADING silver';
        RAISE NOTICE 'SQLSTATE: %', SQLSTATE;
        RAISE NOTICE 'ERROR: %', SQLERRM;
        RAISE NOTICE '========================================';

        -- Re-throw the error
        RAISE;


END;
$$;
  
  call silver.load_silver();




   
