USE GlobalLayoffsAnalysis;
GO

-- Day 82: Funding Data Investigation
-- Project: Global Layoffs & Workforce Trends Analysis

-- 1. Inspect funding values across selected companies

SELECT
    company,
    location,
    total_laid_off,
    [date],
    funds_raised,
    industry,
    country,
    source,
    stage
FROM dbo.layoffs
WHERE company IN ('Oda', 'WeWork', 'Amazon')
ORDER BY
    company,
    TRY_CONVERT(DECIMAL(18,2), funds_raised),
    TRY_CONVERT(DATE, [date], 101);




    -- 2. Identify potential repeated layoff events

SELECT
    LTRIM(RTRIM(company)) AS Company,
    location,
    [date],
    total_laid_off,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT source) AS Distinct_Sources
FROM dbo.layoffs
WHERE total_laid_off IS NOT NULL
GROUP BY
    LTRIM(RTRIM(company)),
    location,
    [date],
    total_laid_off
HAVING COUNT(*) > 1
ORDER BY Record_Count DESC, Company;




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
    date_added
FROM dbo.layoffs
WHERE
    (
        LTRIM(RTRIM(company)) = 'Oda'
        AND [date] = '11/1/2022'
    )
    OR
    (
        company = 'Beyond Meat'
        AND [date] = '10/14/2022'
    )
    OR
    (
        company = 'Cazoo'
        AND [date] = '6/7/2022'
    )
    OR
    (
        company = 'FNZ'
        AND [date] = '7/6/2023'
    )
ORDER BY company, source;



-- 4. Identify potential repeated events across different locations

SELECT
    LTRIM(RTRIM(company)) AS Company,
    [date],
    total_laid_off,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT location) AS Distinct_Locations,
    COUNT(DISTINCT source) AS Distinct_Sources
FROM dbo.layoffs
WHERE total_laid_off IS NOT NULL
GROUP BY
    LTRIM(RTRIM(company)),
    [date],
    total_laid_off
HAVING COUNT(*) > 1
ORDER BY Record_Count DESC, Company;





-- 5. Identify companies with different layoff figures on the same date

SELECT
    LTRIM(RTRIM(company)) AS Company,
    [date],
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Distinct_Layoff_Figures,
    MIN(TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Minimum_Layoffs,
    MAX(TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Maximum_Layoffs
FROM dbo.layoffs
GROUP BY
    LTRIM(RTRIM(company)),
    [date]
HAVING
    COUNT(*) > 1
    AND COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), total_laid_off)) > 1
ORDER BY Record_Count DESC, Company;



-- 6. Inspect companies with conflicting layoff figures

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
    date_added
FROM dbo.layoffs
WHERE
    (
        company = 'Oracle'
        AND [date] = '8/13/2025'
    )
    OR (
        company = 'Anodot'
        AND [date] = '7/6/2022'
    )
    OR (
        company = 'Bustle Digital Group'
        AND [date] = '4/3/2020'
    )
    OR (
        company = 'IronNet'
        AND [date] = '6/22/2022'
    )
    OR (
        company = 'Rapid'
        AND [date] = '4/25/2023'
    )
    OR (
        company = 'REE Automotive'
        AND [date] = '2/9/2023'
    )
    OR (
        company = 'Salesforce'
        AND [date] = '9/3/2025'
    )
    OR (
        company = 'Samsung'
        AND [date] = '7/19/2026'
    )
    OR (
        company = 'Sendy'
        AND [date] = '8/2/2022'
    )
    OR (
        company = 'StockX'
        AND [date] = '6/28/2022'
    )
ORDER BY company, source;



-- 7. Identify repeated sources with conflicting layoff figures

SELECT
    LTRIM(RTRIM(company)) AS Company,
    [date],
    source,
    COUNT(*) AS Record_Count,
    COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Distinct_Layoff_Figures,
    MIN(TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Minimum_Layoffs,
    MAX(TRY_CONVERT(DECIMAL(18,2), total_laid_off))
        AS Maximum_Layoffs
FROM dbo.layoffs
WHERE
    source IS NOT NULL
    AND total_laid_off IS NOT NULL
GROUP BY
    LTRIM(RTRIM(company)),
    [date],
    source
HAVING
    COUNT(*) > 1
    AND COUNT(DISTINCT TRY_CONVERT(DECIMAL(18,2), total_laid_off)) > 1
ORDER BY Record_Count DESC, Company;



-- 8. Identify company names affected by leading or trailing spaces

SELECT
    company AS Original_Company_Name,
    LTRIM(RTRIM(company)) AS Cleaned_Company_Name,
    LEN(company) AS Original_Length,
    LEN(LTRIM(RTRIM(company))) AS Cleaned_Length,
    COUNT(*) AS Record_Count
FROM dbo.layoffs
WHERE company <> LTRIM(RTRIM(company))
GROUP BY
    company,
    LTRIM(RTRIM(company))
ORDER BY Record_Count DESC;




-- 9. Detect leading and trailing spaces using byte lengths

SELECT DISTINCT
    company AS Original_Company_Name,
    LTRIM(RTRIM(company)) AS Cleaned_Company_Name,
    DATALENGTH(company) AS Original_Byte_Length,
    DATALENGTH(LTRIM(RTRIM(company))) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE
    DATALENGTH(company) <>
    DATALENGTH(LTRIM(RTRIM(company)))
ORDER BY Original_Company_Name;


SELECT
    COUNT(*) AS Affected_Records,
    COUNT(DISTINCT LTRIM(RTRIM(company))) AS Affected_Companies
FROM dbo.layoffs
WHERE DATALENGTH(company) <>
      DATALENGTH(LTRIM(RTRIM(company)));



      SELECT DISTINCT
    company AS Original_Company_Name,
    LTRIM(company) AS Cleaned_Company_Name,
    DATALENGTH(company) AS Original_Byte_Length,
    DATALENGTH(LTRIM(company)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(company) <>
      DATALENGTH(LTRIM(company))
ORDER BY Original_Company_Name;



SELECT DISTINCT
    location AS Original_Location,
    RTRIM(location) AS Cleaned_Location,
    DATALENGTH(location) AS Original_Byte_Length,
    DATALENGTH(RTRIM(location)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(location) <>
      DATALENGTH(RTRIM(location))
ORDER BY Original_Location;


SELECT DISTINCT
    location AS Original_Location,
    LTRIM(location) AS Cleaned_Location,
    DATALENGTH(location) AS Original_Byte_Length,
    DATALENGTH(LTRIM(location)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(location) <>
      DATALENGTH(LTRIM(location))
ORDER BY Original_Location;



SELECT DISTINCT
    industry AS Original_Industry,
    RTRIM(industry) AS Cleaned_Industry,
    DATALENGTH(industry) AS Original_Byte_Length,
    DATALENGTH(RTRIM(industry)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(industry) <>
      DATALENGTH(RTRIM(industry))
ORDER BY Original_Industry;



SELECT DISTINCT
    industry AS Original_Industry,
    LTRIM(industry) AS Cleaned_Industry,
    DATALENGTH(industry) AS Original_Byte_Length,
    DATALENGTH(LTRIM(industry)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(industry) <>
      DATALENGTH(LTRIM(industry))
ORDER BY Original_Industry;



SELECT DISTINCT
    country AS Original_Country,
    RTRIM(country) AS Cleaned_Country,
    DATALENGTH(country) AS Original_Byte_Length,
    DATALENGTH(RTRIM(country)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(country) <>
      DATALENGTH(RTRIM(country))
ORDER BY Original_Country;



SELECT DISTINCT
    country AS Original_Country,
    LTRIM(country) AS Cleaned_Country,
    DATALENGTH(country) AS Original_Byte_Length,
    DATALENGTH(LTRIM(country)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(country) <>
      DATALENGTH(LTRIM(country))
ORDER BY Original_Country;



SELECT DISTINCT
    source AS Original_Source,
    RTRIM(source) AS Cleaned_Source,
    DATALENGTH(source) AS Original_Byte_Length,
    DATALENGTH(RTRIM(source)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(source) <>
      DATALENGTH(RTRIM(source))
ORDER BY Original_Source;



SELECT
    COUNT(*) AS Affected_Records,
    COUNT(DISTINCT RTRIM(source)) AS Affected_Sources
FROM dbo.layoffs
WHERE DATALENGTH(source) <>
      DATALENGTH(RTRIM(source));



      SELECT DISTINCT
    source AS Original_Source,
    LTRIM(source) AS Cleaned_Source,
    DATALENGTH(source) AS Original_Byte_Length,
    DATALENGTH(LTRIM(source)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(source) <>
      DATALENGTH(LTRIM(source))
ORDER BY Original_Source;




SELECT DISTINCT
    stage AS Original_Stage,
    RTRIM(stage) AS Cleaned_Stage,
    DATALENGTH(stage) AS Original_Byte_Length,
    DATALENGTH(RTRIM(stage)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(stage) <>
      DATALENGTH(RTRIM(stage))
ORDER BY Original_Stage;



SELECT DISTINCT
    stage AS Original_Stage,
    LTRIM(stage) AS Cleaned_Stage,
    DATALENGTH(stage) AS Original_Byte_Length,
    DATALENGTH(LTRIM(stage)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(stage) <>
      DATALENGTH(LTRIM(stage))
ORDER BY Original_Stage;



SELECT DISTINCT
    date_added AS Original_Date_Added,
    RTRIM(date_added) AS Cleaned_Date_Added,
    DATALENGTH(date_added) AS Original_Byte_Length,
    DATALENGTH(RTRIM(date_added)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(date_added) <>
      DATALENGTH(RTRIM(date_added))
ORDER BY Original_Date_Added;



SELECT DISTINCT
    date_added AS Original_Date_Added,
    LTRIM(date_added) AS Cleaned_Date_Added,
    DATALENGTH(date_added) AS Original_Byte_Length,
    DATALENGTH(LTRIM(date_added)) AS Cleaned_Byte_Length
FROM dbo.layoffs
WHERE DATALENGTH(date_added) <>
      DATALENGTH(LTRIM(date_added))
ORDER BY Original_Date_Added;



-- 25. Identify company names with inconsistent capitalisation

SELECT
    LOWER(LTRIM(RTRIM(company))) AS Normalised_Company_Name,
    COUNT(DISTINCT LTRIM(RTRIM(company)) COLLATE Latin1_General_100_BIN2)
        AS Distinct_Name_Variations,
    COUNT(*) AS Total_Records
FROM dbo.layoffs
WHERE company IS NOT NULL
GROUP BY LOWER(LTRIM(RTRIM(company)))
HAVING COUNT(DISTINCT LTRIM(RTRIM(company)) COLLATE Latin1_General_100_BIN2) > 1
ORDER BY Distinct_Name_Variations DESC, Total_Records DESC;


-- 27. Count records affected by company-name inconsistencies

SELECT
    COUNT(*) AS Total_Affected_Records,
    COUNT(DISTINCT LTRIM(RTRIM(company))) AS Distinct_Company_Names
FROM dbo.layoffs
WHERE
    DATALENGTH(company) <> DATALENGTH(LTRIM(RTRIM(company)))
    OR LOWER(LTRIM(RTRIM(company))) IN
    (
        SELECT LOWER(LTRIM(RTRIM(company)))
        FROM dbo.layoffs
        WHERE company IS NOT NULL
        GROUP BY LOWER(LTRIM(RTRIM(company)))
        HAVING COUNT(
            DISTINCT LTRIM(RTRIM(company)) COLLATE Latin1_General_100_BIN2
        ) > 1
    );