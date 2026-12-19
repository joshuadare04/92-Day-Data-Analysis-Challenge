USE SupplyChainAnalysis;
GO

SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'DataCoSupplyChain'
ORDER BY ORDINAL_POSITION;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN Customer_Lname IS NULL
        THEN 1 ELSE 0 END) AS Missing_Customer_Lname,

    SUM(CASE WHEN Customer_Zipcode IS NULL
        THEN 1 ELSE 0 END) AS Missing_Customer_Zipcode,

    SUM(CASE WHEN Latitude IS NULL
        THEN 1 ELSE 0 END) AS Missing_Latitude,

    SUM(CASE WHEN Longitude IS NULL
        THEN 1 ELSE 0 END) AS Missing_Longitude,

    SUM(CASE WHEN Order_Zipcode IS NULL
        THEN 1 ELSE 0 END) AS Missing_Order_Zipcode,

    SUM(CASE WHEN Product_Description IS NULL
        THEN 1 ELSE 0 END) AS Missing_Product_Description

FROM dbo.DataCoSupplyChain;



USE SupplyChainAnalysis;
GO

SELECT
    Order_Country,
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN Order_Zipcode IS NULL THEN 1
        ELSE 0
    END) AS Missing_Zipcodes,
    CAST(
        SUM(CASE
            WHEN Order_Zipcode IS NULL THEN 1.0
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(6,2)
    ) AS Missing_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Order_Country
ORDER BY Missing_Zipcodes DESC;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Total_Records,
    COUNT(Product_Description) AS Available_Descriptions,
    COUNT(DISTINCT Product_Description) AS Unique_Descriptions,
    MIN(LEN(Product_Description)) AS Minimum_Length,
    MAX(LEN(Product_Description)) AS Maximum_Length
FROM dbo.DataCoSupplyChain;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Order_Item_Id) AS Unique_Order_Item_Ids,
    COUNT(*) - COUNT(DISTINCT Order_Item_Id) AS Duplicate_Order_Item_Ids
FROM dbo.DataCoSupplyChain;



USE SupplyChainAnalysis;
GO

SELECT
    MIN(Sales) AS Minimum_Sales,
    MAX(Sales) AS Maximum_Sales,
    MIN(Order_Item_Discount) AS Minimum_Discount,
    MAX(Order_Item_Discount) AS Maximum_Discount,
    MIN(Order_Item_Discount_Rate) AS Minimum_Discount_Rate,
    MAX(Order_Item_Discount_Rate) AS Maximum_Discount_Rate,
    MIN(Order_Item_Quantity) AS Minimum_Quantity,
    MAX(Order_Item_Quantity) AS Maximum_Quantity,
    MIN(Days_for_shipping_real) AS Minimum_Actual_Shipping_Days,
    MAX(Days_for_shipping_real) AS Maximum_Actual_Shipping_Days,
    MIN(Days_for_shipment_scheduled) AS Minimum_Scheduled_Shipping_Days,
    MAX(Days_for_shipment_scheduled) AS Maximum_Scheduled_Shipping_Days
FROM dbo.DataCoSupplyChain;


USE SupplyChainAnalysis;
GO

SELECT
    SUM(CASE WHEN Sales <= 0 THEN 1 ELSE 0 END) AS Non_Positive_Sales,
    SUM(CASE WHEN Order_Item_Discount < 0 THEN 1 ELSE 0 END) AS Negative_Discounts,
    SUM(CASE WHEN Order_Item_Discount > Order_Item_Product_Price THEN 1 ELSE 0 END) AS Discounts_Above_Product_Price,
    SUM(CASE WHEN Order_Item_Discount_Rate < 0 OR Order_Item_Discount_Rate > 1 THEN 1 ELSE 0 END) AS Invalid_Discount_Rates,
    SUM(CASE WHEN Order_Item_Quantity <= 0 THEN 1 ELSE 0 END) AS Invalid_Quantities,
    SUM(CASE WHEN Days_for_shipping_real = 0 THEN 1 ELSE 0 END) AS Zero_Actual_Shipping_Days,
    SUM(CASE WHEN Days_for_shipment_scheduled = 0 THEN 1 ELSE 0 END) AS Zero_Scheduled_Shipping_Days
FROM dbo.DataCoSupplyChain;



USE SupplyChainAnalysis;
GO

SELECT TOP 20
    Order_Item_Id,
    Product_Name,
    Order_Item_Product_Price,
    Order_Item_Discount,
    Order_Item_Discount_Rate,
    Order_Item_Quantity,
    Sales,
    Order_Item_Total
FROM dbo.DataCoSupplyChain
WHERE Order_Item_Discount > Order_Item_Product_Price
ORDER BY Order_Item_Discount DESC;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN ABS(
                Order_Item_Discount -
                (Order_Item_Product_Price * Order_Item_Quantity * Order_Item_Discount_Rate)
            ) > 0.01
            THEN 1 ELSE 0
        END
    ) AS Discount_Calculation_Mismatches,

    SUM(
        CASE
            WHEN ABS(
                Order_Item_Total -
                (Sales - Order_Item_Discount)
            ) > 0.01
            THEN 1 ELSE 0
        END
    ) AS Order_Total_Mismatches
FROM dbo.DataCoSupplyChain;


USE SupplyChainAnalysis;
GO

SELECT TOP 20
    Order_Item_Id,
    Order_Item_Product_Price,
    Order_Item_Quantity,
    Order_Item_Discount_Rate,
    Order_Item_Discount,
    Sales,
    Order_Item_Total,
    CAST(
        Order_Item_Product_Price *
        Order_Item_Quantity *
        Order_Item_Discount_Rate
        AS DECIMAL(18,2)
    ) AS Expected_Discount
FROM dbo.DataCoSupplyChain
WHERE ABS(
    Order_Item_Discount -
    (Order_Item_Product_Price * Order_Item_Quantity * Order_Item_Discount_Rate)
) > 0.01
ORDER BY Order_Item_Id;



USE SupplyChainAnalysis;
GO

SELECT
    Order_Item_Discount_Rate,
    COUNT(*) AS Total_Records,
    CAST(
        AVG(
            Order_Item_Discount /
            NULLIF(Sales, 0)
        ) * 100
        AS DECIMAL(10,2)
    ) AS Average_Actual_Discount_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Order_Item_Discount_Rate
ORDER BY Order_Item_Discount_Rate;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Total_6_Percent_Records,

    SUM(
        CASE
            WHEN ABS(
                Order_Item_Discount -
                (Sales * Order_Item_Discount_Rate)
            ) > 0.01
            THEN 1 ELSE 0
        END
    ) AS Discount_Mismatches,

    CAST(
        AVG(
            Order_Item_Discount / NULLIF(Sales, 0)
        ) * 100
        AS DECIMAL(10,2)
    ) AS Average_Actual_Discount_Percentage

FROM dbo.DataCoSupplyChain
WHERE Order_Item_Discount_Rate BETWEEN 0.059 AND 0.061;



USE SupplyChainAnalysis;
GO

SELECT TOP 20
    Order_Item_Id,
    Sales,
    Order_Item_Discount,
    Order_Item_Total,
    CAST(
        Sales - Order_Item_Discount
        AS DECIMAL(18,2)
    ) AS Expected_Order_Item_Total,
    CAST(
        Order_Item_Total -
        (Sales - Order_Item_Discount)
        AS DECIMAL(18,2)
    ) AS Difference
FROM dbo.DataCoSupplyChain
WHERE ABS(
    Order_Item_Total -
    (Sales - Order_Item_Discount)
) > 0.01
ORDER BY Order_Item_Id;



USE SupplyChainAnalysis;
GO

SELECT
    COUNT(*) AS Mismatch_Records,
    MIN(ABS(Order_Item_Total - (Sales - Order_Item_Discount)))
        AS Minimum_Difference,
    MAX(ABS(Order_Item_Total - (Sales - Order_Item_Discount)))
        AS Maximum_Difference,
    AVG(ABS(Order_Item_Total - (Sales - Order_Item_Discount)))
        AS Average_Difference,
    SUM(
        CASE
            WHEN ABS(Order_Item_Total - (Sales - Order_Item_Discount)) <= 0.01
            THEN 1 ELSE 0
        END
    ) AS Differences_Up_To_One_Cent
FROM dbo.DataCoSupplyChain
WHERE ABS(
    Order_Item_Total - (Sales - Order_Item_Discount)
) > 0.01;



SELECT
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN shipping_date_DateOrders < order_date_DateOrders
            THEN 1 ELSE 0
        END
    ) AS Shipping_Before_Order,
    SUM(
        CASE
            WHEN shipping_date_DateOrders = order_date_DateOrders
            THEN 1 ELSE 0
        END
    ) AS Same_Day_Shipping,
    SUM(
        CASE
            WHEN shipping_date_DateOrders > order_date_DateOrders
            THEN 1 ELSE 0
        END
    ) AS Shipping_After_Order
FROM dbo.DataCoSupplyChain;



SELECT TOP 20
    Order_Item_Id,
    order_date_DateOrders,
    shipping_date_DateOrders,
    Days_for_shipping_real,
    DATEDIFF(
        DAY,
        order_date_DateOrders,
        shipping_date_DateOrders
    ) AS Calculated_Shipping_Days
FROM dbo.DataCoSupplyChain
WHERE Days_for_shipping_real <>
      DATEDIFF(
          DAY,
          order_date_DateOrders,
          shipping_date_DateOrders
      )
ORDER BY Order_Item_Id;



SELECT
    Days_for_shipment_scheduled,
    COUNT(*) AS Total_Records
FROM dbo.DataCoSupplyChain
GROUP BY Days_for_shipment_scheduled
ORDER BY Days_for_shipment_scheduled;



SELECT
    Days_for_shipment_scheduled,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Days_for_shipping_real <= Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END
    ) AS On_or_Before_Schedule,
    SUM(
        CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END
    ) AS After_Schedule
FROM dbo.DataCoSupplyChain
GROUP BY Days_for_shipment_scheduled
ORDER BY Days_for_shipment_scheduled;


USE SupplyChainAnalysis;
GO

SELECT
    Late_delivery_risk,
    COUNT(*) AS Total_Records,
    SUM(
        CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END
    ) AS Actually_Late,
    SUM(
        CASE
            WHEN Days_for_shipping_real <= Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END
    ) AS On_or_Before_Schedule
FROM dbo.DataCoSupplyChain
GROUP BY Late_delivery_risk
ORDER BY Late_delivery_risk;