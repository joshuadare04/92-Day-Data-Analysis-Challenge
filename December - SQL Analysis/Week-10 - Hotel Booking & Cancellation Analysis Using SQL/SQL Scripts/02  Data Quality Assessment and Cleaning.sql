USE HotelBookingAnalysis;
GO

-- =========================================================
-- HOTEL BOOKING & CANCELLATION ANALYSIS
-- SCRIPT 02: DATA QUALITY ASSESSMENT AND CLEANING
-- Week 10 - 92-Day Data Analysis Challenge
-- =========================================================


-- =========================================================
-- 1. INITIAL DATASET VALIDATION
-- =========================================================

-- Total number of records

SELECT COUNT(*) AS Total_Records
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- Check missing values across important columns

SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN hotel IS NULL OR LTRIM(RTRIM(hotel)) = '' THEN 1 ELSE 0 END) AS Missing_Hotel,
    SUM(CASE WHEN country IS NULL OR LTRIM(RTRIM(country)) = '' THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN agent IS NULL OR LTRIM(RTRIM(agent)) = '' THEN 1 ELSE 0 END) AS Missing_Agent,
    SUM(CASE WHEN company IS NULL OR LTRIM(RTRIM(company)) = '' THEN 1 ELSE 0 END) AS Missing_Company,
    SUM(CASE WHEN children IS NULL OR LTRIM(RTRIM(children)) = '' THEN 1 ELSE 0 END) AS Missing_Children,
    SUM(CASE WHEN adr IS NULL THEN 1 ELSE 0 END) AS Missing_ADR,
    SUM(CASE WHEN reservation_status_date IS NULL THEN 1 ELSE 0 END) AS Missing_Status_Date
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- =========================================================
-- 2. DUPLICATE RECORD ASSESSMENT
-- =========================================================

SELECT
    COUNT(*) AS Duplicate_Groups,
    SUM(Record_Count - 1) AS Duplicate_Records
FROM
(
    SELECT COUNT(*) AS Record_Count
    FROM dbo.HotelBookings
    GROUP BY
        hotel,
        is_canceled,
        lead_time,
        arrival_date_year,
        arrival_date_month,
        arrival_date_week_number,
        arrival_date_day_of_month,
        stays_in_weekend_nights,
        stays_in_week_nights,
        adults,
        children,
        babies,
        meal,
        country,
        market_segment,
        distribution_channel,
        is_repeated_guest,
        previous_cancellations,
        previous_bookings_not_canceled,
        reserved_room_type,
        assigned_room_type,
        booking_changes,
        deposit_type,
        agent,
        company,
        days_in_waiting_list,
        customer_type,
        adr,
        required_car_parking_spaces,
        total_of_special_requests,
        reservation_status,
        reservation_status_date
    HAVING COUNT(*) > 1
) AS Duplicates
OPTION (MAXDOP 1);


-- =========================================================
-- 3. NUMERICAL DATA QUALITY CHECKS
-- =========================================================

-- Identify negative values in numerical columns

SELECT
    SUM(CASE WHEN lead_time < 0 THEN 1 ELSE 0 END) AS Negative_Lead_Time,
    SUM(CASE WHEN adults < 0 THEN 1 ELSE 0 END) AS Negative_Adults,
    SUM(CASE WHEN babies < 0 THEN 1 ELSE 0 END) AS Negative_Babies,
    SUM(CASE WHEN stays_in_weekend_nights < 0 THEN 1 ELSE 0 END) AS Negative_Weekend_Stays,
    SUM(CASE WHEN stays_in_week_nights < 0 THEN 1 ELSE 0 END) AS Negative_Weekday_Stays,
    SUM(CASE WHEN adr < 0 THEN 1 ELSE 0 END) AS Negative_ADR,
    SUM(CASE WHEN days_in_waiting_list < 0 THEN 1 ELSE 0 END) AS Negative_Waiting_Days
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- Identify bookings with no guests

SELECT COUNT(*) AS Bookings_With_No_Guests
FROM dbo.HotelBookings
WHERE
    ISNULL(adults, 0) = 0
    AND ISNULL(babies, 0) = 0
    AND ISNULL(TRY_CONVERT(DECIMAL(10,2), children), 0) = 0
OPTION (MAXDOP 1);


-- Identify bookings with no overnight stay

SELECT COUNT(*) AS Bookings_With_No_Overnight_Stay
FROM dbo.HotelBookings
WHERE
    ISNULL(stays_in_weekend_nights, 0) = 0
    AND ISNULL(stays_in_week_nights, 0) = 0
OPTION (MAXDOP 1);


-- =========================================================
-- 4. CATEGORICAL DATA EXPLORATION
-- =========================================================

SELECT DISTINCT hotel
FROM dbo.HotelBookings;

SELECT DISTINCT meal
FROM dbo.HotelBookings;

SELECT DISTINCT market_segment
FROM dbo.HotelBookings;

SELECT DISTINCT distribution_channel
FROM dbo.HotelBookings;

SELECT DISTINCT deposit_type
FROM dbo.HotelBookings;

SELECT DISTINCT customer_type
FROM dbo.HotelBookings;

SELECT DISTINCT reservation_status
FROM dbo.HotelBookings;


-- =========================================================
-- 5. INVALID VALUE ASSESSMENT
-- =========================================================

-- Check invalid Agent values

SELECT COUNT(*) AS Invalid_Agent_Values
FROM dbo.HotelBookings
WHERE
    NULLIF(LTRIM(RTRIM(agent)), '') IS NOT NULL
    AND TRY_CONVERT(INT, agent) IS NULL;


-- Check invalid Children values

SELECT COUNT(*) AS Invalid_Children_Values
FROM dbo.HotelBookings
WHERE
    NULLIF(LTRIM(RTRIM(children)), '') IS NOT NULL
    AND TRY_CONVERT(DECIMAL(10,2), children) IS NULL;


-- Investigate unusual stored values

SELECT
    'Agent' AS Column_Name,
    agent AS Stored_Value,
    COUNT(*) AS Occurrences
FROM dbo.HotelBookings
WHERE TRY_CONVERT(INT, agent) IS NULL
GROUP BY agent

UNION ALL

SELECT
    'Children',
    children,
    COUNT(*)
FROM dbo.HotelBookings
WHERE TRY_CONVERT(DECIMAL(10,2), children) IS NULL
GROUP BY children

UNION ALL

SELECT
    'Company',
    company,
    COUNT(*)
FROM dbo.HotelBookings
WHERE TRY_CONVERT(INT, company) IS NULL
GROUP BY company

UNION ALL

SELECT
    'Country',
    country,
    COUNT(*)
FROM dbo.HotelBookings
WHERE country IS NULL OR LTRIM(RTRIM(country)) = ''
GROUP BY country

ORDER BY Column_Name
OPTION (MAXDOP 1);


-- Examine NULL, blank and placeholder values

SELECT
    COUNT(CASE WHEN country IS NULL THEN 1 END) AS Country_NULL,
    COUNT(CASE WHEN country = '' THEN 1 END) AS Country_Blank,
    COUNT(CASE WHEN agent IS NULL THEN 1 END) AS Agent_NULL,
    COUNT(CASE WHEN agent = '' THEN 1 END) AS Agent_Blank,
    COUNT(CASE WHEN company IS NULL THEN 1 END) AS Company_NULL,
    COUNT(CASE WHEN company = '' THEN 1 END) AS Company_Blank,
    COUNT(CASE WHEN children IS NULL THEN 1 END) AS Children_NULL,
    COUNT(CASE WHEN children = 'NA' THEN 1 END) AS Children_NA
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- =========================================================
-- 6. DATA CLEANING
-- =========================================================

-- Allow missing values in columns containing placeholders

ALTER TABLE dbo.HotelBookings
ALTER COLUMN country NVARCHAR(100) NULL;

ALTER TABLE dbo.HotelBookings
ALTER COLUMN agent NVARCHAR(100) NULL;

ALTER TABLE dbo.HotelBookings
ALTER COLUMN company NVARCHAR(100) NULL;

ALTER TABLE dbo.HotelBookings
ALTER COLUMN children NVARCHAR(100) NULL;
GO


-- Convert blank values and text placeholders to SQL NULL

UPDATE dbo.HotelBookings
SET
    country = NULLIF(NULLIF(LTRIM(RTRIM(country)), ''), 'NULL'),
    agent = NULLIF(NULLIF(LTRIM(RTRIM(agent)), ''), 'NULL'),
    company = NULLIF(NULLIF(LTRIM(RTRIM(company)), ''), 'NULL'),
    children = NULLIF(NULLIF(LTRIM(RTRIM(children)), ''), 'NA')
WHERE
    country IS NOT NULL
    OR agent IS NOT NULL
    OR company IS NOT NULL
    OR children IS NOT NULL;
GO


-- =========================================================
-- 7. POST-CLEANING VALIDATION
-- =========================================================

-- Verify remaining missing values

SELECT
    COUNT(*) AS Total_Records,
    COUNT(CASE WHEN country IS NULL THEN 1 END) AS Missing_Country,
    COUNT(CASE WHEN agent IS NULL THEN 1 END) AS Missing_Agent,
    COUNT(CASE WHEN company IS NULL THEN 1 END) AS Missing_Company,
    COUNT(CASE WHEN children IS NULL THEN 1 END) AS Missing_Children
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- =========================================================
-- 8. ADR ANOMALY AND OUTLIER INVESTIGATION
-- =========================================================

-- Identify negative ADR records

SELECT *
FROM dbo.HotelBookings
WHERE adr < 0;


-- Examine ADR distribution and unusual values

SELECT
    MIN(adr) AS Minimum_ADR,
    MAX(adr) AS Maximum_ADR,
    AVG(adr) AS Average_ADR,
    COUNT(CASE WHEN adr < 0 THEN 1 END) AS Negative_ADR_Count,
    COUNT(CASE WHEN adr = 0 THEN 1 END) AS Zero_ADR_Count
FROM dbo.HotelBookings
OPTION (MAXDOP 1);


-- Investigate the extreme ADR value

SELECT *
FROM dbo.HotelBookings
WHERE adr = 5400;


-- Assess bookings with ADR above 500

SELECT
    COUNT(*) AS High_ADR_Bookings,
    MIN(adr) AS Minimum_High_ADR,
    MAX(adr) AS Maximum_High_ADR,
    AVG(adr) AS Average_High_ADR
FROM dbo.HotelBookings
WHERE adr > 500;


-- Examine individual high ADR records

SELECT
    hotel,
    is_canceled,
    arrival_date_year,
    arrival_date_month,
    stays_in_weekend_nights,
    stays_in_week_nights,
    adults,
    children,
    market_segment,
    adr,
    reservation_status
FROM dbo.HotelBookings
WHERE adr > 500
ORDER BY adr DESC;


-- Group bookings into ADR ranges

SELECT
    CASE
        WHEN adr <= 100 THEN '0–100'
        WHEN adr <= 200 THEN '101–200'
        WHEN adr <= 300 THEN '201–300'
        WHEN adr <= 500 THEN '301–500'
        ELSE 'Above 500'
    END AS ADR_Range,
    COUNT(*) AS Booking_Count
FROM dbo.HotelBookings
WHERE adr >= 0
GROUP BY
    CASE
        WHEN adr <= 100 THEN '0–100'
        WHEN adr <= 200 THEN '101–200'
        WHEN adr <= 300 THEN '201–300'
        WHEN adr <= 500 THEN '301–500'
        ELSE 'Above 500'
    END
ORDER BY MIN(adr);


-- =========================================================
-- END OF SCRIPT 02
-- =========================================================