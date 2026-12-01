/* =====================================================================
   RetailHub | 03 - Clean data and build the star schema used by Power BI
   Output : dbo.DimCustomer, dbo.DimProduct, dbo.FactSales, dbo.FactSales_Corrections
   Method : values are CORRECTED (not deleted) so order and line counts are kept.
   Backup : the first run copies the current tables to *_backup.
   Run 04_validation.sql afterwards, then Refresh in Power BI.
   ===================================================================== */
USE RetailHub;
GO
-- Safety copies of the tables Power BI reads today (created once)
IF OBJECT_ID('dbo.FactSales_backup')   IS NULL AND OBJECT_ID('dbo.FactSales')   IS NOT NULL SELECT * INTO dbo.FactSales_backup   FROM dbo.FactSales;
IF OBJECT_ID('dbo.DimCustomer_backup') IS NULL AND OBJECT_ID('dbo.DimCustomer') IS NOT NULL SELECT * INTO dbo.DimCustomer_backup FROM dbo.DimCustomer;
IF OBJECT_ID('dbo.DimProduct_backup')  IS NULL AND OBJECT_ID('dbo.DimProduct')  IS NOT NULL SELECT * INTO dbo.DimProduct_backup  FROM dbo.DimProduct;

DROP TABLE IF EXISTS dbo.FactSales, dbo.FactSales_Corrections, dbo.DimCustomer, dbo.DimProduct;

/* ---------- Cleaning rules (change here if the business decides otherwise) ---------- */
DECLARE @FallbackDate DATE = '2025-01-01';   -- used when OrderDate is NULL (documented weak assumption)
DECLARE @MedianQty    INT  = (SELECT DISTINCT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Qty) OVER ()
                              FROM dbo.OrderDetails WHERE Qty BETWEEN 1 AND 100);   -- = 4

/* ---------- DimCustomer: dedupe, standardize, add UNKNOWN member ---------- */
;WITH ranked AS
(
    SELECT CustomerID, CustomerName, City, Segment,
           ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY (SELECT NULL)) AS rn
    FROM dbo.Customers
)
SELECT CustomerID,
       ISNULL(NULLIF(LTRIM(RTRIM(CustomerName)), ''), 'Unknown Customer')  AS CustomerName,
       CASE WHEN LTRIM(RTRIM(City)) = 'Ryadh' THEN 'Riyadh'
            ELSE ISNULL(NULLIF(LTRIM(RTRIM(City)), ''), 'Unknown') END     AS City,
       ISNULL(NULLIF(LTRIM(RTRIM(Segment)), ''), 'Unknown')                AS Segment
INTO dbo.DimCustomer
FROM ranked WHERE rn = 1;

INSERT INTO dbo.DimCustomer (CustomerID, CustomerName, City, Segment)
VALUES ('UNKNOWN', 'Unknown Customer', 'Unknown', 'Unknown');

/* ---------- DimProduct ---------- */
SELECT ProductID, ProductName, ISNULL(NULLIF(LTRIM(RTRIM(Category)), ''), 'Unknown') AS Category
INTO dbo.DimProduct
FROM dbo.Products;

/* ---------- Audit trail: every corrected line, raw vs fixed ---------- */
SELECT d.OrderID, d.ProductID,
       d.Qty AS RawQty,                 CASE WHEN d.Qty > 100 THEN @MedianQty ELSE d.Qty END AS FixedQty,
       d.UnitPrice AS RawUnitPrice,     CASE WHEN d.UnitPrice <= 0 THEN ABS(d.UnitPrice) ELSE d.UnitPrice END AS FixedUnitPrice,
       CAST(o.OrderDate AS DATE) AS RawOrderDate, ISNULL(CAST(o.OrderDate AS DATE), @FallbackDate) AS FixedOrderDate,
       CASE WHEN d.Qty > 100 THEN 'Qty outlier replaced by median'
            WHEN d.UnitPrice <= 0 THEN 'Negative price replaced by absolute value'
            WHEN o.OrderDate IS NULL THEN 'Missing date replaced by fallback date' END AS Correction
INTO dbo.FactSales_Corrections
FROM dbo.OrderDetails d
JOIN dbo.Orders o ON o.OrderID = d.OrderID
WHERE d.Qty > 100 OR d.UnitPrice <= 0 OR o.OrderDate IS NULL;

/* ---------- FactSales: one row per order line, corrected values ---------- */
;WITH fixed AS
(
    SELECT d.OrderID,
           CASE WHEN dc.CustomerID IS NULL THEN 'UNKNOWN' ELSE o.CustomerID END AS CustomerID,
           d.ProductID,
           ISNULL(CAST(o.OrderDate AS DATE), @FallbackDate)                      AS OrderDate,
           CASE WHEN d.Qty > 100 THEN @MedianQty ELSE d.Qty END                  AS Qty,
           CASE WHEN d.UnitPrice <= 0 THEN ABS(d.UnitPrice) ELSE d.UnitPrice END AS UnitPrice,
           d.UnitCost
    FROM dbo.OrderDetails d
    JOIN dbo.Orders o          ON o.OrderID = d.OrderID
    LEFT JOIN dbo.DimCustomer dc ON dc.CustomerID = o.CustomerID
)
SELECT OrderID, CustomerID, ProductID, OrderDate, Qty, UnitPrice, UnitCost,
       CAST(Qty * UnitPrice AS DECIMAL(18,2))               AS Revenue,
       CAST(Qty * UnitCost  AS DECIMAL(18,2))               AS TotalCost,
       CAST(Qty * (UnitPrice - UnitCost) AS DECIMAL(18,2))  AS Profit
INTO dbo.FactSales
FROM fixed;

CREATE UNIQUE INDEX UX_DimCustomer ON dbo.DimCustomer (CustomerID);
CREATE UNIQUE INDEX UX_DimProduct  ON dbo.DimProduct  (ProductID);
CREATE INDEX IX_FactSales_Date     ON dbo.FactSales (OrderDate);
