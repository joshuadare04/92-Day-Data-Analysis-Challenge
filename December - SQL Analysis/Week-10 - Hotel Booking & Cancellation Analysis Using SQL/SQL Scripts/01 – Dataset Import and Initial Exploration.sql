USE HotelBookingAnalysis;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

-- =============================================
-- HOTEL BOOKINGS DATA RECOVERY
-- DATE: 11 DECEMBER 2026
-- =============================================

DECLARE @CurrentRecords BIGINT;
DECLARE @BackupRecords BIGINT;
DECLARE @RemainingRecords BIGINT;

-- =============================================
-- STEP 1: VERIFY EXISTING BACKUP
-- =============================================

IF OBJECT_ID('dbo.HotelBookings_Backup_20261211', 'U') IS NULL
BEGIN
    THROW 50001, 'Backup table not found. Recovery stopped.', 1;
END;

SELECT
    @BackupRecords = COUNT_BIG(*)
FROM dbo.HotelBookings_Backup_20261211;

SELECT
    @CurrentRecords = COUNT_BIG(*)
FROM dbo.HotelBookings;

IF @BackupRecords <> 238780
BEGIN
    THROW 50002, 'Backup record count is not 238780. Recovery stopped.', 1;
END;

IF @CurrentRecords <> 238780
BEGIN
    THROW 50003, 'Current table record count is not 238780. Recovery stopped.', 1;
END;

SELECT
    @CurrentRecords AS Current_Records,
    @BackupRecords AS Backup_Records,
    'Pre-recovery checks passed' AS Status;


-- =============================================
-- STEP 2: REMOVE SECOND-IMPORT COPIES
-- =============================================

BEGIN TRY

    BEGIN TRANSACTION;

    ;WITH RankedBookings AS
    (
        SELECT
            ROW_NUMBER() OVER
            (
                PARTITION BY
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
                    NULLIF(children, 'NA'),
                    babies,
                    meal,
                    NULLIF(country, 'NULL'),
                    market_segment,
                    distribution_channel,
                    is_repeated_guest,
                    previous_cancellations,
                    previous_bookings_not_canceled,
                    reserved_room_type,
                    assigned_room_type,
                    booking_changes,
                    deposit_type,
                    NULLIF(agent, 'NULL'),
                    NULLIF(company, 'NULL'),
                    days_in_waiting_list,
                    customer_type,
                    adr,
                    required_car_parking_spaces,
                    total_of_special_requests,
                    reservation_status,
                    reservation_status_date
                ORDER BY (SELECT NULL)
            ) AS RowNum,

            COUNT_BIG(*) OVER
            (
                PARTITION BY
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
                    NULLIF(children, 'NA'),
                    babies,
                    meal,
                    NULLIF(country, 'NULL'),
                    market_segment,
                    distribution_channel,
                    is_repeated_guest,
                    previous_cancellations,
                    previous_bookings_not_canceled,
                    reserved_room_type,
                    assigned_room_type,
                    booking_changes,
                    deposit_type,
                    NULLIF(agent, 'NULL'),
                    NULLIF(company, 'NULL'),
                    days_in_waiting_list,
                    customer_type,
                    adr,
                    required_car_parking_spaces,
                    total_of_special_requests,
                    reservation_status,
                    reservation_status_date
            ) AS Copies

        FROM dbo.HotelBookings
    )

    DELETE FROM RankedBookings
    WHERE RowNum > Copies / 2
    OPTION (MAXDOP 1);


    -- =============================================
    -- STEP 3: VERIFY FINAL RECORD COUNT
    -- =============================================

    SELECT
        @RemainingRecords = COUNT_BIG(*)
    FROM dbo.HotelBookings;

    IF @RemainingRecords <> 119390
    BEGIN
        THROW 50004, 'Final record count is not 119390. Recovery will be rolled back.', 1;
    END;


    -- =============================================
    -- STEP 4: COMMIT RECOVERY
    -- =============================================

    COMMIT TRANSACTION;

    SELECT
        @RemainingRecords AS Restored_Total_Records,
        'Recovery successful' AS Recovery_Status;


END TRY

BEGIN CATCH

    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK TRANSACTION;
    END;

    SELECT
        ERROR_NUMBER() AS Error_Number,
        ERROR_MESSAGE() AS Error_Message,
        'Recovery rolled back. Original data preserved.' AS Recovery_Status;

END CATCH;
GO






USE HotelBookingAnalysis;
GO

SELECT
    'Current Table' AS Table_Name,
    COUNT_BIG(*) AS Total_Records
FROM dbo.HotelBookings

UNION ALL

SELECT
    'Backup Table' AS Table_Name,
    COUNT_BIG(*) AS Total_Records
FROM dbo.HotelBookings_Backup_20261211;
GO





USE HotelBookingAnalysis;
GO

-- 1. Total records and columns

SELECT
    (SELECT COUNT(*) FROM dbo.HotelBookings) AS Total_Records,
    (SELECT COUNT(*)
     FROM INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_NAME = 'HotelBookings'
       AND TABLE_SCHEMA = 'dbo') AS Total_Columns;


-- 2. Booking distribution by hotel

SELECT
    hotel,
    COUNT(*) AS Total_Bookings
FROM dbo.HotelBookings
GROUP BY hotel;


-- 3. Cancellation distribution

SELECT
    is_canceled,
    COUNT(*) AS Total_Bookings
FROM dbo.HotelBookings
GROUP BY is_canceled;


-- 4. Missing values after cleaning

SELECT
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN agent IS NULL THEN 1 ELSE 0 END) AS Missing_Agent,
    SUM(CASE WHEN company IS NULL THEN 1 ELSE 0 END) AS Missing_Company,
    SUM(CASE WHEN children IS NULL THEN 1 ELSE 0 END) AS Missing_Children
FROM dbo.HotelBookings;
GO





USE HotelBookingAnalysis;
GO

SELECT
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END)
        AS Country_NULL,

    SUM(CASE WHEN country = 'NULL' THEN 1 ELSE 0 END)
        AS Country_Text_NULL,

    SUM(CASE WHEN agent IS NULL THEN 1 ELSE 0 END)
        AS Agent_NULL,

    SUM(CASE WHEN agent = 'NULL' THEN 1 ELSE 0 END)
        AS Agent_Text_NULL,

    SUM(CASE WHEN company IS NULL THEN 1 ELSE 0 END)
        AS Company_NULL,

    SUM(CASE WHEN company = 'NULL' THEN 1 ELSE 0 END)
        AS Company_Text_NULL,

    SUM(CASE WHEN children IS NULL THEN 1 ELSE 0 END)
        AS Children_NULL,

    SUM(CASE WHEN children = 'NA' THEN 1 ELSE 0 END)
        AS Children_Text_NA

FROM dbo.HotelBookings;
GO




USE HotelBookingAnalysis;
GO

UPDATE dbo.HotelBookings
SET
    country = NULLIF(country, 'NULL'),
    agent = NULLIF(agent, 'NULL'),
    company = NULLIF(company, 'NULL'),
    children = NULLIF(children, 'NA')
WHERE
    country = 'NULL'
    OR agent = 'NULL'
    OR company = 'NULL'
    OR children = 'NA';
GO




USE HotelBookingAnalysis;
GO

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END)
        AS Missing_Country,

    SUM(CASE WHEN agent IS NULL THEN 1 ELSE 0 END)
        AS Missing_Agent,

    SUM(CASE WHEN company IS NULL THEN 1 ELSE 0 END)
        AS Missing_Company,

    SUM(CASE WHEN children IS NULL THEN 1 ELSE 0 END)
        AS Missing_Children,

    SUM(CASE WHEN country = 'NULL'
        OR agent = 'NULL'
        OR company = 'NULL'
        OR children = 'NA'
        THEN 1 ELSE 0 END) AS Remaining_Placeholders

FROM dbo.HotelBookings;
GO