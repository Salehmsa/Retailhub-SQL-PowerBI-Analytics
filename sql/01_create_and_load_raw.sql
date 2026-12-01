/* =====================================================================
   RetailHub | 01 - Create database and load RAW data
   Source : CSV files (synthetic data with deliberate quality issues)
   Output : dbo.Customers, dbo.Products, dbo.Orders, dbo.OrderDetails (raw, untouched)
   Note   : set @DataPath to the folder that holds the CSV files.
   ===================================================================== */
IF DB_ID('RetailHub') IS NULL CREATE DATABASE RetailHub;
GO
USE RetailHub;
GO

DROP TABLE IF EXISTS dbo.OrderDetails, dbo.Orders, dbo.Products, dbo.Customers;

CREATE TABLE dbo.Customers    (CustomerID VARCHAR(20), CustomerName VARCHAR(100), City VARCHAR(50), Segment VARCHAR(50));
CREATE TABLE dbo.Products     (ProductID VARCHAR(20), ProductName VARCHAR(100), Category VARCHAR(100));
CREATE TABLE dbo.Orders       (OrderID VARCHAR(20), CustomerID VARCHAR(20), OrderDate DATETIME2 NULL);
CREATE TABLE dbo.OrderDetails (OrderID VARCHAR(20), ProductID VARCHAR(20), Qty INT, UnitPrice DECIMAL(18,2), UnitCost DECIMAL(18,2));
GO

DECLARE @DataPath NVARCHAR(260) = N'C:\Projects\RetailHub\data\';
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += N'BULK INSERT dbo.' + t + N' FROM ''' + @DataPath + t + N'.csv'' WITH (FORMAT = ''CSV'', FIRSTROW = 2, CODEPAGE = ''65001'', KEEPNULLS);' + CHAR(10)
FROM (VALUES (N'Customers'), (N'Products'), (N'Orders'), (N'OrderDetails')) v(t);
EXEC sp_executesql @sql;

SELECT 'Customers' AS TableName, COUNT(*) AS Rows FROM dbo.Customers UNION ALL
SELECT 'Products',     COUNT(*) FROM dbo.Products     UNION ALL
SELECT 'Orders',       COUNT(*) FROM dbo.Orders       UNION ALL
SELECT 'OrderDetails', COUNT(*) FROM dbo.OrderDetails;
-- Expected: Customers 202, Products 50, Orders 1000, OrderDetails 1968
