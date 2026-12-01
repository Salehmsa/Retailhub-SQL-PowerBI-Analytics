-- RetailHub | 05 - Show which raw values were corrected in dbo.FactSales (read-only)
USE RetailHub;
GO
-- Result 1: every order line whose value differs between the raw tables and FactSales
SELECT d.OrderID, d.ProductID,
       d.Qty AS raw_qty,           f.Qty AS fact_qty,
       d.UnitPrice AS raw_price,   f.UnitPrice AS fact_price,
       d.UnitCost AS raw_cost,     f.UnitCost AS fact_cost,
       o.OrderDate AS raw_date,    f.OrderDate AS fact_date,
       f.Revenue AS fact_revenue
FROM dbo.OrderDetails d
JOIN dbo.Orders o     ON o.OrderID = d.OrderID
JOIN dbo.FactSales f  ON f.OrderID = d.OrderID AND f.ProductID = d.ProductID
WHERE d.Qty <> f.Qty
   OR d.UnitPrice <> f.UnitPrice
   OR d.UnitCost <> f.UnitCost
   OR ISNULL(CAST(o.OrderDate AS DATE), '1900-01-01') <> ISNULL(f.OrderDate, '1900-01-01');

-- Result 2: exact totals and the raw customer that has no master record
SELECT CAST(SUM(Revenue) AS DECIMAL(18,2)) AS total_revenue,
       CAST(SUM(Profit)  AS DECIMAL(18,2)) AS total_profit,
       COUNT(*) AS fact_rows
FROM dbo.FactSales;
SELECT * FROM dbo.DimCustomer WHERE City = 'Unknown' OR Segment = 'Unknown';
