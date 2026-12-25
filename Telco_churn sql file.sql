CREATE DATABASE telco_churn;
USE telco_churn;

CREATE TABLE telco_raw (
    customerID       VARCHAR(20),
    gender           VARCHAR(10),
    SeniorCitizen    VARCHAR(5),
    Partner          VARCHAR(5),
    Dependents       VARCHAR(5),
    tenure           VARCHAR(10),
    PhoneService     VARCHAR(5),
    MultipleLines    VARCHAR(30),
    InternetService  VARCHAR(30),
    OnlineSecurity   VARCHAR(30),
    OnlineBackup     VARCHAR(30),
    DeviceProtection VARCHAR(30),
    TechSupport      VARCHAR(30),
    StreamingTV      VARCHAR(30),
    StreamingMovies  VARCHAR(30),
    Contract         VARCHAR(30),
    PaperlessBilling VARCHAR(5),
    PaymentMethod    VARCHAR(40),
    MonthlyCharges   VARCHAR(20),
    TotalCharges     VARCHAR(20),
    Churn            VARCHAR(5) );
SELECT COUNT(*) FROM telco_raw;                         
SELECT * FROM telco_raw LIMIT 5;                        
SELECT COUNT(*) FROM telco_raw WHERE TRIM(TotalCharges) = ''; 

-- Distinct values in the categorical columns  
SELECT Contract, COUNT(*) FROM telco_raw GROUP BY Contract;
SELECT InternetService, COUNT(*) FROM telco_raw GROUP BY InternetService;
SELECT PaymentMethod, COUNT(*) FROM telco_raw GROUP BY PaymentMethod;
SELECT Churn, COUNT(*) FROM telco_raw GROUP BY Churn;
SELECT SeniorCitizen, COUNT(*) FROM telco_raw GROUP BY SeniorCitizen;

SET SQL_SAFE_UPDATES = 0;
CREATE TABLE telco_customers_clean AS SELECT * FROM telco_raw;
UPDATE telco_customers_clean SET TotalCharges = '0' WHERE TRIM(TotalCharges) = '';
ALTER TABLE telco_customers_clean MODIFY TotalCharges DECIMAL(10,2);

ALTER TABLE telco_customers_clean MODIFY tenure INT,MODIFY MonthlyCharges DECIMAL(10,2);

UPDATE telco_customers_clean SET SeniorCitizen = CASE WHEN SeniorCitizen = '1' THEN 'Yes' ELSE 'No' END;
ALTER TABLE telco_customers_clean
ADD ChurnFlag INT,
ADD TenureBand VARCHAR(20),
ADD TenureBandOrder INT,
ADD ChargesBand VARCHAR(20);
UPDATE telco_customers_clean
SET ChurnFlag = CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END,
    TenureBand = CASE
        WHEN tenure <= 12 THEN '0-12 months'
        WHEN tenure <= 24 THEN '13-24 months'
        WHEN tenure <= 48 THEN '25-48 months'
        ELSE '49-72 months' END,
    TenureBandOrder = CASE
        WHEN tenure <= 12 THEN 1
        WHEN tenure <= 24 THEN 2
        WHEN tenure <= 48 THEN 3
        ELSE 4 END ;
-- checking
SELECT COUNT(*) FROM telco_customers_clean;            -- 7043

SELECT SUM(ChurnFlag) AS churned,
       ROUND(AVG(ChurnFlag)*100, 1) AS churn_rate_pct
FROM telco_customers_clean;                            -- 1869 and 26.5

SELECT COUNT(*) FROM telco_customers_clean
WHERE TotalCharges = 0;                                -- 11

SELECT TenureBand, COUNT(*) FROM telco_customers_clean
GROUP BY TenureBand;                                   -- 4 rows
    
SELECT * FROM telco_customers_clean LIMIT 10;
ALTER TABLE telco_customers_clean
DROP COLUMN ChargesBand;
DESCRIBE telco_customers_clean;


