SELECT current_database();

    ( bronze.crm_cust_info;
   bronze.erp_px_cat_g1v2;

     bronze.crm_prd_info; bronze.crm_sales_details;

   bronze.erp_cust_az12;
     bronze.erp_loc_a101;)

SELECT *  from bronze.crm_cust_info limit 1000

-- detect duplicate in primary key;

SELECT prd_id, count(*) as cnt from silver.crm_prd_info GROUP BY prd_id having count(*)>1;

SELECT * FROM bronze.crm_cust_info where cst_id =29466;




select DISTINCT cst_gndr from crm_cust_info;
select DISTINCT cst_material_status from crm_cust_info;
-- handle string part

SELECT cst_gndr
FROM bronze.crm_cust_info where cst_gndr != TRIM(cst_gndr);

select prd_cost FROM   silver.crm_prd_info WHERE prd_cost<0 or prd_cost is NULL;


  

 SELECT
        prd_id ,
        prd_key ,
        replace(substring(prd_key,1,5),'-','_' )as cat_id,
        prd_nm  ,
        prd_cost ,
        prd_line  ,
        prd_start_dt  ,
        lead(prd_start_dt) OVER(PARTITION BY prd_key ORDER BY prd_start_dt) as prd_end_dt
  FROM  bronze.crm_prd_info
  WHERE prd_end_dt <prd_start_dt

  SELECT DISTINCT id FROM bronze.erp_px_cat_g1v2;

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


SELECT
sls_cust_id,
sls_sales,
sls_quantity,
sls_price
from silver.crm_sales_details
where sls_sales is null or sls_sales <0 or
sls_quantity is NULL or sls_quantity <0 or 
sls_price is null or sls_price <0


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




SELECT 
  cid,bdate,gen
FROM bronze.erp_cust_az12
WHERE bdate is null or bdate > now();

SELECT 
  cid,
  CASE 
    WHEN cid LIKE 'NAS%' THEN  substring(cid,4,length(cid))
    ELSE  cid
  END as cid,
  bdate,
  CASE 
    WHEN bdate > now() THEN NULL  
    ELSE  bdate
  END as bdate,
  gen,
  CASE 
    WHEN upper(trim(gen)) in ('F','FEMALE') THEN 'Female'
    WHEN upper(trim(gen)) in ('M','MALE')  THEN 'Male'
    ELSE  'N/A'
  END as genn
   FROM bronze.erp_cust_az12



   SELECT 
   REPLACE(cid,'-','') as cid,
   CASE
    WHEN trim(cntry)='DE'THEN  'Germany'
    WHEN trim(cntry) in ('USA' ,'US') THEN  'United States'
    WHEN trim(cntry)='' or cntry is NULL THEN  'N/A'
    ELSE  trim(cntry)
   END as cntry
    FROM  bronze.erp_loc_a101
  

    SELECT DISTINCT cntry , CASE
    WHEN trim(cntry)='DE'THEN  'Germany'
    WHEN trim(cntry) in ('USA' ,'US') THEN  'United States'
    WHEN trim(cntry)='' or cntry is NULL THEN  'N/A'
    ELSE  trim(cntry)
   END as cntrym from  bronze.erp_loc_a101


SELECT
 id ,
  cat ,
  subcat ,
  maintenance
FROM bronze.erp_px_cat_g1v2

SELECT DISTINCT maintenance FROM bronze.erp_px_cat_g1v2