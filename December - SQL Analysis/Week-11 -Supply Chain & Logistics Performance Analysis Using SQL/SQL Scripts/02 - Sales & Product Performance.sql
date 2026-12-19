USE SupplyChainAnalysis;
GO

-- DAY 77: OVERALL SALES PERFORMANCE

SELECT
    COUNT(*) AS Total_Order_Items,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    COUNT(DISTINCT Customer_Id) AS Total_Customers,
    COUNT(DISTINCT Product_Card_Id) AS Unique_Products,
    COUNT(DISTINCT Category_Name) AS Product_Categories,
    SUM(Sales) AS Total_Sales,
    SUM(Order_Item_Discount) AS Total_Discounts,
    SUM(Order_Item_Total) AS Total_Order_Item_Value,
    SUM(Order_Profit_Per_Order) AS Total_Profit,
    AVG(Sales) AS Average_Sales_Per_Item
FROM dbo.DataCoSupplyChain;



SELECT
    Category_Name,
    COUNT(*) AS Total_Order_Items,
    SUM(Order_Item_Quantity) AS Units_Sold,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Item_Total), 2) AS Net_Order_Value,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item
FROM dbo.DataCoSupplyChain
GROUP BY Category_Name
ORDER BY Total_Sales DESC;


SELECT TOP 10
    Product_Name,
    Category_Name,
    SUM(Order_Item_Quantity) AS Units_Sold,
    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit
FROM dbo.DataCoSupplyChain
GROUP BY
    Product_Name,
    Category_Name
ORDER BY Total_Sales DESC;



SELECT
    CASE
        WHEN Order_Item_Discount_Rate = 0 THEN 'No Discount'
        WHEN Order_Item_Discount_Rate <= 0.05 THEN '1% - 5%'
        WHEN Order_Item_Discount_Rate <= 0.10 THEN '6% - 10%'
        WHEN Order_Item_Discount_Rate <= 0.15 THEN '11% - 15%'
        WHEN Order_Item_Discount_Rate <= 0.20 THEN '16% - 20%'
        ELSE '21% - 25%'
    END AS Discount_Group,
    COUNT(*) AS Total_Order_Items,
    ROUND(AVG(Sales), 2) AS Average_Sales,
    ROUND(AVG(Order_Item_Discount), 2) AS Average_Discount,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit
FROM dbo.DataCoSupplyChain
GROUP BY
    CASE
        WHEN Order_Item_Discount_Rate = 0 THEN 'No Discount'
        WHEN Order_Item_Discount_Rate <= 0.05 THEN '1% - 5%'
        WHEN Order_Item_Discount_Rate <= 0.10 THEN '6% - 10%'
        WHEN Order_Item_Discount_Rate <= 0.15 THEN '11% - 15%'
        WHEN Order_Item_Discount_Rate <= 0.20 THEN '16% - 20%'
        ELSE '21% - 25%'
    END
ORDER BY MIN(Order_Item_Discount_Rate);

