CREATE DATABASE IF NOT EXISTS portfolio_churn;
USE portfolio_churn;

DROP TABLE IF EXISTS stg_Raw_Churn;

CREATE TABLE stg_Raw_Churn (
    CustomerID VARCHAR(50),
    Count VARCHAR(10),
    Country VARCHAR(50),
    State VARCHAR(50),
    City VARCHAR(100),
    Zip_Code VARCHAR(20),
    Lat_Long VARCHAR(100),
    Latitude VARCHAR(30),
    Longitude VARCHAR(30),
    Gender VARCHAR(20),
    Senior_Citizen VARCHAR(10),
    Partner VARCHAR(10),
    Dependents VARCHAR(10),
    Tenure_Months VARCHAR(10),
    Phone_Service VARCHAR(10),
    Multiple_Lines VARCHAR(50),
    Internet_Service VARCHAR(50),
    Online_Security VARCHAR(50),
    Online_Backup VARCHAR(50),
    Device_Protection VARCHAR(50),
    Tech_Support VARCHAR(50),
    Streaming_TV VARCHAR(50),
    Streaming_Movies VARCHAR(50),
    Contract VARCHAR(50),
    Paperless_Billing VARCHAR(10),
    Payment_Method VARCHAR(100),
    Monthly_Charges VARCHAR(20),
    Total_Charges VARCHAR(20),
    Churn_Label VARCHAR(10),
    Churn_Value VARCHAR(10),
    Churn_Score VARCHAR(10),
    CLTV VARCHAR(20),
    Churn_Reason VARCHAR(255)
);

SELECT COUNT(*) FROM stg_raw_churn;

-- CONFIRMING ALL THE ROWS HAVE BEEN IMPORTED INTO STAGING TABLE

-- DESIGNING schema

-- 1. DIM_CUSTOMER (Demographics)

DROP TABLE IF EXISTS Dim_Customer;
CREATE TABLE Dim_Customer (
    Customer_ID VARCHAR(50) PRIMARY KEY,
    Gender VARCHAR(10),
    Senior_Citizen VARCHAR(5),
    Partner VARCHAR(5),
    Dependents VARCHAR(5)
);

INSERT INTO Dim_Customer (Customer_ID, Gender, Senior_Citizen, Partner, Dependents)
SELECT DISTINCT CustomerID, Gender, Senior_Citizen, Partner, Dependents 
FROM stg_Raw_Churn;


-- 2. DIM_LOCATION (New Geographic Dimension)

DROP TABLE IF EXISTS Dim_Location;
CREATE TABLE Dim_Location (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(50),
    Country VARCHAR(50),
    State VARCHAR(50),
    City VARCHAR(100),
    Zip_Code VARCHAR(20),
    Latitude DECIMAL(10,6),
    Longitude DECIMAL(10,6)
);

INSERT INTO Dim_Location (Customer_ID, Country, State, City, Zip_Code, Latitude, Longitude)
SELECT 
    CustomerID, Country, State, City, Zip_Code,
    CAST(Latitude AS DECIMAL(10,6)),
    CAST(Longitude AS DECIMAL(10,6))
FROM stg_Raw_Churn;


-- 3. DIM_SERVICES (Core Product Usage)

DROP TABLE IF EXISTS Dim_Services;
CREATE TABLE Dim_Services (
    Service_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(50),
    Phone_Service VARCHAR(5),
    Multiple_Lines VARCHAR(25),
    Internet_Service VARCHAR(25),
    Online_Security VARCHAR(25),
    Online_Backup VARCHAR(25),
    Device_Protection VARCHAR(25),
    Tech_Support VARCHAR(25),
    Streaming_TV VARCHAR(25),
    Streaming_Movies VARCHAR(25)
);

INSERT INTO Dim_Services (Customer_ID, Phone_Service, Multiple_Lines, Internet_Service, Online_Security, Online_Backup, Device_Protection, Tech_Support, Streaming_TV, Streaming_Movies)
SELECT CustomerID, Phone_Service, Multiple_Lines, Internet_Service, Online_Security, Online_Backup, Device_Protection, Tech_Support, Streaming_TV, Streaming_Movies
FROM stg_Raw_Churn;


-- 4. DIM_CONTRACT (Payment & Agreement structures)

DROP TABLE IF EXISTS Dim_Contract;
CREATE TABLE Dim_Contract (
    Contract_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(50),
    Contract_Type VARCHAR(50),
    Paperless_Billing VARCHAR(5),
    Payment_Method VARCHAR(50)
);

INSERT INTO Dim_Contract (Customer_ID, Contract_Type, Paperless_Billing, Payment_Method)
SELECT CustomerID, Contract, Paperless_Billing, Payment_Method
FROM stg_Raw_Churn;


-- 5. FACT_BILLING & CHURN (Central Measurement Hub)

DROP TABLE IF EXISTS Fact_Billing;
CREATE TABLE Fact_Billing (
    Billing_ID INT AUTO_INCREMENT PRIMARY KEY,
    Customer_ID VARCHAR(50),
    Tenure_Months INT,
    Monthly_Charges DECIMAL(10,2),
    Total_Charges DECIMAL(10,2),
    Churn_Value INT,
    Churn_Score INT,
    CLTV DECIMAL(10,2),
    Churn_Reason VARCHAR(255),
    FOREIGN KEY (Customer_ID) REFERENCES Dim_Customer(Customer_ID)
);

INSERT INTO Fact_Billing (Customer_ID, Tenure_Months, Monthly_Charges, Total_Charges, Churn_Value, Churn_Score, CLTV, Churn_Reason)
SELECT 
    CustomerID, 
    CAST(Tenure_Months AS UNSIGNED), 
    CAST(Monthly_Charges AS DECIMAL(10,2)),
    CASE 
        WHEN TRIM(Total_Charges) = '' OR Total_Charges IS NULL THEN 0.00 
        ELSE CAST(Total_Charges AS DECIMAL(10,2)) 
    END,
    CAST(Churn_Value AS UNSIGNED),
    CAST(Churn_Score AS UNSIGNED),
    CAST(CLTV AS DECIMAL(10,2)),
    NULLIF(TRIM(Churn_Reason), '')
FROM stg_Raw_Churn;




select * from dim_contract
