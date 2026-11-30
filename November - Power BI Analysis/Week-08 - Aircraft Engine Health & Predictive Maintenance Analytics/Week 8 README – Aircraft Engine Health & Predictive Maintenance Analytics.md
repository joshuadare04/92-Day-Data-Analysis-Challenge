# Week 8: Aircraft Engine Health & Predictive Maintenance Analytics

## Project Overview

Aircraft engines operate under demanding conditions, making continuous monitoring and timely maintenance essential for aviation safety, reliability and operational efficiency.

For Week 8 of my 92-Day Data Analysis Challenge, I worked on an **Aircraft Engine Health & Predictive Maintenance Analytics** project using NASA's C-MAPSS (Commercial Modular Aero-Propulsion System Simulation) dataset.

The project focused on analysing simulated turbofan engine degradation, calculating Remaining Useful Life (RUL), identifying sensor relationships with engine degradation, and developing an interactive Power BI dashboard to support engine health monitoring.

The objective was to transform raw engine sensor data into meaningful insights that can help explain engine degradation patterns and support maintenance-related decision-making.

## Project Objectives

- Explore and understand aircraft engine sensor data.
- Clean and prepare the dataset for analysis.
- Calculate Remaining Useful Life (RUL) for training and test engines.
- Classify engine health based on remaining useful life.
- Investigate relationships between sensor readings and RUL.
- Analyse sensor degradation trends across engines.
- Build an interactive Power BI dashboard to communicate findings.

## Dataset

**Source:** NASA C-MAPSS Turbofan Engine Degradation Simulation Dataset  
**Subset:** FD001

The dataset contains simulated engine operating conditions and sensor measurements collected over successive operating cycles.

| Dataset | Records | Columns |
|---|---:|---:|
| Training Data | 20,631 | 26 |
| Test Data | 13,096 | 26 |
| Test RUL | 100 | 1 |

The dataset represents 100 training engines and 100 test engines.

## Tools and Technologies

- **Python:** Data cleaning, exploration, RUL calculation and sensor analysis.
- **Pandas:** Data manipulation and transformation.
- **Power BI:** Data modelling, DAX measures and interactive visualisation.
- **Power Query:** Data preparation and transformation.
- **Git & GitHub:** Version control and project documentation.

## Project Workflow

### 1. Data Profiling and Exploration

The initial analysis involved examining the dataset structure, checking data types, identifying missing values, understanding sensor distributions and exploring engine operating cycles.

### 2. Data Cleaning

The dataset was reviewed for unnecessary and constant features.

Six constant sensors were removed:

- sensor_1
- sensor_5
- sensor_10
- sensor_16
- sensor_18
- sensor_19

After cleaning:

- Training data: 20,631 rows × 20 columns.
- Test data: 13,096 rows × 20 columns.

### 3. Remaining Useful Life (RUL) Calculation

RUL represents the estimated number of operating cycles remaining before an engine reaches its simulated end-of-life point.

For the training dataset:

**RUL = Maximum engine cycle − Current engine cycle**

For the test dataset, the supplied NASA RUL values were combined with each engine's final observed cycle to calculate RUL at every recorded cycle.

The calculated values were checked against the supplied test RUL values.

### 4. Engine Health Classification

Engine health was grouped into four categories based on remaining useful life.

| Health Stage | Remaining Useful Life |
|---|---|
| Critical | 0–30 cycles |
| Low | 31–60 cycles |
| Moderate | 61–120 cycles |
| High | Above 120 cycles |

This classification provided a consistent basis for comparing engine conditions.

### 5. Sensor-RUL Relationship Analysis

Spearman rank correlation was used to examine the relationship between individual sensor measurements and Remaining Useful Life.

The strongest relationships identified included:

| Sensor | Spearman Correlation |
|---|---:|
| sensor_11 | -0.718 |
| sensor_4 | -0.702 |
| sensor_12 | +0.693 |
| sensor_7 | +0.679 |
| sensor_15 | -0.666 |

These results highlight sensors whose measurements have relatively strong associations with engine RUL.

### 6. Sensor Degradation Trend Analysis

Sensor trends were examined across individual engines to understand how sensor readings changed over operating cycles.

The analysis included:

- Average sensor trend slopes.
- Increasing and decreasing trend directions.
- Engine-level sensor trend variations.
- Sensor behaviour across operating cycles.

For example:

- sensor_9 showed increasing trends across 71 engines.
- sensor_14 showed increasing trends across 60 engines.
- sensor_7 showed decreasing trends across all 100 engines.
- sensor_12 showed decreasing trends across all 100 engines.

## Power BI Dashboard

The final dashboard was developed across two pages.

### Page 1: Engine Health Overview

This page provides an overview of the test fleet's engine health and remaining useful life.

It includes:

- Total test engines.
- Critical engines.
- Engines requiring attention.
- Percentage of engines requiring attention.
- Average test RUL.
- Engine health distribution.
- Test engine RUL distribution.
- Sensor relationship with RUL.
- Top 10 engines with the lowest RUL.
- Test fleet health composition.
- Engine operating cycle versus remaining useful life.

Interactive slicers allow users to filter the analysis by engine health stage and engine ID.

### Page 2: Sensor Degradation Analysis

This page focuses on sensor behaviour and its relationship with engine degradation.

It includes:

- Average sensor trend across engines.
- Sensor correlation with Remaining Useful Life.
- Distribution of sensor trend directions.
- Average sensor_11 reading across operating cycles.
- Sensor_11 trend variation across engines.

Interactive slicers allow users to explore sensor and engine-level information.

## Key Findings

1. **39% of the test fleet required attention.** Of the 100 test engines, 25 were classified as Critical and 14 as Low.

2. **sensor_11 had the strongest negative relationship with RUL**, with a Spearman correlation of approximately -0.718.

3. **sensor_4 also showed a strong negative relationship with RUL**, with a correlation of approximately -0.702.

4. **sensor_12 showed a strong positive relationship with RUL**, with a correlation of approximately +0.693.

5. **Sensor trends varied across the dataset.** Some sensors showed consistently increasing or decreasing trends, while others exhibited different behaviours across individual engines.

6. **The dashboard provides an interactive view of engine health**, allowing users to examine fleet-level conditions, individual engine RUL and sensor degradation patterns.

## Project Limitations

- The analysis uses simulated engine degradation data rather than real aircraft maintenance records.
- Correlation indicates association and does not establish causation.
- Sensor trends describe observed patterns within the dataset.
- No machine learning model was developed in this project; the work focused on data analysis and visualisation.
- The RUL values are based on the simulation's defined end-of-life assumptions.

## Project Structure

The project folder contains the following major components:

- **Python Scripts:** Data profiling, exploration, cleaning, RUL calculation and engine health analysis.
- **Processed Data:** Cleaned datasets and analysis outputs used for reporting.
- **Power BI Analysis:** The Power BI report and dashboard.
- **Documentation:** Project documentation and analysis records.

## Conclusion

This project brought together Python-based data analysis and Power BI visualisation to investigate aircraft engine degradation and remaining useful life.

Beyond analysing the data, it provided an opportunity to explore how engineering data can be transformed into useful information for condition monitoring and maintenance planning.

As someone interested in aircraft systems, powerplants and aviation maintenance, this project was particularly meaningful because it connected my engineering interests with my growing data analytics skills.

**FIGURING IT OUT IS A SKILL TOO.**

---

**Project:** 92-Day Data Analysis Challenge – Week 8  
**Focus:** Aircraft Engine Health & Predictive Maintenance Analytics  
**Dataset:** NASA C-MAPSS FD001  
**Tools:** Python, Pandas, Power BI, Power Query, DAX and GitHub