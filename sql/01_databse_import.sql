CREATE DATABASE naturesBasket_grocery;
GO
USE naturesBasket_grocery;
GO
CREATE SCHEMA raw;
GO
CREATE SCHEMA clean;
GO

CREATE TABLE raw.transaction_data (
    household_key      VARCHAR(50),
    BASKET_ID          VARCHAR(50),
    [DAY]              VARCHAR(50),
    PRODUCT_ID         VARCHAR(50),
    QUANTITY           VARCHAR(50),
    SALES_VALUE        VARCHAR(50),
    STORE_ID           VARCHAR(50),
    RETAIL_DISC        VARCHAR(50),
    TRANS_TIME         VARCHAR(50),
    WEEK_NO            VARCHAR(50),
    COUPON_DISC        VARCHAR(50),
    COUPON_MATCH_DISC  VARCHAR(50)
);


BULK INSERT raw.transaction_data
FROM 'C:\Users\aditi\OneDrive\Desktop\dunhubby customer\dataset\transaction_data.csv'   -- change to the path 
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,            -- skip the header row
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);


-- Produts table import

USE naturesBasket_grocery;
GO
DROP TABLE IF EXISTS raw.product;
CREATE TABLE raw.product (
    PRODUCT_ID VARCHAR(255), 
    MANUFACTURER VARCHAR(255), 
    DEPARTMENT VARCHAR(255),
    BRAND VARCHAR(255), 
    COMMODITY_DESC VARCHAR(255),
    SUB_COMMODITY_DESC VARCHAR(255), 
    CURR_SIZE_OF_PRODUCT VARCHAR(255)
);

BULK INSERT raw.product
FROM 'C:\Users\aditi\OneDrive\Desktop\dunhubby customer\dataset\product.csv'   -- change to the path 
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,            -- skip the header row
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);

