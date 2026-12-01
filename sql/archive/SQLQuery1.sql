CREATE DATABASE RetailHub;
GO
USE RetailHub;
GO


CREATE TABLE Customers
(
    CustomerID      VARCHAR(20),
    CustomerName    VARCHAR(100),
    City            VARCHAR(50),
    Segment         VARCHAR(50)
);


CREATE TABLE Products
(
    ProductID       VARCHAR(20),
    ProductName     VARCHAR(100),
    Category        VARCHAR(100)
);


CREATE TABLE Orders
(
    OrderID         VARCHAR(20),
    CustomerID      VARCHAR(20),
    OrderDate       DATE
);

CREATE TABLE OrderDetails
(
    OrderID         VARCHAR(20),
    ProductID       VARCHAR(20),
    Qty             INT,
    UnitPrice       DECIMAL(18,2),
    UnitCost        DECIMAL(18,2)
);


BULK INSERT Customers
FROM 'C:\Import\Customers.csv'
WITH
(
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    CODEPAGE = '65001'
);


SELECT @@SERVERNAME;

SELECT DB_NAME();

BULK INSERT Customers
FROM 'C:\Projects\RetailHub\Customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);


BULK INSERT Customers
FROM 'C:\Projects\RetailHub\Customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT Products
FROM 'C:\Projects\RetailHub\Products.csv'
WITH
(
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);


BULK INSERT Orders
FROM 'C:\Projects\RetailHub\Orders.csv'
WITH
(
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);

BULK INSERT OrderDetails
FROM 'C:\Projects\RetailHub\OrderDetails.csv'
WITH
(
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n'
);


SELECT COUNT(*) FROM Customers;
SELECT COUNT(*) FROM Products;
SELECT COUNT(*) FROM Orders;
SELECT COUNT(*) FROM OrderDetails;


SELECT COUNT(*) AS TotalCustomers
FROM Customers;
SELECT COUNT(*) AS TotalProducts
FROM Products;
SELECT COUNT(*) AS TotalOrders
FROM Orders;
SELECT COUNT(*) AS TotalOrderLines
FROM OrderDetails;

SELECT
    COUNT(*) AS MissingCustomerName
FROM Customers
WHERE CustomerName IS NULL;


SELECT
    COUNT(*) AS MissingCategory
FROM Products
WHERE Category IS NULL;


SELECT
    COUNT(*) AS MissingOrderDate
FROM Orders
WHERE OrderDate IS NULL;


SELECT
    CustomerID,
    COUNT(*) AS DuplicateCount
FROM Customers
GROUP BY CustomerID
HAVING COUNT(*) > 1;

SELECT
      o.*
FROM Orders o
LEFT JOIN Customers c
       ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL;

SELECT
      o.*
FROM Orders o
LEFT JOIN Customers c
       ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL;



SELECT *
FROM OrderDetails
WHERE Qty > 100;

SELECT *
FROM OrderDetails
WHERE UnitPrice < 0;


CREATE TABLE DataQualityIssues
(
    IssueID         INT IDENTITY(1,1),
    TableName       VARCHAR(50),
    IssueType       VARCHAR(50),
    IssueDetails    VARCHAR(500),
    DetectDate      DATETIME DEFAULT GETDATE()
);


INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Customers',
    'Duplicate',
    'CustomerID duplicated'
);

INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Customers',
    'Missing Value',
    'CustomerName contains NULL values'
);

INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Orders',
    'Referential Integrity',
    'CustomerID C9999 not found in Customers table'
);


SELECT *
FROM DataQualityIssues;


CREATE TABLE DataQualityIssues
(
    IssueID INT IDENTITY(1,1),

    TableName VARCHAR(50),

    ColumnName VARCHAR(50),

    IssueType VARCHAR(50),

    AffectedRows INT,

    Severity VARCHAR(20),

    IssueDetails VARCHAR(500),

    DetectDate DATETIME DEFAULT GETDATE()
);






SELECT *
FROM DataQualityIssues;


INSERT INTO DataQualityIssues
(
    TableName,
    ColumnName,
    IssueType,
    AffectedRows,
    Severity,
    IssueDetails
)
VALUES
(
    'OrderDetails',
    'UnitPrice',
    'Negative Values',
    1,
    'High',
    'UnitPrice contains negative amount'
);