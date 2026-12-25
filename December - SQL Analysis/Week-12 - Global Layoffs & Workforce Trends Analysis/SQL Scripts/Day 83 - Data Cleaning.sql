USE GlobalLayoffsAnalysis;
GO

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;



USE GlobalLayoffsAnalysis;
GO

SELECT *
INTO dbo.Layoffs_Staging
FROM dbo.layoffs
WHERE 1 = 0;


INSERT INTO dbo.Layoffs_Staging
SELECT *
FROM dbo.layoffs;




USE GlobalLayoffsAnalysis;
GO

SELECT 'Raw Table' AS Table_Name, COUNT(*) AS Total_Records
FROM dbo.layoffs

UNION ALL

SELECT 'Staging Table', COUNT(*)
FROM dbo.Layoffs_Staging;




USE GlobalLayoffsAnalysis;
GO

UPDATE dbo.Layoffs_Staging
SET
    company = LTRIM(RTRIM(company)),
    source = LTRIM(RTRIM(source))
WHERE
    DATALENGTH(company) <> DATALENGTH(LTRIM(RTRIM(company)))
    OR
    DATALENGTH(source) <> DATALENGTH(LTRIM(RTRIM(source)));


    USE GlobalLayoffsAnalysis;
GO

SELECT
    SUM(CASE
        WHEN DATALENGTH(company) <> DATALENGTH(LTRIM(RTRIM(company)))
        THEN 1 ELSE 0
    END) AS Company_Spacing_Issues,

    SUM(CASE
        WHEN DATALENGTH(source) <> DATALENGTH(LTRIM(RTRIM(source)))
        THEN 1 ELSE 0
    END) AS Source_Spacing_Issues,

    COUNT(*) AS Total_Records
FROM dbo.Layoffs_Staging;



SELECT
    LTRIM(RTRIM(company)) AS Company_Name,
    COUNT(*) AS Records,
    COUNT(DISTINCT company) AS Name_Variations
FROM dbo.Layoffs_Staging
GROUP BY LTRIM(RTRIM(company))
HAVING COUNT(DISTINCT company) > 1
ORDER BY Company_Name;


SELECT
    LTRIM(RTRIM(company)) AS Company_Name,
    COUNT(*) AS Records,
    COUNT(DISTINCT company COLLATE Latin1_General_100_BIN2) AS Name_Variations
FROM dbo.Layoffs_Staging
GROUP BY LTRIM(RTRIM(company))
HAVING COUNT(DISTINCT company COLLATE Latin1_General_100_BIN2) > 1
ORDER BY Company_Name;


SELECT DISTINCT
    LTRIM(RTRIM(company)) COLLATE Latin1_General_100_BIN2 AS Company_Name_Variation
FROM dbo.Layoffs_Staging
WHERE LTRIM(RTRIM(company)) IN (
    '7Shifts', 'AppGate', 'Character.AI', 'ClearCo',
    'FreshBooks', 'HubSpot', 'LOOP', 'MARA',
    'SalesLoft', 'TikTok', 'UIPath'
)
ORDER BY Company_Name_Variation;



USE GlobalLayoffsAnalysis;
GO

UPDATE dbo.Layoffs_Staging
SET company = CASE
    WHEN company COLLATE Latin1_General_100_BIN2 = '7shifts' THEN '7Shifts'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Appgate' THEN 'AppGate'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Character.ai' THEN 'Character.AI'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Clearco' THEN 'ClearCo'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Freshbooks' THEN 'FreshBooks'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Hubspot' THEN 'HubSpot'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Loop' THEN 'LOOP'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Mara' THEN 'MARA'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Salesloft' THEN 'SalesLoft'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'Tiktok' THEN 'TikTok'
    WHEN company COLLATE Latin1_General_100_BIN2 = 'UiPath' THEN 'UIPath'
    ELSE company
END
WHERE company COLLATE Latin1_General_100_BIN2 IN (
    '7shifts', 'Appgate', 'Character.ai', 'Clearco',
    'Freshbooks', 'Hubspot', 'Loop', 'Mara',
    'Salesloft', 'Tiktok', 'UiPath'
);



SELECT
    LTRIM(RTRIM(company)) AS Company_Name,
    COUNT(*) AS Records,
    COUNT(DISTINCT company COLLATE Latin1_General_100_BIN2) AS Name_Variations
FROM dbo.Layoffs_Staging
GROUP BY LTRIM(RTRIM(company))
HAVING
    COUNT(DISTINCT company COLLATE Latin1_General_100_BIN2) > 1
ORDER BY Company_Name;



SELECT COUNT(*) AS Missing_Company_Names
FROM dbo.Layoffs_Staging
WHERE company IS NULL OR LTRIM(RTRIM(company)) = '';



SELECT
    SUM(CASE WHEN location IS NULL OR LTRIM(RTRIM(location)) = '' THEN 1 ELSE 0 END) AS Missing_Location,
    SUM(CASE WHEN total_laid_off IS NULL OR LTRIM(RTRIM(total_laid_off)) = '' THEN 1 ELSE 0 END) AS Missing_Total_Laid_Off,
    SUM(CASE WHEN date IS NULL OR LTRIM(RTRIM(date)) = '' THEN 1 ELSE 0 END) AS Missing_Date,
    SUM(CASE WHEN percentage_laid_off IS NULL OR LTRIM(RTRIM(percentage_laid_off)) = '' THEN 1 ELSE 0 END) AS Missing_Percentage,
    SUM(CASE WHEN industry IS NULL OR LTRIM(RTRIM(industry)) = '' THEN 1 ELSE 0 END) AS Missing_Industry,
    SUM(CASE WHEN source IS NULL OR LTRIM(RTRIM(source)) = '' THEN 1 ELSE 0 END) AS Missing_Source,
    SUM(CASE WHEN stage IS NULL OR LTRIM(RTRIM(stage)) = '' THEN 1 ELSE 0 END) AS Missing_Stage,
    SUM(CASE WHEN funds_raised IS NULL OR LTRIM(RTRIM(funds_raised)) = '' THEN 1 ELSE 0 END) AS Missing_Funds_Raised,
    SUM(CASE WHEN country IS NULL OR LTRIM(RTRIM(country)) = '' THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN date_added IS NULL OR LTRIM(RTRIM(date_added)) = '' THEN 1 ELSE 0 END) AS Missing_Date_Added
FROM dbo.Layoffs_Staging;


SELECT *
FROM dbo.Layoffs_Staging
WHERE industry IS NULL OR LTRIM(RTRIM(industry)) = '';


SELECT *
FROM dbo.Layoffs_Staging
WHERE source IS NULL OR LTRIM(RTRIM(source)) = '';


UPDATE dbo.Layoffs_Staging
SET source = CASE
    WHEN company = 'N-able Technologies'
        THEN 'https://www.crn.com/news/managed-services/n-able-slashes-jobs-amid-restructuring-this-decision-is-never-easy-to-make'
    WHEN company = 'Tapas Media'
        THEN 'https://www.comicsbeat.com/major-layoffs-and-reported-new-direction-at-tapas-media/'
END
WHERE company IN ('N-able Technologies', 'Tapas Media')
AND source IS NULL;


SELECT
    COUNT(*) AS Remaining_Missing_Sources
FROM dbo.Layoffs_Staging
WHERE source IS NULL OR LTRIM(RTRIM(source)) = '';

SELECT company, date, location
FROM dbo.Layoffs_Staging
WHERE source IS NULL OR LTRIM(RTRIM(source)) = '';


SELECT *
FROM dbo.Layoffs_Staging
WHERE location IS NULL OR LTRIM(RTRIM(location)) = '';


UPDATE dbo.Layoffs_Staging
SET location = 'SF Bay Area'
WHERE company = 'Product Hunt'
AND location IS NULL;



SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,2), total_laid_off) IS NULL
        AND total_laid_off IS NOT NULL THEN 1 ELSE 0 END) AS Invalid_Layoff_Values,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) IS NULL
        AND percentage_laid_off IS NOT NULL THEN 1 ELSE 0 END) AS Invalid_Percentage_Values,

    SUM(CASE WHEN TRY_CONVERT(DECIMAL(18,2), funds_raised) IS NULL
        AND funds_raised IS NOT NULL THEN 1 ELSE 0 END) AS Invalid_Funding_Values,

    SUM(CASE WHEN TRY_CONVERT(DATE, date, 101) IS NULL
        AND date IS NOT NULL THEN 1 ELSE 0 END) AS Invalid_Dates,

    SUM(CASE WHEN TRY_CONVERT(DATE, date_added, 101) IS NULL
        AND date_added IS NOT NULL THEN 1 ELSE 0 END) AS Invalid_Date_Added

FROM dbo.Layoffs_Staging;



SELECT *
INTO dbo.Layoffs_Cleaned
FROM (
    SELECT
        company,
        location,
        TRY_CONVERT(DECIMAL(18,2), total_laid_off) AS total_laid_off,
        TRY_CONVERT(DATE, date, 101) AS date,
        TRY_CONVERT(DECIMAL(10,4), percentage_laid_off) AS percentage_laid_off,
        industry,
        source,
        stage,
        TRY_CONVERT(DECIMAL(18,2), funds_raised) AS funds_raised,
        country,
        TRY_CONVERT(DATE, date_added, 101) AS date_added
    FROM dbo.Layoffs_Staging
) AS Cleaned;



SELECT
    c.name AS Column_Name,
    TYPE_NAME(c.user_type_id) AS Data_Type
FROM sys.columns c
WHERE c.object_id = OBJECT_ID('dbo.Layoffs_Cleaned')
ORDER BY c.column_id;

SELECT COUNT(*) AS Cleaned_Records
FROM dbo.Layoffs_Cleaned;



SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT company) AS Unique_Companies,

    SUM(CASE WHEN total_laid_off IS NULL THEN 1 ELSE 0 END) AS Missing_Layoff_Values,
    SUM(CASE WHEN percentage_laid_off IS NULL THEN 1 ELSE 0 END) AS Missing_Percentages,
    SUM(CASE WHEN funds_raised IS NULL THEN 1 ELSE 0 END) AS Missing_Funding,

    SUM(CASE WHEN date IS NULL THEN 1 ELSE 0 END) AS Missing_Dates,
    SUM(CASE WHEN date_added IS NULL THEN 1 ELSE 0 END) AS Missing_Date_Added,

    SUM(CASE WHEN location IS NULL THEN 1 ELSE 0 END) AS Missing_Locations,
    SUM(CASE WHEN industry IS NULL THEN 1 ELSE 0 END) AS Missing_Industries,
    SUM(CASE WHEN source IS NULL THEN 1 ELSE 0 END) AS Missing_Sources,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS Missing_Countries

FROM dbo.Layoffs_Cleaned;


SELECT 'Raw' AS Table_Name, COUNT(*) AS Total_Records
FROM dbo.layoffs

UNION ALL

SELECT 'Staging', COUNT(*)
FROM dbo.Layoffs_Staging

UNION ALL

SELECT 'Cleaned', COUNT(*)
FROM dbo.Layoffs_Cleaned;