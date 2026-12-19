USE SupplyChainAnalysis;
GO

-- DAY 78: OVERALL SHIPPING PERFORMANCE

SELECT
    COUNT(*) AS Total_Order_Items,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    ROUND(AVG(CAST(Days_for_shipping_real AS FLOAT)), 2)
        AS Average_Actual_Shipping_Days,
    ROUND(AVG(CAST(Days_for_shipment_scheduled AS FLOAT)), 2)
        AS Average_Scheduled_Shipping_Days,
    SUM(CASE
        WHEN Days_for_shipping_real <= Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS On_Time_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain;



SELECT
    Shipping_Mode,
    COUNT(*) AS Total_Order_Items,
    ROUND(AVG(CAST(Days_for_shipping_real AS FLOAT)), 2)
        AS Average_Actual_Days,
    ROUND(AVG(CAST(Days_for_shipment_scheduled AS FLOAT)), 2)
        AS Average_Scheduled_Days,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Shipping_Mode
ORDER BY Late_Delivery_Percentage DESC;


SELECT
    Delivery_Status,
    COUNT(*) AS Total_Order_Items,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Delivery_Status
ORDER BY Total_Order_Items DESC;



SELECT
    Order_Region,
    COUNT(*) AS Total_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Order_Region
ORDER BY Late_Delivery_Percentage DESC;



SELECT
    YEAR(order_date_DateOrders) AS Order_Year,
    MONTH(order_date_DateOrders) AS Order_Month,
    COUNT(*) AS Total_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY
    YEAR(order_date_DateOrders),
    MONTH(order_date_DateOrders)
ORDER BY Order_Year, Order_Month;


-- DAY 78: VALIDATING CANCELED SHIPMENTS

SELECT
    Delivery_Status,
    COUNT(*) AS Total_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Calculated_Late_Items,
    SUM(CASE
        WHEN Days_for_shipping_real <= Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Calculated_On_Time_Items
FROM dbo.DataCoSupplyChain
GROUP BY Delivery_Status
ORDER BY Delivery_Status;


-- DAY 78: SHIPPING MODE PERFORMANCE
-- EXCLUDING CANCELED SHIPMENTS

SELECT
    Shipping_Mode,
    COUNT(*) AS Total_Order_Items,
    ROUND(AVG(CAST(Days_for_shipping_real AS FLOAT)), 2)
        AS Average_Actual_Days,
    ROUND(AVG(CAST(Days_for_shipment_scheduled AS FLOAT)), 2)
        AS Average_Scheduled_Days,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
WHERE Delivery_Status <> 'Shipping canceled'
GROUP BY Shipping_Mode
ORDER BY Late_Delivery_Percentage DESC;


SELECT
    Order_Region,
    COUNT(*) AS Total_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
WHERE Delivery_Status <> 'Shipping canceled'
GROUP BY Order_Region
ORDER BY Late_Delivery_Percentage DESC;



SELECT
    YEAR(order_date_DateOrders) AS Order_Year,
    MONTH(order_date_DateOrders) AS Order_Month,
    COUNT(*) AS Total_Order_Items,
    SUM(CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
        THEN 1 ELSE 0
    END) AS Late_Order_Items,
    ROUND(
        100.0 * SUM(CASE
            WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 1 ELSE 0
        END) / COUNT(*), 2
    ) AS Late_Delivery_Percentage
FROM dbo.DataCoSupplyChain
WHERE Delivery_Status <> 'Shipping canceled'
GROUP BY
    YEAR(order_date_DateOrders),
    MONTH(order_date_DateOrders)
ORDER BY Order_Year, Order_Month;