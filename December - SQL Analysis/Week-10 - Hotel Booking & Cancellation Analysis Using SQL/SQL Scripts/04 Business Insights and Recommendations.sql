USE HotelBookingAnalysis;
GO

-- =========================================================
-- HOTEL BOOKING & CANCELLATION ANALYSIS
-- SCRIPT 04: BUSINESS INSIGHTS AND RECOMMENDATIONS
-- Week 10 - 92-Day Data Analysis Challenge
-- Day 71
--
-- Note:
-- is_canceled = 1 includes both Canceled and No-Show bookings.
-- Estimated booking value is calculated using ADR multiplied
-- by the total number of nights.
-- It does not represent confirmed cash collected or profit.
-- =========================================================


-- =========================================================
-- 1. CANCELLATION BY HOTEL AND MARKET SEGMENT
-- =========================================================

SELECT
    hotel,
    market_segment,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, market_segment
ORDER BY hotel, Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 2. CANCELLATION BY HOTEL AND DEPOSIT TYPE
-- =========================================================

SELECT
    hotel,
    deposit_type,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, deposit_type
ORDER BY hotel, Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 3. CANCELLATION BY HOTEL AND CUSTOMER TYPE
-- =========================================================

SELECT
    hotel,
    customer_type,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, customer_type
ORDER BY hotel, Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 4. CANCELLATION BY HOTEL AND LEAD TIME
-- =========================================================

SELECT
    hotel,
    CASE
        WHEN lead_time <= 30 THEN '0-30 Days'
        WHEN lead_time <= 90 THEN '31-90 Days'
        WHEN lead_time <= 180 THEN '91-180 Days'
        WHEN lead_time <= 365 THEN '181-365 Days'
        ELSE 'Over 365 Days'
    END AS Lead_Time_Category,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY
    hotel,
    CASE
        WHEN lead_time <= 30 THEN '0-30 Days'
        WHEN lead_time <= 90 THEN '31-90 Days'
        WHEN lead_time <= 180 THEN '91-180 Days'
        WHEN lead_time <= 365 THEN '181-365 Days'
        ELSE 'Over 365 Days'
    END
ORDER BY
    hotel,
    MIN(lead_time)
OPTION (MAXDOP 1);


-- =========================================================
-- 5. CANCELLATION BY HOTEL AND SPECIAL REQUESTS
-- =========================================================

SELECT
    hotel,
    total_of_special_requests,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, total_of_special_requests
ORDER BY hotel, total_of_special_requests
OPTION (MAXDOP 1);


-- =========================================================
-- 6. CANCELLATION BY HOTEL AND PREVIOUS CANCELLATION HISTORY
-- =========================================================

SELECT
    hotel,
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
    hotel,
    CASE
        WHEN previous_cancellations = 0 THEN 'No Previous Cancellations'
        WHEN previous_cancellations BETWEEN 1 AND 2 THEN '1-2 Previous Cancellations'
        ELSE '3+ Previous Cancellations'
    END
ORDER BY
    hotel,
    MIN(previous_cancellations)
OPTION (MAXDOP 1);


-- =========================================================
-- 7. MONTHLY CANCELLATION BY HOTEL
-- =========================================================

SELECT
    hotel,
    arrival_date_month,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, arrival_date_month
ORDER BY
    hotel,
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
-- 8. CANCELLATION BY HOTEL AND DISTRIBUTION CHANNEL
-- =========================================================

SELECT
    hotel,
    distribution_channel,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        SUM(CASE WHEN is_canceled = 1 THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*)
        AS DECIMAL(5,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
GROUP BY hotel, distribution_channel
ORDER BY hotel, Cancellation_Rate DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 9. AVERAGE ADR BY HOTEL AND MARKET SEGMENT
-- =========================================================

SELECT
    hotel,
    market_segment,
    COUNT(*) AS Total_Bookings,
    CAST(AVG(adr) AS DECIMAL(10,2)) AS Average_ADR,
    CAST(MIN(adr) AS DECIMAL(10,2)) AS Minimum_ADR,
    CAST(MAX(adr) AS DECIMAL(10,2)) AS Maximum_ADR
FROM dbo.HotelBookings
WHERE adr >= 0
GROUP BY hotel, market_segment
ORDER BY hotel, Average_ADR DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 10. ESTIMATED BOOKING VALUE BY HOTEL AND MARKET SEGMENT
-- =========================================================

SELECT
    hotel,
    market_segment,
    COUNT(*) AS Total_Bookings,
    CAST(
        SUM(adr * (stays_in_weekend_nights + stays_in_week_nights))
        AS DECIMAL(18,2)
    ) AS Estimated_Booking_Revenue
FROM dbo.HotelBookings
WHERE
    adr >= 0
    AND is_canceled = 0
GROUP BY
    hotel,
    market_segment
ORDER BY
    hotel,
    Estimated_Booking_Revenue DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 11. RESORT HOTEL BOOKINGS BY MARKET SEGMENT
-- =========================================================

SELECT
    hotel,
    market_segment,
    COUNT(*) AS Total_Bookings
FROM dbo.HotelBookings
WHERE
    is_canceled = 0
    AND adr >= 0
    AND hotel = 'Resort Hotel'
GROUP BY
    hotel,
    market_segment
ORDER BY
    market_segment
OPTION (MAXDOP 1);


-- =========================================================
-- 12. ESTIMATED BOOKING VALUE BY HOTEL AND ARRIVAL YEAR
-- =========================================================

SELECT
    hotel,
    arrival_date_year AS Arrival_Year,
    COUNT(*) AS Total_Bookings,
    CAST(
        SUM(adr * (stays_in_weekend_nights + stays_in_week_nights))
        AS DECIMAL(18,2)
    ) AS Estimated_Booking_Revenue
FROM dbo.HotelBookings
WHERE
    is_canceled = 0
    AND adr >= 0
GROUP BY
    hotel,
    arrival_date_year
ORDER BY
    Arrival_Year,
    hotel
OPTION (MAXDOP 1);


-- =========================================================
-- 13. TOP 15 COUNTRIES BY ESTIMATED BOOKING VALUE
-- =========================================================

SELECT TOP 15
    country,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN hotel = 'City Hotel' THEN 1 ELSE 0 END) AS City_Hotel_Bookings,
    SUM(CASE WHEN hotel = 'Resort Hotel' THEN 1 ELSE 0 END) AS Resort_Hotel_Bookings,
    CAST(
        SUM(adr * (stays_in_weekend_nights + stays_in_week_nights))
        AS DECIMAL(18,2)
    ) AS Estimated_Booking_Revenue
FROM dbo.HotelBookings
WHERE
    is_canceled = 0
    AND adr >= 0
    AND country IS NOT NULL
GROUP BY country
ORDER BY Estimated_Booking_Revenue DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 14. CANCELLATION BY COUNTRY
-- TOP 15 COUNTRIES BY TOTAL BOOKING VOLUME
-- =========================================================

SELECT TOP 15
    country,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END) AS Canceled_Bookings,
    CAST(
        100.0 * SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings
WHERE country IS NOT NULL
GROUP BY country
ORDER BY Total_Bookings DESC
OPTION (MAXDOP 1);


-- =========================================================
-- 15. CANCELLATION BY COUNTRY AND HOTEL
-- TOP 15 COUNTRIES BY TOTAL BOOKING VOLUME
-- =========================================================

WITH TopCountries AS (
    SELECT TOP 15
        country
    FROM dbo.HotelBookings
    WHERE country IS NOT NULL
    GROUP BY country
    ORDER BY COUNT(*) DESC
)
SELECT
    hb.country,
    hb.hotel,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN hb.is_canceled = 1 THEN 1 ELSE 0 END)
        AS Canceled_Bookings,
    CAST(
        100.0 * SUM(CASE WHEN hb.is_canceled = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Cancellation_Rate
FROM dbo.HotelBookings hb
INNER JOIN TopCountries tc
    ON hb.country = tc.country
GROUP BY
    hb.country,
    hb.hotel
ORDER BY
    hb.country,
    hb.hotel
OPTION (MAXDOP 1);


-- =========================================================
-- 16. FINAL OVERALL BOOKING AND CANCELLATION VALIDATION
-- =========================================================

SELECT
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END)
        AS Canceled_Bookings,
    SUM(CASE WHEN is_canceled = 0 THEN 1 ELSE 0 END)
        AS Successful_Bookings,
    CAST(
        100.0 * SUM(CASE WHEN is_canceled = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(10,2)
    ) AS Overall_Cancellation_Rate
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- =========================================================
-- END OF SCRIPT 04
-- =========================================================
