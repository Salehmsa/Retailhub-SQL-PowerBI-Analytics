/* =====================================================================
   RetailHub | 02 - Data quality profiling (read-only on raw tables)
   Output : dbo.DataQualityIssues (one row per issue found)
   ===================================================================== */
USE RetailHub;
GO
DROP TABLE IF EXISTS dbo.DataQualityIssues;
CREATE TABLE dbo.DataQualityIssues
(
    IssueID      INT IDENTITY(1,1) PRIMARY KEY,
    TableName    VARCHAR(50),
    ColumnName   VARCHAR(50),
    IssueType    VARCHAR(50),
    AffectedRows INT,
    Severity     VARCHAR(20),
    IssueDetails VARCHAR(500),
    Treatment    VARCHAR(200),
    DetectDate   DATETIME DEFAULT GETDATE()
);

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Customers', 'CustomerID', 'Duplicate', COUNT(*), 'Medium', 'CustomerID repeated in the source file', 'Keep one row per CustomerID'
FROM (SELECT CustomerID FROM dbo.Customers GROUP BY CustomerID HAVING COUNT(*) > 1) x
HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Customers', 'CustomerName', 'Missing Value', COUNT(*), 'Low', 'CustomerName is NULL', 'Replace with Unknown Customer or Unknown'
FROM dbo.Customers WHERE CustomerName IS NULL HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Customers', 'City', 'Inconsistent Value', COUNT(*), 'Low', 'City spelled Ryadh instead of Riyadh', 'Standardize to Riyadh'
FROM dbo.Customers WHERE City = 'Ryadh' HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Products', 'Category', 'Missing Value', COUNT(*), 'Low', 'Category is NULL', 'Replace with Unknown Customer or Unknown'
FROM dbo.Products WHERE Category IS NULL HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Orders', 'OrderDate', 'Missing Value', COUNT(*), 'High', 'OrderDate is NULL (cannot be placed on the calendar)', 'Replace with fallback date 2025-01-01 (documented assumption)'
FROM dbo.Orders WHERE OrderDate IS NULL HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'Orders', 'CustomerID', 'Referential Integrity', COUNT(*), 'Medium', 'CustomerID not found in Customers (e.g. C9999)', 'Map to UNKNOWN customer in FactSales and DimCustomer'
FROM dbo.Orders o WHERE NOT EXISTS (SELECT 1 FROM dbo.Customers c WHERE c.CustomerID = o.CustomerID) HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'OrderDetails', 'UnitPrice', 'Negative Value', COUNT(*), 'High', 'UnitPrice <= 0', 'Replace with absolute value (logged in FactSales_Corrections)'
FROM dbo.OrderDetails WHERE UnitPrice <= 0 HAVING COUNT(*) > 0;

INSERT INTO dbo.DataQualityIssues (TableName, ColumnName, IssueType, AffectedRows, Severity, IssueDetails, Treatment)
SELECT 'OrderDetails', 'Qty', 'Outlier', COUNT(*), 'High', 'Qty > 100 (normal range is 1-7); one line alone is ~17% of total revenue', 'Replace with median quantity 4 (logged in FactSales_Corrections)'
FROM dbo.OrderDetails WHERE Qty > 100 HAVING COUNT(*) > 0;

SELECT * FROM dbo.DataQualityIssues ORDER BY IssueID;
