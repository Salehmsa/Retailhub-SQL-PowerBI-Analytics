/* =====================================================================
   RetailHub | 04 - Validate the clean tables (run after script 03)
   Expected values come from the dashboard tables you already approved.
   ===================================================================== */
USE RetailHub;
GO
SELECT 'DimCustomer rows = 201 (200 + UNKNOWN)' AS CheckName, IIF(COUNT(*) = 201, 'PASS', 'FAIL') AS Result, CAST(COUNT(*) AS VARCHAR(30)) AS Actual FROM dbo.DimCustomer
UNION ALL SELECT 'DimProduct rows = 50',          IIF(COUNT(*) = 50,   'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM dbo.DimProduct
UNION ALL SELECT 'FactSales rows = 1968',         IIF(COUNT(*) = 1968, 'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Distinct orders = 1000',        IIF(COUNT(DISTINCT OrderID) = 1000, 'PASS', 'FAIL'), CAST(COUNT(DISTINCT OrderID) AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Max Qty = 7',                   IIF(MAX(Qty) = 7, 'PASS', 'FAIL'), CAST(MAX(Qty) AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Min UnitPrice > 0',             IIF(MIN(UnitPrice) > 0, 'PASS', 'FAIL'), CAST(MIN(UnitPrice) AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Total revenue ~ 19,122,241.50', IIF(ABS(SUM(Revenue) - 19122241.50) < 1, 'PASS', 'FAIL'), CAST(SUM(Revenue) AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Total profit ~ 5,779,800.13',   IIF(ABS(SUM(Profit)  - 5779800.13)  < 1, 'PASS', 'FAIL'), CAST(SUM(Profit)  AS VARCHAR(30)) FROM dbo.FactSales
UNION ALL SELECT 'Corrected lines = 5',           IIF(COUNT(*) = 5, 'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM dbo.FactSales_Corrections
UNION ALL SELECT 'No duplicate CustomerID',       IIF(COUNT(*) = 0, 'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM (SELECT CustomerID FROM dbo.DimCustomer GROUP BY CustomerID HAVING COUNT(*) > 1) d
UNION ALL SELECT 'No orphan CustomerID in fact',  IIF(COUNT(*) = 0, 'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimCustomer c WHERE c.CustomerID = f.CustomerID)
UNION ALL SELECT 'No orphan ProductID in fact',   IIF(COUNT(*) = 0, 'PASS', 'FAIL'), CAST(COUNT(*) AS VARCHAR(30)) FROM dbo.FactSales f WHERE NOT EXISTS (SELECT 1 FROM dbo.DimProduct p WHERE p.ProductID = f.ProductID);

SELECT * FROM dbo.FactSales_Corrections;
