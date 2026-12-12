USE HotelBookingAnalysis;
GO

-- =========================================================
-- HOTEL BOOKING AND CANCELLATION ANALYSIS
-- SCRIPT 03
-- Week 10 - 92-Day Data Analysis Challenge
--
-- Note:
-- is_canceled = 1 includes both Canceled and No-Show bookings.
-- =========================================================


-- =========================================================
-- 1. CANCELLATION BY HOTEL
-- =========================================================

SELECT
    hotel,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    SUM(CASE WHEN is_canceled = 0 THEN 1 ELSE 0 END) AS Successful_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel
ORDER BY Total_Bookings DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 2. CANCELLATION BY MARKET SEGMENT
-- =========================================================

SELECT
    market_segment,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY market_segment
ORDER BY Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 3. CANCELLATION BY DEPOSIT TYPE
-- =========================================================

SELECT
    deposit_type,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY deposit_type
ORDER BY Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 4. CANCELLATION BY DISTRIBUTION CHANNEL
-- =========================================================

SELECT
    distribution_channel,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY distribution_channel
ORDER BY Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 5. CANCELLATION BY CUSTOMER TYPE
-- =========================================================

SELECT
    customer_type,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY customer_type
ORDER BY Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 6. CANCELLATION BY YEAR AND HOTEL
-- =========================================================

SELECT
    hotel,
    arrival_date_year AS Booking_Year,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, arrival_date_year
ORDER BY Booking_Year, hotel
OPTION (MAXDOP 1);


-- =========================================================
-- 7. MONTHLY CANCELLATION ANALYSIS
-- =========================================================

SELECT
    arrival_date_month,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY arrival_date_month
ORDER BY
    CASE arrival_date_month
        WHEN 'January' THEN 1
        WHEN 'February' THEN 2
        WHEN 'March' THEN 3
        WHEN 'April' THEN 4
        WHEN 'May' THEN 5
        WHEN 'June' THEN 6
        WHEN 'July' THEN 7
        WHEN 'August' THEN 8
        WHEN 'September' THEN 9
        WHEN 'October' THEN 10
        WHEN 'November' THEN 11
        WHEN 'December' THEN 12
    END
OPTION (MAXDOP 1);


-- =========================================================
-- 8. CANCELLATION BY LEAD TIME
-- =========================================================

WITH LeadTimeAnalysis AS (
    SELECT
        CASE
            WHEN lead_time <= 30 THEN '0-30 Days'
            WHEN lead_time <= 90 THEN '31-90 Days'
            WHEN lead_time <= 180 THEN '91-180 Days'
            WHEN lead_time <= 365 THEN '181-365 Days'
            ELSE 'Over 365 Days'
        END AS Lead_Time_Group,
        CASE
            WHEN lead_time <= 30 THEN 1
            WHEN lead_time <= 90 THEN 2
            WHEN lead_time <= 180 THEN 3
            WHEN lead_time <= 365 THEN 4
            ELSE 5
        END AS Sort_Order,
        is_canceled
    FROM dbo.HotelBookings
)
SELECT
    Lead_Time_Group,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM LeadTimeAnalysis
GROUP BY Lead_Time_Group, Sort_Order
ORDER BY Sort_Order
OPTION (MAXDOP 1);


-- =========================================================
-- 9. CANCELLATION BY PREVIOUS CANCELLATION HISTORY
-- =========================================================

SELECT
    CASE
        WHEN previous_cancellations = 0 THEN 'No Previous Cancellations'
        WHEN previous_cancellations BETWEEN 1 AND 2 THEN '1-2 Previous Cancellations'
        ELSE '3+ Previous Cancellations'
    END AS Cancellation_History,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY
    CASE
        WHEN previous_cancellations = 0 THEN 'No Previous Cancellations'
        WHEN previous_cancellations BETWEEN 1 AND 2 THEN '1-2 Previous Cancellations'
        ELSE '3+ Previous Cancellations'
    END
ORDER BY
    CASE
        WHEN MIN(previous_cancellations) = 0 THEN 1
        WHEN MIN(previous_cancellations) BETWEEN 1 AND 2 THEN 2
        ELSE 3
    END
OPTION (MAXDOP 1);


-- =========================================================
-- 10. CANCELLATION BY GUEST TYPE
-- =========================================================

SELECT
    CASE
        WHEN is_repeated_guest = 1 THEN 'Repeat Guest'
        ELSE 'New Guest'
    END AS Guest_Type,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY is_repeated_guest
ORDER BY is_repeated_guest
OPTION (MAXDOP 1);


-- =========================================================
-- 11. CANCELLATION BY NUMBER OF SPECIAL REQUESTS
-- =========================================================

SELECT
    total_of_special_requests AS Special_Request_Count,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY total_of_special_requests
ORDER BY Special_Request_Count
OPTION (MAXDOP 1);


-- =========================================================
-- 12. CANCELLATION BY NUMBER OF BOOKING CHANGES
-- =========================================================

SELECT
    booking_changes AS Booking_Changes,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY booking_changes
ORDER BY Booking_Changes
OPTION (MAXDOP 1);


-- =========================================================
-- END OF SCRIPT 03
-- =========================================================