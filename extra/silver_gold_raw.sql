 
 
 select ${POSTGRES_PASSWORD}



 select 
            pn.prd_id ,
            pn.cat_id,
            pn.prd_key,
            pn.prd_nm ,
            pn.prd_cost ,
            pn.prd_line ,
            pn.prd_start_dt  ,
            pn.prd_end_dt 
 FROM silver.crm_prd_info as pn 

 on 

 SELECT * from silver.crm_prd_info;

 SELECT * from silver.crm_sales_details 

CREATE VIEW gold.fact_sales AS
