SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT company) AS Unique_Companies,
    COUNT(DISTINCT industry) AS Unique_Industries,
    COUNT(DISTINCT country) AS Unique_Countries,

    COUNT(total_laid_off) AS Records_With_Layoff_Figures,
    SUM(total_laid_off) AS Total_Reported_Layoffs,
    AVG(total_laid_off) AS Average_Layoffs_Per_Report,

    COUNT(percentage_laid_off) AS Records_With_Percentages,
    AVG(percentage_laid_off) * 100 AS Average_Workforce_Reduction,

    SUM(
        CASE
            WHEN percentage_laid_off = 1.0 THEN 1
            ELSE 0
        END
    ) AS Complete_Workforce_Reductions,

    MIN(date) AS Earliest_Report,
    MAX(date) AS Latest_Report

FROM dbo.Layoffs_Cleaned;