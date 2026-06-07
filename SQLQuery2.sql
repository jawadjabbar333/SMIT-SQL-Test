--Q1
Select top 5
so.customerid,c.name,sum(so.customerid) as Total_Spent from salesorder so
Join customer c on so.customerid=c.customerid
group by so.customerid,c.name
order by Total_Spent desc

--Q2
select po.SupplierID,sp.Name,count(distinct(sd.productid)) as ProductCount from ShipmentDetail sd
join Shipment s on sd.ShipmentID=s.ShipmentID
join purchaseorder po on po.orderid=s.OrderID
join supplier sp on po.SupplierID=sp.SupplierID
group by po.SupplierID,sp.Name
having count(distinct(sd.productid))>10

--Q3
with cte as
(
select productid,name from product where productid in (
select productid from salesorderdetail
except 
select productid from returndetail
)
) 
select c.ProductID, c.Name,sum(quantity) as TotalOrderQuantity from cte c join salesorderdetail sod on c.productid=sod.productid
group by c.ProductID, c.Name

-- Q4
SELECT 
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
FROM category c
JOIN product p 
    ON c.CategoryID = p.CategoryID
WHERE p.Price = (
    SELECT MAX(p2.Price)
    FROM product p2
    WHERE p2.CategoryID = p.CategoryID
);

-- Q5
SELECT 
    so.OrderID,
    c.Name AS CustomerName,
    p.Name AS ProductName,
    cat.Name AS CategoryName,
    s.Name AS SupplierName,
    sod.Quantity
FROM salesorder so
JOIN customer c
    ON so.CustomerID = c.CustomerID
JOIN salesorderdetail sod
    ON so.OrderID = sod.OrderID
JOIN product p
    ON sod.ProductID = p.ProductID
JOIN category cat
    ON p.CategoryID = cat.CategoryID
JOIN purchaseorderdetail pod
    ON p.ProductID = pod.ProductID
JOIN purchaseorder po
    ON pod.OrderID = po.OrderID
JOIN supplier s
    ON po.SupplierID = s.SupplierID;

Q6
SELECT
    s.ShipmentID,
    l.Name AS WarehouseName,
    e.Name AS ManagerName,
    p.Name AS ProductName,
    sd.Quantity AS QuantityShipped,
    s.TrackingNumber
FROM shipment s
INNER JOIN warehouse w
    ON s.WarehouseID = w.WarehouseID
INNER JOIN employee e
    ON w.ManagerID = e.EmployeeID
INNER JOIN location l
    ON w.LocationID = l.LocationID
INNER JOIN shipmentdetail sd
    ON s.ShipmentID = sd.ShipmentID
INNER JOIN product p
    ON sd.ProductID = p.ProductID
ORDER BY s.ShipmentID, p.Name;

Q7
with cte as(
select so.customerid,c.name,so.orderid,so.totalamount,
rank() over (partition by so.customerid order by so.totalamount desc) as Ranking
from salesorder so
join customer c on so.customerid=c.customerid
)
select customerid,name,orderid,totalamount from cte
where ranking<=3
order by customerid,ranking

-- Q8
SELECT
    p.ProductID,
    p.Name AS ProductName,
    so.OrderID,
    so.OrderDate,
    sod.Quantity,
    LAG(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS PrevQuantity,
    LEAD(sod.Quantity) OVER (
        PARTITION BY p.ProductID
        ORDER BY so.OrderDate
    ) AS NextQuantity
FROM product p
JOIN salesorderdetail sod
    ON p.ProductID = sod.ProductID
JOIN salesorder so
    ON sod.OrderID = so.OrderID
ORDER BY
    p.ProductID,
    so.OrderDate;

    -- Q9
    CREATE VIEW vw_CustomerOrderSummary AS
SELECT
    c.CustomerID,
    c.Name AS CustomerName,
    COUNT(so.OrderID) AS TotalOrders,
    COALESCE(SUM(so.TotalAmount), 0) AS TotalAmountSpent,
    MAX(so.OrderDate) AS LastOrderDate
FROM customer c
LEFT JOIN salesorder so
    ON c.CustomerID = so.CustomerID
GROUP BY
    c.CustomerID,
    c.Name;

--Q 10
CREATE PROCEDURE sp_GetSupplierSales
    @SupplierID INT
AS
BEGIN
    SELECT
        @SupplierID AS SupplierID,
        COALESCE(SUM(sod.TotalAmount), 0) AS TotalSalesAmount
    FROM product p
    INNER JOIN salesorderdetail sod
        ON p.ProductID = sod.ProductID
    WHERE p.ManufacturerID = @SupplierID;
END;

EXEC sp_GetSupplierSales @SupplierID = 1;








