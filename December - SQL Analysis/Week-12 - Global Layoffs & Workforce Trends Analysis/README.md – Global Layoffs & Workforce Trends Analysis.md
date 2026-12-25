# Global Layoffs & Workforce Trends Analysis Using SQL Server

## Project Overview

This project explores global layoff trends across companies, industries and countries using Microsoft SQL Server.

The analysis covers reported layoffs from March 2020 to November 2026, with a focus on understanding how workforce reductions have changed over time, which industries and companies recorded the highest figures, and how layoffs varied across geographical locations and company funding stages.

The project also covers data exploration, quality assessment, data cleaning and validation before moving into the analysis.

## Project Objectives

The main objectives of this project were to:

- Assess the structure and quality of the dataset.
- Identify missing values, duplicates and inconsistencies.
- Clean and standardise the data while preserving the original dataset.
- Analyse annual and monthly layoff trends.
- Identify industries and companies with the highest reported layoffs.
- Examine the geographical distribution of layoffs.
- Investigate reported layoffs and workforce reductions across funding stages.
- Identify companies with reported 100% workforce reductions.
- Derive meaningful insights from the analysis.

## Tools and Technologies

- **Microsoft SQL Server:** Data storage, exploration, cleaning and analysis.
- **SQL Server Management Studio (SSMS):** Writing and executing SQL queries.
- **GitHub:** Project version control and documentation.

## Dataset Overview

The dataset was sourced from the Global Layoffs dataset on Kaggle.

| Metric | Value |
|---|---:|
| Total Records | 4,675 |
| Total Columns | 11 |
| Unique Companies | 3,000 |
| Unique Industries | 30 |
| Unique Countries | 67 |
| Unique Locations | 274 |
| Earliest Recorded Date | 11 March 2020 |
| Latest Recorded Date | 11 November 2026 |

The dataset contains information on company names, industries, locations, layoff dates, reported employees affected, workforce reduction percentages, funding stages and funds raised.

## Project Structure

The repository is organised into the following sections:

- **Data:** Source dataset used for the analysis.
- **SQL Scripts:** SQL queries organised by project day, covering exploration, investigation, cleaning, analysis and final validation.
- **Documentation:** Daily project documentation from Day 81 to Day 85, alongside the final project documentation.

## Project Workflow

The project was completed in stages over several days.

| Day | Activity | Description |
|---|---|---|
| Day 81 | Initial Data Exploration | Examined the dataset structure, missing values, numerical columns and general data quality. |
| Day 82 | Funding Data Investigation | Investigated repeated records, inconsistent company names, funding values and potential reporting discrepancies. |
| Day 83 | Data Cleaning | Standardised company names, handled recoverable missing values, corrected data types and created a cleaned table. |
| Day 84 | Layoff Trends Analysis | Examined annual and monthly trends, industry and company performance, and geographical distribution. |
| Day 85 | Funding Stage and Workforce Reduction Analysis | Investigated layoff patterns across funding stages and identified complete workforce reduction reports. |
| Day 86 | Final Review and Validation | Consolidated the findings, reviewed the project limitations and performed final validation checks. |

## Key Findings

### 1. Overall Layoff Statistics

- 947,449 total reported layoffs across 3,048 records with numerical layoff figures.
- Average of approximately 311 reported layoffs per record.
- Largest reported layoff figure: 22,000.

### 2. Annual Trends

- 2023 recorded the highest cumulative layoffs, with 265,660.
- 2026 recorded the highest average layoffs per report, at approximately 561, although the year only covers records up to 11 November.

### 3. Industry Analysis

- Other recorded the highest cumulative layoffs, with 117,095.
- Retail followed with 110,158.
- Hardware recorded the highest average layoffs per report, at approximately 1,699.

### 4. Company Analysis

- Amazon recorded the highest cumulative reported layoffs, with 59,810.
- Intel followed with 43,167.
- The ten companies with the highest cumulative figures accounted for approximately 29.92% of all reported layoffs.

### 5. Geographical Analysis

- The United States accounted for approximately 70.72% of all reported layoffs.
- India ranked second, accounting for approximately 7.38%.
- The top five countries accounted for approximately 86.48% of the total.

### 6. Funding Stage Analysis

- Post-IPO companies accounted for approximately 62.93% of all reported layoffs.
- Seed-stage companies recorded the highest average workforce reduction percentage, at 84.20%.
- Series A companies followed with an average of 48.07%.

### 7. Complete Workforce Reductions

- 381 reports indicated complete workforce reductions (100%).
- These reports involved 379 unique companies.
- Only 88 reports contained numerical layoff figures, with a combined total of 17,899 reported layoffs.

## Recommendations

Based on the findings:

1. Organisations should monitor industry-level workforce trends to identify areas experiencing significant workforce disruption.
2. Industry-level layoff figures should be examined alongside individual company contributions to understand concentration patterns.
3. Early-stage companies may benefit from stronger financial planning and workforce management, considering the high average reduction percentages recorded among Seed and Series A companies.
4. More complete and consistent layoff reporting would improve the reliability of workforce trend analysis.
5. Both absolute layoff figures and workforce reduction percentages should be considered when assessing the scale of workforce changes.

## Project Limitations

- A significant number of records lacked numerical layoff figures or workforce reduction percentages.
- Some companies had multiple reports relating to similar events. These were investigated rather than automatically removed.
- The dataset reflects available reported events and may not capture every layoff occurrence.
- The 2026 figures cover only part of the year.
- The units associated with the funds raised column were not independently established.
- The country field may not always represent the precise location of every affected employee.
- The analysis identifies patterns but does not establish the causes of layoffs.
- Reported layoff totals should not automatically be interpreted as unique employee counts.

## Conclusion

This project provided an opportunity to apply SQL Server to a complete data analysis workflow, from initial exploration and data cleaning to trend analysis and final validation.

Beyond identifying companies and industries with the highest reported layoffs, the analysis revealed differences in workforce reduction patterns across funding stages and geographical locations.

One particularly interesting finding was the contrast between Post-IPO and Seed-stage companies. While Post-IPO companies accounted for the highest cumulative number of reported layoffs, Seed-stage companies recorded the highest average workforce reduction percentage.

The project also reinforced the importance of investigating data quality issues, preserving original records and validating results before drawing conclusions.

**The complete SQL scripts and supporting documentation are available in this repository.**

---

**Project:** Global Layoffs & Workforce Trends Analysis  
**Tool:** Microsoft SQL Server  
**Category:** Data Analytics | SQL | Data Cleaning | Exploratory Data Analysis