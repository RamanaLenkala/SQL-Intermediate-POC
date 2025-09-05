CREATE DATABASE POC1;

-- To change database

USE POC1;
GO

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerName VARCHAR(100),
    City VARCHAR(50),
    CreatedDate DATE
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    OrderAmount DECIMAL(10,2),
    OrderDate DATE
);

--Insert sample data:

INSERT INTO Customers (CustomerName, City, CreatedDate)
VALUES
('Ramana', 'Karimnagar', '2025-08-29'),
('Rakesh', 'Hyderabad', '2025-08-28'),
('sravanthi', 'vijyawada', '2025-08-30');

INSERT INTO Orders (CustomerID, OrderAmount, OrderDate)
VALUES
(1, 1000, '2025-08-30'),
(2, 1500, '2025-08-29'),
(3, 1200, '2025-08-31');

---Advanced Filtering

SELECT * FROM Customers
WHERE City IN ('Karimnagar', 'Hyderabad')
AND CreatedDate BETWEEN '2025-08-29' AND '2025-08-30'
AND CustomerName LIKE 'R%';

--Case Statements

SELECT CustomerName, City,
CASE 
    WHEN City = 'Karimnagar' THEN 'North Zone'
    WHEN City = 'Hyderabad' THEN 'West Zone'
    ELSE 'Other Zone'
END AS Zone
FROM Customers;

---Advanced Joins

-- INNER JOIN
SELECT c.CustomerName, o.OrderAmount
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID;

-- LEFT JOIN
SELECT c.CustomerName, o.OrderAmount
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID;

-- CROSS JOIN
SELECT c.CustomerName, o.OrderID
FROM Customers c
CROSS JOIN Orders o;

--Set Operations

SELECT City FROM Customers
UNION
SELECT City FROM Customers WHERE City = 'Karimnagar';

SELECT City FROM Customers
INTERSECT
SELECT City FROM Customers WHERE City = 'Karimnagar';

SELECT City FROM Customers
EXCEPT
SELECT City FROM Customers WHERE City = 'Karimnagar';

---Window Functions

SELECT CustomerID, OrderAmount,
RANK() OVER (ORDER BY OrderAmount DESC) AS RankValue,
ROW_NUMBER() OVER (ORDER BY OrderDate) AS RowNum,
SUM(OrderAmount) OVER (PARTITION BY CustomerID) AS TotalPerCustomer
FROM Orders;

--Grouping Enhancements

SELECT City, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY ROLLUP(City);

SELECT City, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY CUBE(City);

SELECT City, CreatedDate, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY GROUPING SETS ((City), (CreatedDate));

--Batch Insert

INSERT INTO Customers (CustomerName, City, CreatedDate)
SELECT 'Raj', 'Banglore', '2025-09-01'
UNION ALL
SELECT 'Anil', 'Hyderabad', '2025-09-01';

--Merge Statement (Upsert)

MERGE Customers AS target
USING (SELECT 'Ramana' AS CustomerName, 'Karimnagar' AS City, '2025-08-29' AS CreatedDate) AS source
ON target.CustomerName = source.CustomerName
WHEN MATCHED THEN
    UPDATE SET City = source.City
WHEN NOT MATCHED THEN
    INSERT (CustomerName, City, CreatedDate)
    VALUES (source.CustomerName, source.City, source.CreatedDate);

---Indexing Basics

CREATE INDEX idx_city ON Customers(City);

--Query Execution Plans

SET SHOWPLAN_TEXT ON;
SELECT * FROM Customers;
SET SHOWPLAN_TEXT OFF;

--Stored Procedure

CREATE PROCEDURE GetCustomerOrders @CustomerID INT
AS
BEGIN
    SELECT * FROM Orders WHERE CustomerID = @CustomerID;
END;

EXEC GetCustomerOrders 1;

---User-Defined Function

CREATE FUNCTION GetTotalOrders(@CustomerID INT)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Total DECIMAL(10,2);
    SELECT @Total = SUM(OrderAmount) FROM Orders WHERE CustomerID = @CustomerID;
    RETURN ISNULL(@Total, 0);
END;

SELECT dbo.GetTotalOrders(1);

--Isolation Levels & Locking

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
BEGIN TRANSACTION;
SELECT * FROM Orders;
COMMIT;

--Views & Materialized Views

-- Regular View

CREATE VIEW vw_Customers AS
SELECT CustomerName, City FROM Customers;

-- Indexed View (Materialized View)

CREATE VIEW vw_SalesSummary WITH SCHEMABINDING AS
SELECT CustomerID, COUNT_BIG(*) AS OrderCount
FROM dbo.Orders
GROUP BY CustomerID;
GO
CREATE UNIQUE CLUSTERED INDEX idx_vw_SalesSummary ON vw_SalesSummary(CustomerID);

--Error Handling

BEGIN TRY
    INSERT INTO Customers (CustomerName, City) VALUES (NULL, 'Karimnagar');
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

--Transactions

BEGIN TRANSACTION;
UPDATE Customers SET City = 'Hyderabad' WHERE CustomerID = 1;
ROLLBACK;  

--Triggers

CREATE TRIGGER trg_AfterInsert
ON Customers
AFTER INSERT
AS
BEGIN
    PRINT 'New Customer Added!';
END;
