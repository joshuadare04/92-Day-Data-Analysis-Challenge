SELECT
    COUNT(*) AS Total_Records,
    COUNT(total_laid_off) AS Records_With_Layoff_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs,
    MIN(total_laid_off) AS Minimum_Layoffs,
    MAX(total_laid_off) AS Maximum_Layoffs,
    MIN(date) AS Earliest_Layoff_Date,
    MAX(date) AS Latest_Layoff_Date
FROM dbo.Layoffs_Cleaned;



SELECT
    YEAR(date) AS Layoff_Year,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY YEAR(date)
ORDER BY Layoff_Year;



SELECT
    COALESCE(industry, 'Unknown') AS Industry,
    COUNT(*) AS Total_Reports,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY industry
ORDER BY Total_Layoffs DESC;



SELECT TOP 20
    company,
    industry,
    location,
    total_laid_off,
    percentage_laid_off,
    date,
    source
FROM dbo.Layoffs_Cleaned
WHERE total_laid_off IS NOT NULL
ORDER BY total_laid_off DESC;


SELECT
    CASE
        WHEN industry IS NULL OR LTRIM(RTRIM(industry)) = ''
            THEN 'Missing Industry'
        ELSE 'Industry Available'
    END AS Industry_Status,
    COUNT(*) AS Total_Records,
    COUNT(total_laid_off) AS Records_With_Layoff_Figures,
    SUM(total_laid_off) AS Total_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY
    CASE
        WHEN industry IS NULL OR LTRIM(RTRIM(industry)) = ''
            THEN 'Missing Industry'
        ELSE 'Industry Available'
    END;



    SELECT
    company,
    location,
    total_laid_off,
    percentage_laid_off,
    date,
    source
FROM dbo.Layoffs_Cleaned
WHERE company = 'Intel'
ORDER BY date;



SELECT TOP 10
    company,
    COUNT(*) AS Total_Reports,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs,
    MIN(date) AS First_Recorded_Layoff,
    MAX(date) AS Latest_Recorded_Layoff
FROM dbo.Layoffs_Cleaned
WHERE total_laid_off IS NOT NULL
GROUP BY company
ORDER BY Total_Layoffs DESC;



SELECT
    industry,
    COUNT(DISTINCT company) AS Companies,
    COUNT(*) AS Total_Reports,
    SUM(total_laid_off) AS Total_Layoffs
FROM dbo.Layoffs_Cleaned
WHERE company IN (
    'Amazon',
    'Intel',
    'Meta',
    'Microsoft',
    'Dell',
    'Oracle',
    'Cisco',
    'Salesforce',
    'Tesla',
    'Google'
)
GROUP BY industry
ORDER BY Total_Layoffs DESC;



WITH IndustryCompanyTotals AS (
    SELECT
        industry,
        company,
        SUM(total_laid_off) AS Total_Layoffs,
        COUNT(*) AS Total_Reports
    FROM dbo.Layoffs_Cleaned
    WHERE total_laid_off IS NOT NULL
    GROUP BY industry, company
),
RankedCompanies AS (
    SELECT
        industry,
        company,
        Total_Layoffs,
        Total_Reports,
        RANK() OVER (
            PARTITION BY industry
            ORDER BY Total_Layoffs DESC
        ) AS Company_Rank
    FROM IndustryCompanyTotals
)
SELECT
    industry,
    company,
    Total_Layoffs,
    Total_Reports
FROM RankedCompanies
WHERE Company_Rank = 1
ORDER BY Total_Layoffs DESC;



SELECT
    company,
    industry,
    location,
    total_laid_off,
    percentage_laid_off,
    date,
    source
FROM dbo.Layoffs_Cleaned
WHERE company IN (
    'Amazon',
    'Intel',
    'Meta',
    'Microsoft',
    'Cisco',
    'Salesforce',
    'Tesla',
    'Philips',
    'Flink',
    'Block'
)
ORDER BY company, date;




SELECT
    YEAR(date) AS Layoff_Year,
    MONTH(date) AS Layoff_Month,
    DATENAME(MONTH, date) AS Month_Name,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY
    YEAR(date),
    MONTH(date),
    DATENAME(MONTH, date)
ORDER BY
    Layoff_Year,
    Layoff_Month;


    SELECT
    MONTH(date) AS Month_Number,
    DATENAME(MONTH, date) AS Month_Name,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY
    MONTH(date),
    DATENAME(MONTH, date)
ORDER BY
    Month_Number;


SELECT TOP 20
    company,
    industry,
    location,
    total_laid_off,
    percentage_laid_off,
    date,
    source
FROM dbo.Layoffs_Cleaned
WHERE MONTH(date) = 1
    AND total_laid_off IS NOT NULL
ORDER BY total_laid_off DESC;



WITH RankedJanuaryLayoffs AS (
    SELECT
        company,
        total_laid_off,
        date,
        ROW_NUMBER() OVER (
            ORDER BY total_laid_off DESC
        ) AS Record_Rank
    FROM dbo.Layoffs_Cleaned
    WHERE MONTH(date) = 1
      AND total_laid_off IS NOT NULL
)
SELECT
    COUNT(*) AS Top_5_Records,
    SUM(total_laid_off) AS Top_5_Layoffs,
    (SELECT SUM(total_laid_off)
     FROM dbo.Layoffs_Cleaned
     WHERE MONTH(date) = 1) AS January_Total,
    CAST(
        SUM(total_laid_off) * 100.0 /
        (SELECT SUM(total_laid_off)
         FROM dbo.Layoffs_Cleaned
         WHERE MONTH(date) = 1)
        AS DECIMAL(10,2)
    ) AS Percentage_Of_January_Total
FROM RankedJanuaryLayoffs
WHERE Record_Rank <= 5;


SELECT
    YEAR(date) AS Layoff_Year,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
WHERE MONTH(date) = 1
GROUP BY YEAR(date)
ORDER BY Layoff_Year;



SELECT
    company,
    industry,
    COUNT(*) AS Total_Reports,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
WHERE YEAR(date) = 2023
    AND MONTH(date) = 1
    AND total_laid_off IS NOT NULL
GROUP BY company, industry
ORDER BY Total_Layoffs DESC;


SELECT
    COALESCE(industry, 'Unknown') AS Industry,
    COUNT(DISTINCT company) AS Companies,
    COUNT(*) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    CAST(
        SUM(total_laid_off) * 100.0 /
        SUM(SUM(total_laid_off)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage_Of_Total
FROM dbo.Layoffs_Cleaned
WHERE YEAR(date) = 2023
    AND MONTH(date) = 1
    AND total_laid_off IS NOT NULL
GROUP BY industry
ORDER BY Total_Layoffs DESC;


SELECT
    COALESCE(industry, 'Unknown') AS Industry,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs,
    MAX(total_laid_off) AS Largest_Layoff
FROM dbo.Layoffs_Cleaned
GROUP BY industry
ORDER BY Average_Layoffs DESC;



WITH IndustryMetrics AS (
    SELECT
        industry,
        total_laid_off,
        AVG(total_laid_off) OVER (
            PARTITION BY industry
        ) AS Average_Layoffs,
        PERCENTILE_CONT(0.5) WITHIN GROUP (
            ORDER BY total_laid_off
        ) OVER (
            PARTITION BY industry
        ) AS Median_Layoffs,
        MAX(total_laid_off) OVER (
            PARTITION BY industry
        ) AS Largest_Layoff,
        ROW_NUMBER() OVER (
            PARTITION BY industry
            ORDER BY total_laid_off
        ) AS Row_Num
    FROM dbo.Layoffs_Cleaned
    WHERE total_laid_off IS NOT NULL
)
SELECT
    COALESCE(industry, 'Unknown') AS Industry,
    CAST(Average_Layoffs AS DECIMAL(18,2)) AS Average_Layoffs,
    CAST(Median_Layoffs AS DECIMAL(18,2)) AS Median_Layoffs,
    Largest_Layoff
FROM IndustryMetrics
WHERE Row_Num = 1
ORDER BY Average_Layoffs DESC;


WITH CompanyIndustry AS (
    SELECT
        industry,
        company,
        COUNT(total_laid_off) AS Reports_With_Figures,
        SUM(total_laid_off) AS Total_Layoffs
    FROM dbo.Layoffs_Cleaned
    WHERE total_laid_off IS NOT NULL
    GROUP BY industry, company
),
RankedCompanies AS (
    SELECT
        industry,
        company,
        Reports_With_Figures,
        Total_Layoffs,
        SUM(Total_Layoffs) OVER (
            PARTITION BY industry
        ) AS Industry_Total,
        ROW_NUMBER() OVER (
            PARTITION BY industry
            ORDER BY Total_Layoffs DESC
        ) AS Company_Rank
    FROM CompanyIndustry
)
SELECT
    COALESCE(industry, 'Unknown') AS Industry,
    company,
    Reports_With_Figures,
    Total_Layoffs,
    CAST(
        Total_Layoffs * 100.0 / Industry_Total
        AS DECIMAL(10,2)
    ) AS Percentage_Of_Industry_Total
FROM RankedCompanies
WHERE Company_Rank <= 3
ORDER BY Industry, Company_Rank;



WITH CompanyTotals AS (
    SELECT
        industry,
        company,
        SUM(total_laid_off) AS Total_Layoffs
    FROM dbo.Layoffs_Cleaned
    WHERE total_laid_off IS NOT NULL
    GROUP BY industry, company
),
RankedCompanies AS (
    SELECT
        industry,
        company,
        Total_Layoffs,
        ROW_NUMBER() OVER (
            PARTITION BY industry
            ORDER BY Total_Layoffs DESC
        ) AS Company_Rank
    FROM CompanyTotals
),
IndustryTotals AS (
    SELECT
        industry,
        SUM(total_laid_off) AS Industry_Total
    FROM dbo.Layoffs_Cleaned
    GROUP BY industry
)
SELECT
    COALESCE(r.industry, 'Unknown') AS Industry,
    COUNT(*) AS Companies_In_Top_Three,
    SUM(r.Total_Layoffs) AS Top_Three_Layoffs,
    MAX(i.Industry_Total) AS Industry_Total,
    CAST(
        SUM(r.Total_Layoffs) * 100.0 /
        MAX(i.Industry_Total)
        AS DECIMAL(10,2)
    ) AS Top_Three_Share
FROM RankedCompanies r
JOIN IndustryTotals i
    ON r.industry = i.industry
WHERE r.Company_Rank <= 3
GROUP BY r.industry
ORDER BY Top_Three_Share DESC;


SELECT TOP 20
    country,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY country
ORDER BY Total_Layoffs DESC;




SELECT TOP 20
    country,
    COUNT(*) AS Total_Reports,
    SUM(total_laid_off) AS Total_Layoffs,
    CAST(
        SUM(total_laid_off) * 100.0 /
        SUM(SUM(total_laid_off)) OVER ()
        AS DECIMAL(10,2)
    ) AS Percentage_Of_Global_Total
FROM dbo.Layoffs_Cleaned
GROUP BY country
ORDER BY Total_Layoffs DESC;