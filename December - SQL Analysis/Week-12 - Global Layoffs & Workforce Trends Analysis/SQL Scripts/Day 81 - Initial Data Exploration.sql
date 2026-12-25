USE GlobalLayoffsAnalysis;
GO

-- Day 81: Initial Data Exploration
-- Project: Global Layoffs & Workforce Trends Analysis
-- Dataset: Global Layoffs Dataset

-- 1. Total number of records

SELECT
    COUNT(*) AS Total_Records
FROM dbo.layoffs;



-- 2. Inspect table structure

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'layoffs'
ORDER BY ORDINAL_POSITION;



-- 3. Preview the first 10 records

SELECT TOP 10
    *
FROM dbo.layoffs;




-- 4. Check the date range

SELECT
    MIN(TRY_CONVERT(DATE, [date], 101)) AS Earliest_Layoff_Date,
    MAX(TRY_CONVERT(DATE, [date], 101)) AS Latest_Layoff_Date,
    COUNT(TRY_CONVERT(DATE, [date], 101)) AS Valid_Date_Records,
    COUNT(*) - COUNT(TRY_CONVERT(DATE, [date], 101)) AS Invalid_Or_Missing_Dates
FROM dbo.layoffs;



-- 5. Check missing values across all columns

SELECT
    COUNT(*) - COUNT(company) AS Missing_Company,
    COUNT(*) - COUNT(location) AS Missing_Location,
    COUNT(*) - COUNT(total_laid_off) AS Missing_Total_Laid_Off,
    COUNT(*) - COUNT(date) AS Missing_Date,
    COUNT(*) - COUNT(percentage_laid_off) AS Missing_Percentage,
    COUNT(*) - COUNT(industry) AS Missing_Industry,
    COUNT(*) - COUNT(source) AS Missing_Source,
    COUNT(*) - COUNT(stage) AS Missing_Stage,
    COUNT(*) - COUNT(funds_raised) AS Missing_Funds_Raised,
    COUNT(*) - COUNT(country) AS Missing_Country,
    COUNT(*) - COUNT(date_added) AS Missing_Date_Added
FROM dbo.layoffs;



-- 6. Check for exact duplicate records

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT CONCAT(
        company, '|',
        location, '|',
        total_laid_off, '|',
        date, '|',
        percentage_laid_off, '|',
        industry, '|',
        source, '|',
        stage, '|',
        funds_raised, '|',
        country, '|',
        date_added
    )) AS Distinct_Rows
FROM dbo.layoffs;



-- 7. Robust exact-duplicate check

WITH Duplicate_Check AS
(
    SELECT
        company,
        location,
        total_laid_off,
        [date],
        percentage_laid_off,
        industry,
        source,
        stage,
        funds_raised,
        country,
        date_added,
        COUNT(*) AS Occurrences
    FROM dbo.layoffs
    GROUP BY
        company,
        location,
        total_laid_off,
        [date],
        percentage_laid_off,
        industry,
        source,
        stage,
        funds_raised,
        country,
        date_added
)
SELECT
    SUM(Occurrences) AS Total_Records,
    COUNT(*) AS Distinct_Records,
    SUM(CASE WHEN Occurrences > 1
        THEN Occurrences - 1 ELSE 0 END) AS Duplicate_Records,
    SUM(CASE WHEN Occurrences > 1
        THEN 1 ELSE 0 END) AS Duplicate_Groups
FROM Duplicate_Check;



-- 8. Count distinct companies

SELECT
    COUNT(DISTINCT company) AS Unique_Companies
FROM dbo.layoffs;


-- 9. Count distinct industries

SELECT
    COUNT(DISTINCT industry) AS Unique_Industries
FROM dbo.layoffs;



-- 10. Count distinct countries

SELECT
    COUNT(DISTINCT country) AS Unique_Countries
FROM dbo.layoffs;




-- 11. Count distinct locations

SELECT
    COUNT(DISTINCT location) AS Unique_Locations
FROM dbo.layoffs;



-- 12. Examine total layoff figures

SELECT
    COUNT(total_laid_off) AS Available_Records,
    MIN(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Minimum_Layoffs,
    MAX(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Maximum_Layoffs,
    AVG(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Average_Layoffs,
    SUM(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Total_Layoffs
FROM dbo.layoffs;


-- 13. Validate total_laid_off numeric values

SELECT
    COUNT(total_laid_off) AS Non_Null_Values,
    COUNT(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Valid_Numeric_Values,
    COUNT(total_laid_off) -
    COUNT(TRY_CONVERT(DECIMAL(18,2), total_laid_off)) AS Invalid_Numeric_Values
FROM dbo.layoffs;



-- 14. Examine layoff percentages

SELECT
    COUNT(percentage_laid_off) AS Available_Records,
    MIN(TRY_CONVERT(DECIMAL(10,4), percentage_laid_off)) AS Minimum_Percentage,
    MAX(TRY_CONVERT(DECIMAL(10,4), percentage_laid_off)) AS Maximum_Percentage,
    AVG(TRY_CONVERT(DECIMAL(10,4), percentage_laid_off)) AS Average_Percentage
FROM dbo.layoffs;



-- 15. Validate percentage values

SELECT
    COUNT(percentage_laid_off) AS Non_Null_Values,
    COUNT(TRY_CONVERT(DECIMAL(10,4), percentage_laid_off)) AS Valid_Numeric_Values,
    COUNT(percentage_laid_off) -
    COUNT(TRY_CONVERT(DECIMAL(10,4), percentage_laid_off)) AS Invalid_Numeric_Values,
    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) < 0
          OR TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) > 1
        THEN 1 ELSE 0
    END) AS Values_Outside_Expected_Range
FROM dbo.layoffs;



-- 16. Count zero-percentage records

SELECT
    COUNT(*) AS Zero_Percentage_Records
FROM dbo.layoffs
WHERE TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) = 0;


-- 17. Inspect the zero-percentage record

SELECT
    company,
    location,
    total_laid_off,
    [date],
    percentage_laid_off,
    industry,
    country,
    stage
FROM dbo.layoffs
WHERE TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) = 0;




-- 18. Examine funding values

SELECT
    COUNT(funds_raised) AS Available_Records,
    MIN(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Minimum_Funding,
    MAX(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Maximum_Funding,
    AVG(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Average_Funding,
    SUM(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Total_Funding
FROM dbo.layoffs;



-- 19. Validate numeric funding values

SELECT
    COUNT(funds_raised) AS Non_Null_Values,
    COUNT(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Valid_Numeric_Values,
    COUNT(funds_raised) -
    COUNT(TRY_CONVERT(DECIMAL(18,2), funds_raised)) AS Invalid_Numeric_Values
FROM dbo.layoffs;



-- 20. Check zero and negative funding values

SELECT
    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) = 0
        THEN 1
    END) AS Zero_Funding_Records,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) < 0
        THEN 1
    END) AS Negative_Funding_Records
FROM dbo.layoffs;



-- 21. Examine funding distribution

SELECT
    COUNT(*) AS Total_Funded_Records,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) < 10 THEN 1 END) AS Below_10,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) BETWEEN 10 AND 100 THEN 1 END) AS Between_10_And_100,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) BETWEEN 100 AND 1000 THEN 1 END) AS Between_100_And_1000,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) BETWEEN 1000 AND 10000 THEN 1 END) AS Between_1000_And_10000,
    COUNT(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) > 10000 THEN 1 END) AS Above_10000
FROM dbo.layoffs
WHERE funds_raised IS NOT NULL;


-- 22. Inspect the 10 highest funding records

SELECT TOP 10
    company,
    funds_raised,
    industry,
    country,
    date
FROM dbo.layoffs
WHERE funds_raised IS NOT NULL
ORDER BY TRY_CONVERT(DECIMAL(18,2), funds_raised) DESC;



-- 23. Corrected funding distribution (non-overlapping ranges)

SELECT
    COUNT(*) AS Total_Funded_Records,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) < 10
        THEN 1 END) AS Below_10,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) >= 10
         AND TRY_CONVERT(DECIMAL(18,2), funds_raised) < 100
        THEN 1 END) AS From_10_To_Below_100,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) >= 100
         AND TRY_CONVERT(DECIMAL(18,2), funds_raised) < 1000
        THEN 1 END) AS From_100_To_Below_1000,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) >= 1000
         AND TRY_CONVERT(DECIMAL(18,2), funds_raised) <= 10000
        THEN 1 END) AS From_1000_To_10000,

    COUNT(CASE
        WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) > 10000
        THEN 1 END) AS Above_10000

FROM dbo.layoffs
WHERE funds_raised IS NOT NULL;


-- 25. Check companies with multiple funding values

WITH Company_Funding AS
(
    SELECT
        company,
        COUNT(DISTINCT funds_raised) AS Distinct_Funding_Values
    FROM dbo.layoffs
    WHERE funds_raised IS NOT NULL
    GROUP BY company
)
SELECT
    COUNT(*) AS Companies_With_Funding,
    COUNT(CASE
        WHEN Distinct_Funding_Values = 1 THEN 1
    END) AS Companies_With_One_Funding_Value,
    COUNT(CASE
        WHEN Distinct_Funding_Values > 1 THEN 1
    END) AS Companies_With_Multiple_Funding_Values
FROM Company_Funding;



-- 26. Recheck company funding consistency using numeric values

WITH Company_Funding AS
(
    SELECT
        company,
        COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), funds_raised))
            AS Distinct_Funding_Values
    FROM dbo.layoffs
    WHERE funds_raised IS NOT NULL
    GROUP BY company
)
SELECT
    COUNT(*) AS Companies_With_Funding,

    COUNT(CASE
        WHEN Distinct_Funding_Values = 1 THEN 1
    END) AS Companies_With_One_Funding_Value,

    COUNT(CASE
        WHEN Distinct_Funding_Values > 1 THEN 1
    END) AS Companies_With_Multiple_Funding_Values
FROM Company_Funding;



-- 27. Identify companies with multiple funding values

SELECT
    company,
    COUNT(*) AS Layoff_Records,
    COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), funds_raised))
        AS Distinct_Funding_Values,
    MIN(TRY_CONVERT(DECIMAL(18,2), funds_raised))
        AS Minimum_Funding,
    MAX(TRY_CONVERT(DECIMAL(18,2), funds_raised))
        AS Maximum_Funding
FROM dbo.layoffs
WHERE funds_raised IS NOT NULL
GROUP BY company
HAVING COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), funds_raised)) > 1
ORDER BY Distinct_Funding_Values DESC, Layoff_Records DESC;