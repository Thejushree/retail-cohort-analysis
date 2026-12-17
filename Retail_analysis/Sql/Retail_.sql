CREATE DATABASE Retail_analysis;

USE Retail_analysis;
DROP TABLE  IF EXISTS online_retail;
CREATE TABLE online_retail(
	InvoiceNo VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate VARCHAR(20),
    UnitPrice DECIMAL(10,2),
    CustomerID VARCHAR(20),
    Country VARCHAR(50)
);
TRUNCATE TABLE online_retail;
SET GLOBAL local_infile=1;
TRUNCATE TABLE online_retail;
LOAD DATA LOCAL INFILE 'C:/Users/Dell/OneDrive/Desktop/online_retail.csv'
INTO TABLE online_retail
CHARACTER SET latin1
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT count(*) FROM online_retail;

ALTER TABLE online_retail ADD COLUMN InvoiceDate_Clean DATETIME;

SET SQL_SAFE_UPDATES=0;
SET sql_mode= '';
UPDATE online_retail
SET InvoiceDate_Clean=str_to_date(InvoiceDate ,'%d-%m-%Y %H:%i');

SELECT COUNT(*) FROM online_retail WHERE InvoiceDate_Clean IS NULL;

SELECT DISTINCT InvoiceDate
FROM online_retail
WHERE InvoiceDate_Clean IS NULL
LIMIT 20;

SELECT * FROM online_retail;

SET SQL_SAFE_UPDATES=0;
SET sql_mode= '';
UPDATE online_retail
SET InvoiceDate_Clean = COALESCE(
	STR_TO_DATE(InvoiceDate, '%d-%m-&Y %H:%i'),
    STR_TO_DATE(InvoiceDate, '%m/%d/%Y %H:%i')
)
WHERE InvoiceDate_Clean IS NULL;

SELECT COUNT(*) FROM online_retail WHERE InvoiceDate_Clean IS NULL;

SELECT InvoiceDate,InvoiceDate_Clean
FROM online_retail
ORDER BY RAND()
LIMIT 10;

ALTER TABLE online_retail DROP COLUMN InvoiceDate;
ALTER TABLE online_retail
CHANGE COLUMN InvoiceDate_Clean InvoiceDate DATETIME;

DESCRIBE online_retail;

SELECT count(*) fROM online_retail
WHERE CustomerID IS NULL OR CustomerID = '';

DROP TABLE IF EXISTS online_retail_clean;
CREATE TABLE online_retail_clean AS
SELECT * FROM online_retail
WHERE CustomerID IS NOT NULL AND CustomerID != '';
SELECT count(*) FROM online_retail_clean;

CREATE TABLE customer_first_purchase AS 
SELECT customerID, MIN(InvoiceDate) AS FirstPurchaseDate
FROM online_retail_clean
GROUP BY customerID;

SELECT count(*) FROM customer_first_purchase;

CREATE TABLE customer_cohort_activity AS
SELECT 
	o.customerID,o.InvoiceDate,c.FirstPurchaseDate,
    timestampdiff(MONTH,c.FirstpurchaseDate,o.InvoiceDate) AS MonthSinceFirstPurchase
FROM online_retail_clean as o
JOIN customer_first_purchase as c
ON o.customerID=c.customerID;

SELECT * FROM customer_cohort_activity;

SELECT * FROM customer_cohort_activity
WHERE MonthSinceFirstPurchase > 0
LIMIT 10;

SELECT MIN(MonthSinceFirstPurchase),MAX(MonthSinceFirstPurchase),count(*)
FROM customer_cohort_activity;

DROP TABLE IF EXISTS cohort_table;
CREATE TABLE cohort_table AS
SELECT 
DATE_FORMAT(FirstPurchaseDate,'%Y-%m') AS CohortMonth,
MonthSinceFirstPurchase,
COUNT(DISTINCT customerID) AS ActiveCustomers
FROM customer_cohort_activity
GROUP BY CohortMonth,MonthSinceFirstPurchase
ORDER BY CohortMONTH,MonthSinceFirstPurchase;

SELECT * FROM cohort_table;

SELECT 
	CohortMonth,
    Month_0,
    ROUND(Month_1/Month_0 * 100,1) AS Retention_Month_1,
    ROUND(Month_2/Month_0 * 100,1) AS Retention_Month_2,
    ROUND(Month_3/Month_0 * 100,1) AS Retention_Month_3,
    ROUND(Month_4/Month_0 * 100,1) AS Retention_Month_4,
    ROUND(Month_5/Month_0 * 100,1) AS Retention_Month_5
FROM (
	SELECT 
		CohortMonth,
        SUM(CASE WHEN MonthSinceFirstPurchase=0 THEN ActiveCustomers END) AS Month_0,
        SUM(CASE WHEN MonthSinceFirstPurchase=1 THEN ActiveCustomers END) AS Month_1,
        SUM(CASE WHEN MonthSinceFirstPurchase=2 THEN ActiveCustomers END) AS Month_2,
        SUM(CASE WHEN MonthSinceFirstPurchase=3 THEN ActiveCustomers END) AS Month_3,
        SUM(CASE WHEN MonthSinceFirstPurchase=4 THEN ActiveCustomers END) AS Month_4,
        SUM(CASE WHEN MonthSinceFirstPurchase=5 THEN ActiveCustomers END) AS Month_5
	FROM cohort_table
    GROUP BY CohortMonth
) AS cohort_counts
GROUP BY CohortMonth;

SELECT MIN(InvoiceDate),MAX(InvoiceDate)
FROM online_retail_clean;
    
select * from online_retail_clean;

SELECT *
FROM online_retail_clean
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/online_retail_clean.csv'
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n';

SHOW VARIABLES LIKE 'secure_file_priv';






