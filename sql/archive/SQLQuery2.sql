SELECT *
INTO Customers_Clean
FROM Customers;
--تحقق:
SELECT COUNT(*)
FROM Customers_Clean;


SELECT *
INTO Products_Clean
FROM Products;

SELECT COUNT(*)
FROM Products_Clean;

SELECT *
INTO Orders_Clean
FROM Orders;

SELECT *  
from Orders_Clean

SELECT *
INTO OrderDetails_Clean
FROM OrderDetails;

SELECT *  
from OrderDetails_Clean

SELECT TOP 5 *
FROM Customers_Clean;

SELECT TOP 5 *
FROM Products_Clean;

SELECT TOP 5 *
FROM Orders_Clean;

SELECT TOP 5 *
FROM OrderDetails_Clean;


SELECT
    'Customers' AS TableName,
    COUNT(*) AS RowCount
FROM Customers_Clean

UNION ALL

SELECT
    'Products' AS TableName,
    COUNT(*) AS RowCount
FROM Products_Clean

UNION ALL

SELECT
    'Orders' AS TableName,
    COUNT(*) AS RowCount
FROM Orders_Clean

UNION ALL

SELECT
    'OrderDetails' AS TableName,
    COUNT(*) AS RowCount
FROM OrderDetails_Clean;


SELECT 'Customers', COUNT(*)
FROM Customers_Clean

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products_Clean

UNION ALL

SELECT 'Orders', COUNT(*)
FROM Orders_Clean

UNION ALL

SELECT 'OrderDetails', COUNT(*)
FROM OrderDetails_Clean;

SELECT
    CustomerID,
    COUNT(*) DuplicateCount
FROM Customers_Clean
GROUP BY CustomerID
HAVING COUNT(*) > 1;


INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Customers_Clean',
    'Duplicate',
    'Duplicated CustomerID detected'
);



SELECT COUNT(*) FROM Customers_Clean;
SELECT COUNT(*) FROM Products_Clean;
SELECT COUNT(*) FROM Orders_Clean;
SELECT COUNT(*) FROM OrderDetails_Clean;


WITH Dup AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (
                PARTITION BY CustomerID
                ORDER BY CustomerID
           ) rn
    FROM Customers_Clean
)
SELECT *
FROM Dup
WHERE rn > 1;


WITH Dup AS
(
    SELECT *,
           ROW_NUMBER() OVER
           (
                PARTITION BY CustomerID
                ORDER BY CustomerID
           ) rn
    FROM Customers_Clean
)



SELECT DISTINCT
       CustomerID,
       CustomerName,
       City,
       Segment
INTO DimCustomer
FROM Customers_Clean;

SELECT TOP 10 *
FROM Customers_Clean;


SELECT COUNT(*)
FROM DimCustomer;


SELECT DISTINCT
       ProductID,
       ProductName,
       Category
INTO DimProduct
FROM Products_Clean;


SELECT TOP 10 *
FROM DimProduct;


CREATE TABLE DimDate
(
    DateValue DATE,
    YearNumber INT,
    QuarterNumber INT,
    MonthNumber INT,
    MonthName VARCHAR(20)
);


INSERT INTO DimDate
(
    DateValue,
    YearNumber,
    QuarterNumber,
    MonthNumber,
    MonthName
)
SELECT DISTINCT
       OrderDate,
       YEAR(OrderDate),
       DATEPART(QUARTER, OrderDate),
       MONTH(OrderDate),
       DATENAME(MONTH, OrderDate)
FROM Orders_Clean;




DELETE
FROM Dup
WHERE rn > 1;



SELECT
    CustomerID,
    COUNT(*)
FROM Customers_Clean
GROUP BY CustomerID
HAVING COUNT(*) > 1;


SELECT *
FROM Customers_Clean
WHERE CustomerName IS NULL;


INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Customers_Clean',
    'NULL',
    'CustomerName contains NULL values'
);

UPDATE Customers_Clean
SET CustomerName = 'Unknown Customer'
WHERE CustomerName IS NULL;


SELECT *
FROM Customers_Clean
WHERE CustomerName IS NULL;


SELECT DISTINCT City
FROM Customers_Clean;


UPDATE Customers_Clean
SET City = 'Riyadh'
WHERE City = 'Ryadh';

SELECT *
FROM Products_Clean
WHERE Category IS NULL;


INSERT INTO DataQualityIssues
(
    TableName,
    IssueType,
    IssueDetails
)
VALUES
(
    'Products_Clean',
    'NULL',
    'Missing Product Category'
);


SELECT *
FROM Products_Clean
WHERE Category IS NULL;

SELECT *
FROM Orders_Clean
WHERE OrderDate IS NULL;






