SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'DataCoSupplyChain'
ORDER BY ORDINAL_POSITION; 


SELECT
    Customer_Segment,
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
GROUP BY Customer_Segment
ORDER BY Late_Delivery_Percentage DESC;




SELECT
    Market,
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
GROUP BY Market
ORDER BY Late_Delivery_Percentage DESC;



SELECT
    Market,
    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * SUM(Order_Profit_Per_Order) / NULLIF(SUM(Sales), 0),
        2
    ) AS Profit_Margin_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Market
ORDER BY Total_Profit DESC;



SELECT
    CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 'Late Delivery'
        ELSE 'On Time or Early'
    END AS Delivery_Performance,

    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * SUM(Order_Profit_Per_Order) /
        NULLIF(SUM(Sales), 0), 2
    ) AS Profit_Margin_Percentage

FROM dbo.DataCoSupplyChain
WHERE Delivery_Status <> 'Shipping canceled'
GROUP BY
    CASE
        WHEN Days_for_shipping_real > Days_for_shipment_scheduled
            THEN 'Late Delivery'
        ELSE 'On Time or Early'
    END;



    SELECT
    Order_Status,
    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * SUM(Order_Profit_Per_Order) /
        NULLIF(SUM(Sales), 0), 2
    ) AS Profit_Margin_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Order_Status
ORDER BY Total_Sales DESC;



SELECT
    Customer_Segment,
    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * SUM(Order_Profit_Per_Order) /
        NULLIF(SUM(Sales), 0), 2
    ) AS Profit_Margin_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Customer_Segment
ORDER BY Total_Sales DESC;



SELECT
    Late_delivery_risk,
    Delivery_Status,
    COUNT(*) AS Total_Order_Items,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY Late_delivery_risk),
        2
    ) AS Percentage_Within_Risk_Group
FROM dbo.DataCoSupplyChain
WHERE Delivery_Status <> 'Shipping canceled'
GROUP BY
    Late_delivery_risk,
    Delivery_Status
ORDER BY
    Late_delivery_risk,
    Delivery_Status;



    SELECT
    Shipping_Mode,
    COUNT(*) AS Total_Order_Items,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Order_Profit_Per_Order), 2) AS Total_Profit,
    ROUND(AVG(Order_Profit_Per_Order), 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * SUM(Order_Profit_Per_Order) /
        NULLIF(SUM(Sales), 0), 2
    ) AS Profit_Margin_Percentage
FROM dbo.DataCoSupplyChain
GROUP BY Shipping_Mode
ORDER BY Total_Sales DESC;



WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        AVG(Order_Profit_Per_Order) AS Average_Profit_Per_Item
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
),
Ranked_Categories AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY Market
            ORDER BY Total_Sales DESC
        ) AS Category_Rank
    FROM Category_Performance
)
SELECT
    Market,
    Category_Name,
    Total_Order_Items,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(Average_Profit_Per_Item, 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * Total_Profit / NULLIF(Total_Sales, 0),
        2
    ) AS Profit_Margin_Percentage,
    Category_Rank
FROM Ranked_Categories
WHERE Category_Rank <= 5
ORDER BY
    Market,
    Category_Rank;



    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        AVG(Order_Profit_Per_Order) AS Average_Profit_Per_Item
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
),
Ranked_Categories AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY Market
            ORDER BY Total_Profit DESC
        ) AS Profit_Rank
    FROM Category_Performance
)
SELECT
    Market,
    Category_Name,
    Total_Order_Items,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(Average_Profit_Per_Item, 2) AS Average_Profit_Per_Item,
    ROUND(
        100.0 * Total_Profit / NULLIF(Total_Sales, 0),
        2
    ) AS Profit_Margin_Percentage,
    Profit_Rank
FROM Ranked_Categories
WHERE Profit_Rank <= 5
ORDER BY
    Market,
    Profit_Rank;



    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        100.0 * SUM(Order_Profit_Per_Order)
            / NULLIF(SUM(Sales), 0) AS Profit_Margin_Percentage
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
),
Ranked_Categories AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY Market
            ORDER BY Profit_Margin_Percentage DESC
        ) AS Margin_Rank
    FROM Category_Performance
)
SELECT
    Market,
    Category_Name,
    Total_Order_Items,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(Profit_Margin_Percentage, 2) AS Profit_Margin_Percentage,
    Margin_Rank
FROM Ranked_Categories
WHERE Margin_Rank <= 5
ORDER BY
    Market,
    Margin_Rank;




    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        100.0 * SUM(Order_Profit_Per_Order)
            / NULLIF(SUM(Sales), 0) AS Profit_Margin_Percentage
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
    HAVING COUNT(*) >= 500
),
Ranked_Categories AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY Market
            ORDER BY Profit_Margin_Percentage DESC
        ) AS Margin_Rank
    FROM Category_Performance
)
SELECT
    Market,
    Category_Name,
    Total_Order_Items,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(Profit_Margin_Percentage, 2) AS Profit_Margin_Percentage,
    Margin_Rank
FROM Ranked_Categories
WHERE Margin_Rank <= 5
ORDER BY
    Market,
    Margin_Rank;



    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        100.0 * SUM(Order_Profit_Per_Order)
            / NULLIF(SUM(Sales), 0) AS Profit_Margin
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
    HAVING COUNT(*) >= 500
),
Market_Performance AS (
    SELECT
        Market,
        100.0 * SUM(Total_Profit)
            / NULLIF(SUM(Total_Sales), 0) AS Market_Profit_Margin
    FROM Category_Performance
    GROUP BY Market
)
SELECT
    C.Market,
    C.Category_Name,
    C.Total_Order_Items,
    ROUND(C.Total_Sales, 2) AS Total_Sales,
    ROUND(C.Total_Profit, 2) AS Total_Profit,
    ROUND(C.Profit_Margin, 2) AS Category_Profit_Margin,
    ROUND(M.Market_Profit_Margin, 2) AS Market_Profit_Margin,
    ROUND(
        C.Profit_Margin - M.Market_Profit_Margin,
        2
    ) AS Margin_Difference
FROM Category_Performance C
JOIN Market_Performance M
    ON C.Market = M.Market
WHERE C.Profit_Margin < M.Market_Profit_Margin
ORDER BY
    C.Market,
    C.Total_Sales DESC;



    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        100.0 * SUM(Order_Profit_Per_Order)
            / NULLIF(SUM(Sales), 0) AS Category_Profit_Margin
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
),
Market_Performance AS (
    SELECT
        Market,
        100.0 * SUM(Total_Profit)
            / NULLIF(SUM(Total_Sales), 0) AS Market_Profit_Margin
    FROM Category_Performance
    GROUP BY Market
)
SELECT
    C.Market,
    C.Category_Name,
    C.Total_Order_Items,
    ROUND(C.Total_Sales, 2) AS Total_Sales,
    ROUND(C.Total_Profit, 2) AS Total_Profit,
    ROUND(C.Category_Profit_Margin, 2) AS Category_Profit_Margin,
    ROUND(M.Market_Profit_Margin, 2) AS Market_Profit_Margin,
    ROUND(
        C.Category_Profit_Margin - M.Market_Profit_Margin,
        2
    ) AS Margin_Difference
FROM Category_Performance C
JOIN Market_Performance M
    ON C.Market = M.Market
WHERE
    C.Total_Order_Items >= 500
    AND C.Category_Profit_Margin < M.Market_Profit_Margin
ORDER BY
    C.Market,
    C.Total_Sales DESC;



    WITH Category_Performance AS (
    SELECT
        Market,
        Category_Name,
        COUNT(*) AS Total_Order_Items,
        SUM(Sales) AS Total_Sales,
        SUM(Order_Profit_Per_Order) AS Total_Profit,
        100.0 * SUM(Order_Profit_Per_Order)
            / NULLIF(SUM(Sales), 0) AS Category_Margin
    FROM dbo.DataCoSupplyChain
    GROUP BY
        Market,
        Category_Name
),
Market_Performance AS (
    SELECT
        Market,
        100.0 * SUM(Total_Profit)
            / NULLIF(SUM(Total_Sales), 0) AS Market_Margin
    FROM Category_Performance
    GROUP BY Market
)
SELECT
    C.Market,
    C.Category_Name,
    C.Total_Order_Items,
    ROUND(C.Total_Sales, 2) AS Total_Sales,
    ROUND(C.Total_Profit, 2) AS Current_Profit,
    ROUND(C.Category_Margin, 2) AS Category_Margin,
    ROUND(M.Market_Margin, 2) AS Market_Margin,
    ROUND(
        C.Total_Sales * (M.Market_Margin - C.Category_Margin) / 100.0,
        2
    ) AS Estimated_Profit_Gap
FROM Category_Performance C
JOIN Market_Performance M
    ON C.Market = M.Market
WHERE
    C.Total_Order_Items >= 500
    AND C.Category_Margin < M.Market_Margin
ORDER BY
    Estimated_Profit_Gap DESC;