/* =====================================================================
   RetailHub | 04b - Inspect the CURRENT dbo.Dim*/FactSales tables (read-only)
   Purpose : find out how the existing cleaning treated the known issues.
   Safe to run: it only SELECTs from tables that already exist.
   ===================================================================== */
USE RetailHub;
GO
SELECT 'DimCustomer rows'            AS Metric, CAST(COUNT(*) AS VARCHAR(50)) AS Value FROM dbo.DimCustomer
UNION ALL SELECT 'DimCustomer distinct IDs',    CAST(COUNT(DISTINCT CustomerID) AS VARCHAR(50)) FROM dbo.DimCustomer
UNION ALL SELECT 'DimCustomer City=Ryadh',      CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.DimCustomer WHERE City = 'Ryadh'
UNION ALL SELECT 'DimCustomer City=Unknown',    CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.DimCustomer WHERE City = 'Unknown'
UNION ALL SELECT 'DimCustomer NULL names',      CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.DimCustomer WHERE CustomerName IS NULL
UNION ALL SELECT 'DimProduct rows',             CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.DimProduct
UNION ALL SELECT 'DimProduct NULL category',    CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.DimProduct WHERE Category IS NULL
UNION ALL SELECT 'FactSales rows',              CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales distinct orders',   CAST(COUNT(DISTINCT OrderID) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales max Qty',           CAST(MAX(Qty) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales min UnitPrice',     CAST(MIN(UnitPrice) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales NULL OrderDate',    CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.FactSales WHERE OrderDate IS NULL
UNION ALL SELECT 'FactSales total revenue',     CAST(CAST(SUM(Revenue) AS DECIMAL(18,2)) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales total profit',      CAST(CAST(SUM(Profit) AS DECIMAL(18,2)) AS VARCHAR(50)) FROM dbo.FactSales
UNION ALL SELECT 'FactSales orphan customers',  CAST(COUNT(*) AS VARCHAR(50)) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCustomer c WHERE c.CustomerID = f.CustomerID);
