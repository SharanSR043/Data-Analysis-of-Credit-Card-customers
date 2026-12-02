CREATE DATABASE CustomerCreditCardDB;
USE CustomerCreditCardDB;

CREATE TABLE Customer
(
    Client_Num BIGINT PRIMARY KEY,
    Customer_Age INT NOT NULL,
    Gender VARCHAR(10),
    Dependent_Count INT,
    Education_Level VARCHAR(50),
    Marital_Status VARCHAR(20),
    state_cd VARCHAR(10),
    Zipcode INT,
    Car_Owner VARCHAR(10),
    House_Owner VARCHAR(10),
    Personal_loan VARCHAR(10),
    contact VARCHAR(20),
    Customer_Job VARCHAR(100),
    Income BIGINT,
    Cust_Satisfaction_Score INT
);

CREATE TABLE Credit_Card
(
    Client_Num BIGINT PRIMARY KEY,
    Card_Category VARCHAR(20),
    Annual_Fees INT,
    Activation_30_Days INT,
    Customer_Acq_Cost INT,
    Week_Start_Date DATE,
    Week_Num VARCHAR(10),
    Qtr VARCHAR(10),
    current_year INT,
    Credit_Limit DECIMAL(18,2),
    Total_Revolving_Bal INT,
    Total_Trans_Amt INT,
    Total_Trans_Vol INT,
    Avg_Utilization_Ratio DECIMAL(10,4),
    Use_Chip VARCHAR(20),
    Exp_Type VARCHAR(50),
    Interest_Earned DECIMAL(18,2),
    Delinquent_Acc INT
);

CREATE TABLE Customer_Add
(
    Client_Num BIGINT PRIMARY KEY,
    Customer_Age INT NOT NULL,
    Gender VARCHAR(10),
    Dependent_Count INT,
    Education_Level VARCHAR(50),
    Marital_Status VARCHAR(20),
    state_cd VARCHAR(10),
    Zipcode INT,
    Car_Owner VARCHAR(10),
    House_Owner VARCHAR(10),
    Personal_loan VARCHAR(10),
    contact VARCHAR(20),
    Customer_Job VARCHAR(100),
    Income BIGINT,
    Cust_Satisfaction_Score INT
);


CREATE TABLE CreditCard_Add
(
    Client_Num BIGINT PRIMARY KEY,
    Card_Category VARCHAR(20),
    Annual_Fees INT,
    Activation_30_Days INT,
    Customer_Acq_Cost INT,
    Week_Start_Date DATE,
    Week_Num VARCHAR(10),
    Qtr VARCHAR(10),
    current_year INT,
    Credit_Limit DECIMAL(18,2),
    Total_Revolving_Bal INT,
    Total_Trans_Amt INT,
    Total_Trans_Ct INT,
    Avg_Utilization_Ratio DECIMAL(10,4),
    Use_Chip VARCHAR(20),
    Exp_Type VARCHAR(50),
    Interest_Earned DECIMAL(18,2),
    Delinquent_Acc INT,

    CONSTRAINT FK_CreditCardAdd_CustomerAdd
    FOREIGN KEY (Client_Num)
    REFERENCES Customer_Add(Client_Num)
);



SELECT COUNT(*) AS Customer_Count
FROM Customer;
SELECT COUNT(*) AS CreditCard_Count
FROM Credit_Card;

SELECT COUNT(*) AS CustomerAdd_Count
FROM Customer_Add;

SELECT COUNT(*) AS CreditCardAdd_Count
FROM CreditCard_Add;


-- Duplicate records
SELECT Client_Num, COUNT(*)
FROM Customer
GROUP BY Client_Num
HAVING COUNT(*) > 1;

SELECT Client_Num, COUNT(*)
FROM Credit_Card
GROUP BY Client_Num
HAVING COUNT(*) > 1;


SELECT Client_Num, COUNT(*)
FROM Customer_Add
GROUP BY Client_Num
HAVING COUNT(*) > 1;


SELECT Client_Num, COUNT(*)
FROM CreditCard_Add
GROUP BY Client_Num
HAVING COUNT(*) > 1;

-- null values
SELECT
COUNT(*)-COUNT(Client_Num) AS Client_Num_NULL,
COUNT(*)-COUNT(Customer_Age) AS Customer_Age_NULL,
COUNT(*)-COUNT(Gender) AS Gender_NULL
FROM Customer;

-- 1. Revenue by Gender
SELECT
    c.Gender,
    SUM(cc.Total_Trans_Amt) AS Total_Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Gender;

-- 2. Revenue by Income Category
SELECT
    c.Customer_Job,
    SUM(cc.Total_Trans_Amt) AS Total_Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Customer_Job;

-- 3. Revenue by Education Level
SELECT
    c.Education_Level,
    SUM(cc.Total_Trans_Amt) AS Total_Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Education_Level;

-- 4. Revenue by Marital Status
SELECT
    c.Marital_Status,
    SUM(cc.Total_Trans_Amt) AS Total_Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Marital_Status;

-- 5. Revenue by State
SELECT
    c.state_cd,
    SUM(cc.Total_Trans_Amt) AS Total_Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.state_cd
ORDER BY Total_Revenue DESC;

-- Customer Analysis
-- Top 10 Customers by Revenue
SELECT
    c.Client_Num,
    SUM(cc.Total_Trans_Amt) AS Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Client_Num
ORDER BY Revenue DESC
LIMIT 10;

-- Top 10 States by Revenue
SELECT
    c.state_cd,
    SUM(cc.Total_Trans_Amt) AS Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.state_cd
ORDER BY Revenue DESC
LIMIT 10;

-- Customer Segmentation 
-- High Value Customers Revenue > 10000
-- Medium Value Customers Revenue between 5000 and 10000
-- Low Value Customers Revenue < 5000
SELECT 
	c.Client_Num, 
    SUM(cc.Total_Trans_Amt) AS Revenue, 
    CASE 
		WHEN SUM(cc.Total_Trans_Amt) > 10000 THEN 'High Value Customer'
        WHEN SUM(cc.Total_Trans_Amt) BETWEEN 5000 AND 10000 THEN 'Medium Value Customer'
        ELSE 'Low Value Customer' 
	END AS Customer_Segment 
FROM Customer c 
JOIN Credit_Card cc 
ON c.Client_Num = cc.Client_Num 
GROUP BY c.Client_Num;

-- Revenue Contribution Analysis
-- Revenue Contribution by Gender
SELECT
    c.Gender,
    ROUND(
        SUM(cc.Total_Trans_Amt) * 100 /
        (SELECT SUM(Total_Trans_Amt) FROM Credit_Card),2
    ) AS Revenue_Percentage
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Gender;

-- Revenue Contribution by Income Category
SELECT
    c.Customer_Job,
    ROUND(
        SUM(cc.Total_Trans_Amt) * 100 /
        (SELECT SUM(Total_Trans_Amt) FROM Credit_Card),2
    ) AS Revenue_Percentage
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Customer_Job;

-- Revenue Contribution by State
SELECT
    c.state_cd,
    ROUND(
        SUM(cc.Total_Trans_Amt) * 100 /
        (SELECT SUM(Total_Trans_Amt) FROM Credit_Card),2
    ) AS Revenue_Percentage
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.state_cd;

-- Window Functions
-- Rank Customers Based on Revenue
SELECT
    c.Client_Num,
    SUM(cc.Total_Trans_Amt) AS Revenue,
    RANK() OVER(
        ORDER BY SUM(cc.Total_Trans_Amt) DESC
    ) AS Customer_Rank
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Client_Num;

-- Dense Rank Customers
SELECT
    c.Client_Num,
    SUM(cc.Total_Trans_Amt) AS Revenue,
    DENSE_RANK() OVER(
        ORDER BY SUM(cc.Total_Trans_Amt) DESC
    ) AS Dense_Rank_No
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Client_Num;

-- Row Number
SELECT
    c.Client_Num,
    SUM(cc.Total_Trans_Amt) AS Revenue,
    ROW_NUMBER() OVER(
        ORDER BY SUM(cc.Total_Trans_Amt) DESC
    ) AS Row_Num
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.Client_Num;

-- Rank States by Revenue
SELECT
    c.state_cd,
    SUM(cc.Total_Trans_Amt) AS Revenue,
    RANK() OVER(
        ORDER BY SUM(cc.Total_Trans_Amt) DESC
    ) AS State_Rank
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
GROUP BY c.state_cd;


-- 1. Running Revenue Analysis
SELECT 
	Week_Start_Date, 
    SUM(Total_Trans_Amt) AS Revenue, 
    SUM(SUM(Total_Trans_Amt)) 
		OVER(ORDER BY Week_Start_Date) AS Running_Revenue 
FROM Credit_Card 
GROUP BY Week_Start_Date;

-- 2. Moving Average Analysis
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Revenue,
    AVG(SUM(Total_Trans_Amt))
    OVER(
        ORDER BY Week_Start_Date
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS Moving_Average
FROM Credit_Card
GROUP BY Week_Start_Date;

-- 3. Revenue Trend Analysis Using LAG()

SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Current_Revenue,
    LAG(SUM(Total_Trans_Amt))
    OVER(ORDER BY Week_Start_Date)
    AS Previous_Revenue
FROM Credit_Card
GROUP BY Week_Start_Date;

-- 4. Revenue Growth Analysis
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Current_Revenue,

    LAG(SUM(Total_Trans_Amt))
    OVER(ORDER BY Week_Start_Date)
    AS Previous_Revenue,

    ROUND(
        (
            SUM(Total_Trans_Amt)
            -
            LAG(SUM(Total_Trans_Amt))
            OVER(ORDER BY Week_Start_Date)
        )
        /
        LAG(SUM(Total_Trans_Amt))
        OVER(ORDER BY Week_Start_Date)
        *100,
        2
    ) AS Growth_Percentage
FROM Credit_Card
GROUP BY Week_Start_Date;


-- 5. Customer Ranking Analysis
SELECT
    Client_Num,
    Total_Trans_Amt,
    RANK()
    OVER(
        ORDER BY Total_Trans_Amt DESC
    ) AS Customer_Rank
FROM Credit_Card;

SELECT
    Client_Num,
    Total_Trans_Amt,
    DENSE_RANK()
    OVER(
        ORDER BY Total_Trans_Amt DESC
    ) AS Dense_Rank_No
FROM Credit_Card;

SELECT
    Client_Num,
    Total_Trans_Amt,
    ROW_NUMBER()
    OVER(
        ORDER BY Total_Trans_Amt DESC
    ) AS Row_Number_No
FROM Credit_Card;


-- 6. LEAD() Function
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Revenue,

    LEAD(SUM(Total_Trans_Amt))
    OVER(
        ORDER BY Week_Start_Date
    ) AS Next_Revenue
FROM Credit_Card
GROUP BY Week_Start_Date;


-- 7. NTILE()
SELECT
    Client_Num,
    Total_Trans_Amt,

    NTILE(4)
    OVER(
        ORDER BY Total_Trans_Amt DESC
    ) AS Revenue_Quartile
FROM Credit_Card;

-- 8. CUME_DIST()
SELECT
    Client_Num,
    Total_Trans_Amt,

    CUME_DIST()
    OVER(
        ORDER BY Total_Trans_Amt DESC
    ) AS Cumulative_Distribution
FROM Credit_Card;

-- 9. PERCENT_RANK()
SELECT 
	Client_Num,
    Total_Trans_Amt,
    PERCENT_RANK() 
    OVER ( 
		ORDER BY Total_Trans_Amt DESC
	) AS Percent_Rank_Value 
FROM Credit_Card;

-- Top Revenue Customers

SELECT
    Client_Num,
    Total_Trans_Amt
FROM Credit_Card
ORDER BY Total_Trans_Amt DESC
LIMIT 10;

--  Revenue Distribution
-- Using NTILE())
SELECT
    Client_Num,
    Total_Trans_Amt,
    NTILE(4) OVER (
        ORDER BY Total_Trans_Amt DESC
    ) AS Revenue_Quartile
FROM Credit_Card;

-- Revenue Distribution Summary
SELECT
    Revenue_Quartile,
    COUNT(*) AS No_of_Customers,
    MIN(Total_Trans_Amt) AS Min_Revenue,
    MAX(Total_Trans_Amt) AS Max_Revenue,
    AVG(Total_Trans_Amt) AS Avg_Revenue
FROM (
    SELECT
        Client_Num,
        Total_Trans_Amt,
        NTILE(4) OVER (
            ORDER BY Total_Trans_Amt DESC
        ) AS Revenue_Quartile
    FROM Credit_Card
) AS Revenue_Data
GROUP BY Revenue_Quartile
ORDER BY Revenue_Quartile;


-- Revenue Trend Analysis
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Revenue
FROM Credit_Card
GROUP BY Week_Start_Date
ORDER BY Week_Start_Date;

-- Previous Week Revenue (Using LAG())
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Current_Revenue,
    LAG(SUM(Total_Trans_Amt))
    OVER (
        ORDER BY Week_Start_Date
    ) AS Previous_Revenue
FROM Credit_Card
GROUP BY Week_Start_Date;


-- Revenue growth trend
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Current_Revenue,
    LAG(SUM(Total_Trans_Amt))
    OVER (
        ORDER BY Week_Start_Date
    ) AS Previous_Revenue,
    SUM(Total_Trans_Amt)
    - LAG(SUM(Total_Trans_Amt))
      OVER (
          ORDER BY Week_Start_Date
      ) AS Revenue_Change
FROM Credit_Card
GROUP BY Week_Start_Date;

-- revenue growth percentage
SELECT
    Week_Start_Date,
    SUM(Total_Trans_Amt) AS Current_Revenue,
    ROUND(
        (
            SUM(Total_Trans_Amt)
            - LAG(SUM(Total_Trans_Amt))
              OVER (ORDER BY Week_Start_Date)
        )
        * 100.0
        / LAG(SUM(Total_Trans_Amt))
          OVER (ORDER BY Week_Start_Date),
        2
    ) AS Growth_Percentage
FROM Credit_Card
GROUP BY Week_Start_Date;


-- 1. Credit Utilization Analysis
SELECT
    Client_Num,
    Credit_Limit,
    Total_Revolving_Bal,
    ROUND(
        (Total_Revolving_Bal / Credit_Limit) * 100,
        2
    ) AS Utilization_Percentage
FROM Credit_Card
ORDER BY Utilization_Percentage DESC;

-- 2. Delinquent Customer Analysis
SELECT
    Client_Num,
    Delinquent_Acc,
    Total_Trans_Amt
FROM Credit_Card
WHERE Delinquent_Acc > 0
ORDER BY Delinquent_Acc DESC;


-- 3. High-Risk Customer Identification
SELECT
    Client_Num,
    Credit_Limit,
    Total_Revolving_Bal,
    Delinquent_Acc,
    Avg_Utilization_Ratio,
    CASE
        WHEN Delinquent_Acc > 0
        OR Avg_Utilization_Ratio > 0.80
        THEN 'High Risk'

        WHEN Avg_Utilization_Ratio BETWEEN 0.50 AND 0.80
        THEN 'Medium Risk'

        ELSE 'Low Risk'
    END AS Risk_Category
FROM Credit_Card;

-- 4. Customer Lifetime Value (CLV)
SELECT
    c.Client_Num,
    c.Income,
    cc.Total_Trans_Amt,

    ROUND(
        cc.Total_Trans_Amt * 1.0,
        2
    ) AS Customer_Lifetime_Value
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
ORDER BY Customer_Lifetime_Value DESC;

-- 5. Revenue Retention Analysis
SELECT
    Card_Category,
    COUNT(*) AS Customer_Count,
    SUM(Total_Trans_Amt) AS Revenue
FROM Credit_Card
GROUP BY Card_Category
ORDER BY Revenue DESC;

-- 6. Pareto Analysis (80/20 Rule)
WITH Customer_Revenue AS
(
    SELECT
        Client_Num,
        Total_Trans_Amt
    FROM Credit_Card
),

Pareto_Data AS
(
    SELECT
        Client_Num,
        Total_Trans_Amt,

        SUM(Total_Trans_Amt)
        OVER(
            ORDER BY Total_Trans_Amt DESC
        ) AS Running_Revenue,

        SUM(Total_Trans_Amt)
        OVER() AS Total_Revenue
    FROM Customer_Revenue
)

SELECT
    Client_Num,
    Total_Trans_Amt,

    ROUND(
        Running_Revenue * 100 / Total_Revenue,
        2
    ) AS Revenue_Percentage 
FROM Pareto_Data;

-- CUSTOMER SEGMENTATION
-- 1. Champions

SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Total_Trans_Amt >= 10000
        THEN 'Champions'
    END AS Customer_Segment
FROM Credit_Card;

-- 2. Loyal Customers
SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Total_Trans_Amt BETWEEN 7000 AND 9999
        THEN 'Loyal Customers'
    END AS Customer_Segment
FROM Credit_Card;

-- 3. Potential Loyalists
SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Total_Trans_Amt BETWEEN 4000 AND 6999
        THEN 'Potential Loyalists'
    END AS Customer_Segment
FROM Credit_Card;

-- 4. At Risk Customers
SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Total_Trans_Amt BETWEEN 2000 AND 3999
        THEN 'At Risk Customers'
    END AS Customer_Segment
FROM Credit_Card;

-- 5. Lost Customers
SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Total_Trans_Amt < 2000
        THEN 'Lost Customers'
    END AS Customer_Segment
FROM Credit_Card;

-- Revenue Concentration Analysis
WITH Customer_Revenue AS
(
    SELECT
        Client_Num,
        Total_Trans_Amt
    FROM Credit_Card
),

Revenue_Concentration AS
(
    SELECT
        Client_Num,
        Total_Trans_Amt,

        SUM(Total_Trans_Amt)
        OVER(
            ORDER BY Total_Trans_Amt DESC
        ) AS Running_Revenue,

        SUM(Total_Trans_Amt)
        OVER() AS Total_Revenue
    FROM Customer_Revenue
)

SELECT
    Client_Num,
    Total_Trans_Amt,

    ROUND(
        Running_Revenue * 100 / Total_Revenue,
        2
    ) AS Revenue_Contribution_Percentage
FROM Revenue_Concentration;

-- Churn Risk Analysis
SELECT 
	c.Client_Num, 
    cc.Total_Trans_Amt, 
    cc.Total_Trans_Vol, 
    cc.Delinquent_Acc, 
    cc.Avg_Utilization_Ratio, 
    CASE
		WHEN cc.Delinquent_Acc > 0 
			AND cc.Avg_Utilization_Ratio > 0.8 
		THEN 'High Churn Risk'
        WHEN cc.Total_Trans_Amt < 3000 
        THEN 'Medium Churn Risk' 
        ELSE 'Low Churn Risk' 
	END AS Churn_Risk 
FROM Customer c 
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num;


-- Revenue at Risk Analysis
SELECT
    Client_Num,
    Total_Trans_Amt,

    CASE
        WHEN Delinquent_Acc > 0
             OR Avg_Utilization_Ratio > 0.80
        THEN Total_Trans_Amt
        ELSE 0
    END AS Revenue_At_Risk
FROM Credit_Card;

-- Top 20% Customers by Revenue
SELECT
    Client_Num,
    Total_Trans_Amt,
    NTILE(5) OVER (
        ORDER BY Total_Trans_Amt DESC
    ) AS Revenue_Group
FROM Credit_Card;

-- Total Revenue at Risk
SELECT
    SUM(
        CASE
            WHEN Delinquent_Acc > 0
                 OR Avg_Utilization_Ratio > 0.80
            THEN Total_Trans_Amt
            ELSE 0
        END
    ) AS Total_Revenue_At_Risk
FROM Credit_Card;

-- 1. Query Optimization - Before Index
EXPLAIN
SELECT c.Client_Num,
       c.Gender,
       cc.Total_Trans_Amt
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num = cc.Client_Num
WHERE c.Gender='M';

-- Create Non-Clustered Indexes
CREATE INDEX idx_gender
ON Customer(Gender);

CREATE INDEX idx_state
ON Customer(state_cd);

CREATE INDEX idx_card
ON Credit_Card(Card_Category);

CREATE INDEX idx_transaction
ON Credit_Card(Total_Trans_Amt);


-- Compare After Indexing
EXPLAIN
SELECT c.Client_Num,
       c.Gender,
       cc.Total_Trans_Amt
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num=cc.Client_Num
WHERE c.Gender='M';


-- 2. Views
-- Customer Summary View
CREATE VIEW vw_customer_summary AS
SELECT
    c.Client_Num,
    c.Customer_Age,
    c.Gender,
    c.Income,
    c.state_cd,
    cc.Card_Category,
    cc.Total_Trans_Amt
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num=cc.Client_Num;
SELECT * FROM vw_customer_summary;

-- Revenue Dashboard View
CREATE VIEW revenue_dashboard AS
SELECT
    Card_Category,
    SUM(Total_Trans_Amt) AS Total_Revenue,
    COUNT(Client_Num) AS Total_Customers
FROM Credit_Card
GROUP BY Card_Category;
SELECT * FROM vw_revenue_dashboard;

-- Monthly Sales View
DROP VIEW IF EXISTS vw_monthly_sales;

CREATE VIEW vw_monthly_sales AS
SELECT
    MONTH(Week_Start_Date) AS Sales_Month,
    YEAR(Week_Start_Date) AS Sales_Year,
    SUM(Total_Trans_Amt) AS Revenue
FROM Credit_Card
GROUP BY
    YEAR(Week_Start_Date),
    MONTH(Week_Start_Date);
    
SELECT * FROM vw_monthly_sales;
CALL GetCustomerRevenue(768805383);

-- top n 
DROP PROCEDURE IF EXISTS TopNCustomers;
SHOW PROCEDURE STATUS
WHERE Db = DATABASE();
-- Top N Customers
DELIMITER $$

CREATE PROCEDURE TopNCustomers(IN p_limit INT)
BEGIN
    SELECT
        Client_Num,
        Total_Trans_Amt
    FROM Credit_Card
    ORDER BY Total_Trans_Amt DESC
    LIMIT p_limit;
END $$

DELIMITER ;

CALL TopNCustomers(10);

-- state wise revenue
DELIMITER //
SHOW PROCEDURE STATUS
WHERE Db = 'customercreditcarddb';


CREATE PROCEDURE StateRevenue()
BEGIN

SELECT
c.state_cd,
SUM(cc.Total_Trans_Amt) AS Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num=cc.Client_Num
GROUP BY c.state_cd;

END //

DELIMITER ;
CALL StateRevenue();


-- card category performance
DELIMITER //

CREATE PROCEDURE CardPerformance()
BEGIN

SELECT
Card_Category,
COUNT(*) Customers,
SUM(Total_Trans_Amt) Revenue
FROM Credit_Card
GROUP BY Card_Category;

END //

DELIMITER ;
CALL CardPerformance();


-- 4. User Defined Functions
-- Cashback Function
DELIMITER //
CREATE FUNCTION CalculateCashback(amount DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
RETURN amount*0.02;
END //
DELIMITER ;

SELECT
Client_Num,
Total_Trans_Amt,
CalculateCashback(Total_Trans_Amt) Cashback
FROM Credit_Card;


-- risk score
DELIMITER //

CREATE FUNCTION CustomerRisk(utilization DECIMAL(5,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
RETURN
CASE
WHEN utilization>=0.80 THEN 'High'
WHEN utilization>=0.50 THEN 'Medium'
ELSE 'Low'
END;
END //

DELIMITER ;

SELECT
Client_Num,
Avg_Utilization_Ratio,
CustomerRisk(Avg_Utilization_Ratio) Risk
FROM Credit_Card;

-- profir margin function
DELIMITER //

CREATE FUNCTION ProfitMargin(revenue DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
RETURN revenue*0.25;
END //
DELIMITER ;

SELECT
Client_Num,
Total_Trans_Amt,
ProfitMargin(Total_Trans_Amt) Profit
FROM Credit_Card;


-- 5. Transactions
-- COMMIT 
START TRANSACTION;

UPDATE Credit_Card
SET Total_Trans_Amt=Total_Trans_Amt+100
WHERE Client_Num=768805383;

COMMIT;

-- roll backSTART TRANSACTION;
UPDATE Credit_Card
SET Total_Trans_Amt=0
WHERE Client_Num=768805383;
ROLLBACK;


-- Error Handling
DELIMITER //

CREATE PROCEDURE UpdateRevenue()
BEGIN
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
ROLLBACK;
SELECT 'Transaction Failed';
END;
START TRANSACTION;
UPDATE Credit_Card
SET Total_Trans_Amt=Total_Trans_Amt+500;
COMMIT;
END //

DELIMITER ;
CALL UpdateRevenue();

-------------------------------------------------------------------------------
-- 1. Multiple CTEs
-- Revenue Contribution by Customer Segment
WITH CustomerRevenue AS
(
    SELECT
        c.Client_Num,
        c.Gender,
        cc.Card_Category,
        cc.Total_Trans_Amt
    FROM Customer c
    JOIN Credit_Card cc
    ON c.Client_Num = cc.Client_Num
),

CustomerSegment AS
(
    SELECT *,
    CASE
        WHEN Total_Trans_Amt >= 10000 THEN 'Champions'
        WHEN Total_Trans_Amt >= 7000 THEN 'Loyal Customers'
        WHEN Total_Trans_Amt >= 4000 THEN 'Potential Loyalists'
        ELSE 'At Risk Customers'
    END AS Customer_Segment
    FROM CustomerRevenue
),

RevenueSummary AS
(
    SELECT
        Customer_Segment,
        SUM(Total_Trans_Amt) AS Revenue,
        COUNT(Client_Num) AS Customers
    FROM CustomerSegment
    GROUP BY Customer_Segment
)

SELECT *
FROM RevenueSummary
ORDER BY Revenue DESC;


-- 2. Multiple CTE with Ranking
WITH Revenue AS
(
    SELECT
        c.state_cd,
        SUM(cc.Total_Trans_Amt) Revenue
    FROM Customer c
    JOIN Credit_Card cc
    ON c.Client_Num=cc.Client_Num
    GROUP BY c.state_cd
),

Ranking AS
(
    SELECT *,
           RANK() OVER(ORDER BY Revenue DESC) StateRank
    FROM Revenue
)

SELECT *
FROM Ranking;

-- 3. Recursive Query
-- Numbers 1–12 (Months)

WITH RECURSIVE MonthSeries AS
(
    SELECT 1 AS MonthNo

    UNION ALL

    SELECT MonthNo+1
    FROM MonthSeries
    WHERE MonthNo<12
)

SELECT *
FROM MonthSeries;

-- Recursive Revenue Growth Example
WITH RECURSIVE RevenueLevels AS
(
    SELECT
    1 LevelNo,
    1000 Revenue

    UNION ALL

    SELECT
    LevelNo+1,
    Revenue+1000

    FROM RevenueLevels

    WHERE LevelNo<10
)

SELECT *
FROM RevenueLevels;

-- 4. Window Functions
-- Running Revenue
SELECT
Week_Start_Date,
SUM(Total_Trans_Amt) Revenue,

SUM(SUM(Total_Trans_Amt))
OVER(
ORDER BY Week_Start_Date
) RunningRevenue

FROM Credit_Card

GROUP BY Week_Start_Date;


-- Moving Average
SELECT
Week_Start_Date,

SUM(Total_Trans_Amt) Revenue,

AVG(SUM(Total_Trans_Amt))
OVER(
ORDER BY Week_Start_Date
ROWS BETWEEN 2 PRECEDING
AND CURRENT ROW
) MovingAverage

FROM Credit_Card

GROUP BY Week_Start_Date;


-- Rank Customers
SELECT
Client_Num,
Total_Trans_Amt,
RANK()
OVER(
ORDER BY Total_Trans_Amt DESC
) CustomerRank

FROM Credit_Card;

-- Dense Rank
SELECT
Client_Num,
Total_Trans_Amt,
DENSE_RANK()
OVER(
ORDER BY Total_Trans_Amt DESC
) DenseRank

FROM Credit_Card;

-- Row Number
SELECT
Client_Num,
Total_Trans_Amt,
ROW_NUMBER()
OVER(
ORDER BY Total_Trans_Amt DESC
) RowNo

FROM Credit_Card;


-- Lag
SELECT

Week_Start_Date,

SUM(Total_Trans_Amt) Revenue,

LAG(SUM(Total_Trans_Amt))
OVER(
ORDER BY Week_Start_Date
) PreviousRevenue

FROM Credit_Card

GROUP BY Week_Start_Date;


-- Lead
SELECT

Week_Start_Date,

SUM(Total_Trans_Amt) Revenue,

LEAD(SUM(Total_Trans_Amt))
OVER(
ORDER BY Week_Start_Date
) NextRevenue

FROM Credit_Card

GROUP BY Week_Start_Date;


-- 5. Dynamic SQL
-- Search by Card Category
SET @category='Blue';

SET @sql=
CONCAT(
'SELECT *
FROM Credit_Card
WHERE Card_Category="',
@category,
'"'
);

PREPARE stmt FROM @sql;

EXECUTE stmt;

DEALLOCATE PREPARE stmt;

-- Dynamic State Revenue
SET @state='TX';

SET @query=
CONCAT(
'SELECT
c.state_cd,
SUM(cc.Total_Trans_Amt) Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num=cc.Client_Num
WHERE c.state_cd="',
@state,
'"
GROUP BY c.state_cd'
);
PREPARE stmt FROM @query;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;


-- 6. Advanced Business Insights
-- Top 10 Customers Using Window Function
SELECT *
FROM
(
SELECT

Client_Num,

Total_Trans_Amt,

ROW_NUMBER()
OVER(
ORDER BY Total_Trans_Amt DESC
) rn

FROM Credit_Card

)t

WHERE rn<=10;


-- Revenue Contribution %
SELECT

Client_Num,

Total_Trans_Amt,

ROUND(
100*Total_Trans_Amt/
SUM(Total_Trans_Amt)
OVER(),2
) RevenuePercent

FROM Credit_Card;

-- Top Revenue States
WITH Revenue AS
(
SELECT
c.state_cd,
SUM(cc.Total_Trans_Amt) Revenue
FROM Customer c
JOIN Credit_Card cc
ON c.Client_Num=cc.Client_Num
GROUP BY c.state_cd
)
SELECT *
FROM Revenue
ORDER BY Revenue DESC
LIMIT 10;