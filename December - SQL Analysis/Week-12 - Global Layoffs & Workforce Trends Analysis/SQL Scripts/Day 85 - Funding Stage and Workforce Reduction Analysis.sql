SELECT
    COALESCE(stage, 'Unknown') AS Company_Stage,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs,
    MAX(total_laid_off) AS Largest_Layoff
FROM dbo.Layoffs_Cleaned
GROUP BY stage
ORDER BY Total_Layoffs DESC;



SELECT
    CASE
        WHEN stage IS NULL THEN 'NULL'
        WHEN LTRIM(RTRIM(stage)) = '' THEN 'Blank'
        ELSE stage
    END AS Stage_Value,
    COUNT(*) AS Total_Reports,
    COUNT(total_laid_off) AS Reports_With_Figures,
    SUM(total_laid_off) AS Total_Layoffs
FROM dbo.Layoffs_Cleaned
GROUP BY
    CASE
        WHEN stage IS NULL THEN 'NULL'
        WHEN LTRIM(RTRIM(stage)) = '' THEN 'Blank'
        ELSE stage
    END
ORDER BY Total_Reports DESC;



SELECT
    CASE
        WHEN stage IS NULL THEN 'NULL'
        WHEN LTRIM(RTRIM(stage)) = '' THEN 'Blank'
        ELSE stage
    END AS Company_Stage,
    COUNT(*) AS Total_Reports,
    COUNT(percentage_laid_off) AS Reports_With_Percentages,
    CAST(
        AVG(percentage_laid_off) * 100
        AS DECIMAL(10,2)
    ) AS Average_Workforce_Reduction,
    CAST(
        MAX(percentage_laid_off) * 100
        AS DECIMAL(10,2)
    ) AS Highest_Workforce_Reduction
FROM dbo.Layoffs_Cleaned
GROUP BY
    CASE
        WHEN stage IS NULL THEN 'NULL'
        WHEN LTRIM(RTRIM(stage)) = '' THEN 'Blank'
        ELSE stage
    END
ORDER BY Average_Workforce_Reduction DESC;



SELECT
    COALESCE(stage, 'NULL') AS Company_Stage,
    COUNT(*) AS Total_Reports,
    SUM(
        CASE
            WHEN percentage_laid_off = 1.0 THEN 1
            ELSE 0
        END
    ) AS Complete_Workforce_Reductions,
    CAST(
        SUM(
            CASE
                WHEN percentage_laid_off = 1.0 THEN 1
                ELSE 0
            END
        ) * 100.0 / NULLIF(COUNT(percentage_laid_off), 0)
        AS DECIMAL(10,2)
    ) AS Percentage_Of_Reported_Reductions
FROM dbo.Layoffs_Cleaned
GROUP BY stage
ORDER BY Complete_Workforce_Reductions DESC;



SELECT
    company,
    stage,
    COUNT(*) AS Complete_Reduction_Reports,
    SUM(total_laid_off) AS Total_Reported_Layoffs,
    MIN(date) AS First_Recorded_Date,
    MAX(date) AS Latest_Recorded_Date
FROM dbo.Layoffs_Cleaned
WHERE percentage_laid_off = 1.0
GROUP BY company, stage
ORDER BY Complete_Reduction_Reports DESC,
         Total_Reported_Layoffs DESC;



         SELECT
    COUNT(*) AS Complete_Reduction_Records,
    COUNT(DISTINCT company) AS Unique_Companies,
    COUNT(total_laid_off) AS Records_With_Layoff_Figures,
    SUM(total_laid_off) AS Total_Reported_Layoffs
FROM dbo.Layoffs_Cleaned
WHERE percentage_laid_off = 1.0;