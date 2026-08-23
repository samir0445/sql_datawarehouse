SELECT current_database();

CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
BEGIN
    DROP TABLE IF EXISTS bronze.crm_cust_info;
    DROP TABLE IF EXISTS bronze.erp_px_cat_g1v2;

    DROP TABLE IF EXISTS  bronze.crm_prd_info;
    DROP TABLE IF EXISTS bronze.crm_sales_details;
    DROP TABLE IF EXISTS  bronze.erp_cust_az12;
    DROP TABLE IF EXISTS  bronze.erp_loc_a101;
    CREATE TABLE bronze.crm_cust_info(
        cst_id INT,
        cst_key VARCHAR(50),
        cst_firstname VARCHAR(50),
        cst_lastname VARCHAR(50),
        cst_material_status VARCHAR(50),
        cst_gndr VARCHAR(50),
        cst_create_date DATE
    );

    CREATE TABLE bronze.crm_prd_info(
        prd_id INT,
        prd_key VARCHAR(50),
        prd_nm  VARCHAR(50),
        prd_cost INT,
        prd_line  VARCHAR(50),
        prd_start_dt  DATE,
        prd_end_dt  DATE
    );


    CREATE TABLE bronze.crm_sales_details(
        sls_ord_num VARCHAR(50),
        sls_prd_key  VARCHAR(50),
        sls_cust_id INT,
        sls_order_dt  INT,
        sls_ship_dt  INT,
        sls_due_dt  INT,
        sls_sales  INT,
        sls_quantity  INT,
        sls_price  INT
    );

    CREATE TABLE  bronze.erp_cust_az12(
        cid VARCHAR(50),
        bdate DATE,
        gen VARCHAR(50)
    );
    CREATE TABLE  bronze.erp_loc_a101(
        cid VARCHAR(50),
        cntry VARCHAR(50)
    );

    CREATE TABLE bronze.erp_px_cat_g1v2(
        id VARCHAR(50),
        cat VARCHAR(50) ,
        subcat VARCHAR(50),
        maintenance VARCHAR(50)
    );


    TRUNCATE TABLE bronze.crm_cust_info;
    TRUNCATE TABLE bronze.crm_prd_info;
    TRUNCATE TABLE bronze.crm_sales_details;
    TRUNCATE TABLE bronze.erp_cust_az12;
    TRUNCATE TABLE bronze.erp_loc_a101;
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;




    COPY bronze.crm_prd_info
    FROM '/data/datasource/source_crm/prd_info.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );
    COPY bronze.crm_cust_info
    FROM '/data/datasource/source_crm/cust_info.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );
    COPY bronze.crm_sales_details
    FROM '/data/datasource/source_crm/sales_details.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );


    COPY bronze.erp_cust_az12
    FROM '/data/datasource/source_erp/CUST_AZ12.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );
    COPY bronze.erp_loc_a101
    FROM '/data/datasource/source_erp/LOC_A101.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );
    COPY bronze.erp_px_cat_g1v2
    FROM '/data/datasource/source_erp/PX_CAT_G1V2.csv'
    WITH (
        FORMAT csv,
        HEADER true,
        DELIMITER ','
    );

END;
$$;

CALL bronze.load_bronze();

SELECT * FROM bronze.crm_cust_info limit 10;
SELECT * FROM bronze.crm_prd_info limit 10;
SELECT * FROM bronze.crm_sales_details limit 10;
SELECT * FROM bronze.erp_cust_az12 limit 10;

SELECT * FROM bronze.erp_loc_a101 limit 10;
SELECT * FROM bronze.erp_px_cat_g1v2 limit 10;


