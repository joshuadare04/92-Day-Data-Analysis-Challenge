# Hotel Booking & Cancellation Analysis Using SQL

## Project Overview

This project explores hotel booking patterns and cancellation behaviour using SQL Server. The analysis focuses on identifying factors associated with booking cancellations, comparing City Hotel and Resort Hotel performance, and examining estimated booking value across different customer and booking segments.

The goal is to turn raw booking data into meaningful findings that can support better business decisions in the hospitality industry.

## Dataset

**Dataset:** Hotel Booking Demand  
**Source:** [Kaggle – Hotel Booking Demand](https://www.kaggle.com/datasets/jessemostipak/hotel-booking-demand)  
**Original Records:** 119,390  
**Columns:** 32  
**Database:** `HotelBookingAnalysis`  
**Table:** `dbo.HotelBookings`

The dataset contains booking information for a City Hotel and a Resort Hotel, including booking dates, customer types, market segments, distribution channels, deposit types, cancellation status, and average daily rates.

## Tools Used

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL

## Project Structure

```text
Week-10 - Hotel Booking & Cancellation Analysis Using SQL
│
├── Source Data
│   └── hotel_bookings.csv
│
├── SQL Scripts
│   ├── 01_Dataset_Import_and_Initial_Exploration.sql
│   ├── 02_Data_Quality_Assessment_and_Cleaning.sql
│   ├── 03_Hotel_Booking_and_Cancellation_Analysis.sql
│   └── 04_Business_Insights_and_Recommendations.sql
│
├── Documentation
│   └── Project Documentation
│
└── README.md
```

## Project Workflow

### 1. Dataset Import and Initial Exploration
- Created the SQL Server database and imported the dataset.
- Examined the table structure and record distribution.
- Explored hotel types and booking cancellation status.

### 2. Data Quality Assessment and Cleaning
- Assessed missing values and placeholder entries.
- Investigated duplicate records.
- Checked for invalid and unusual numerical values.
- Standardised missing-value representations.
- Investigated unusual ADR values, including negative and extreme values.

Duplicate records and unusual ADR values were investigated rather than automatically deleted, to avoid removing potentially meaningful records without sufficient justification.

### 3. Hotel Booking and Cancellation Analysis

Analysed cancellation patterns across:
- Hotel type.
- Market segment.
- Deposit type.
- Distribution channel.
- Customer type.
- Arrival year and month.
- Lead time.
- Previous cancellation history.
- Repeat guest status.
- Special requests and booking changes.

### 4. Business Insights and Recommendations

Explored relationships between cancellation behaviour, booking characteristics, and estimated booking value.

The analysis also examined country-level booking patterns, market segment performance, and differences between City Hotel and Resort Hotel.

## Key Findings

### Overall Booking Performance

| Metric | Result |
|---|---:|
| Total Bookings | 119,390 |
| Successful Bookings | 75,166 |
| Canceled Bookings | 44,224 |
| Overall Cancellation Rate | 37.04% |

### Hotel Performance

| Hotel | Total Bookings | Canceled Bookings | Cancellation Rate |
|---|---:|---:|---:|
| City Hotel | 79,330 | 33,102 | 41.73% |
| Resort Hotel | 40,060 | 11,122 | 27.76% |

City Hotel recorded a higher cancellation rate than Resort Hotel.

### Other Important Findings

- Group bookings recorded a high cancellation rate, particularly within City Hotel.
- Bookings made more than 365 days before arrival had a cancellation rate of 67.66%.
- Non-refundable bookings had a cancellation rate of 99.36%.
- Repeat guests recorded a lower cancellation rate than new guests.
- Portugal contributed the highest booking volume and estimated booking value among the countries analysed, but also recorded a high cancellation rate.
- Online Travel Agents generated the highest estimated booking value for both hotel types.
- 2016 recorded the highest estimated booking value across the three arrival years analysed.

## Business Recommendations

1. **Review Group Booking Policies:** Hotels should examine the booking conditions and cancellation patterns associated with group reservations.

2. **Manage Long Lead-Time Bookings:** Consider appropriate confirmation procedures and booking policies for reservations made far in advance.

3. **Review Deposit Policies:** Evaluate the relationship between deposit requirements and cancellations, particularly for non-refundable reservations.

4. **Strengthen Customer Retention:** Build on the lower cancellation rate observed among repeat guests through effective loyalty and retention strategies.

5. **Monitor Market and Country Performance:** Investigate high-volume markets with elevated cancellation rates to identify opportunities for improving booking reliability.

6. **Evaluate Distribution Channels:** Continue monitoring the performance and estimated booking value generated through different booking channels.

## Important Analytical Notes

- The cancellation indicator `is_canceled = 1` includes both canceled bookings and no-shows.
- Estimated booking value was calculated using ADR multiplied by the total number of weekend and weekday nights.
- Estimated booking value excludes canceled bookings and records with negative ADR.
- This estimate does not represent confirmed cash revenue or profit.
- The average ADR analysis excludes negative ADR values.
- Unusual values and duplicate records were investigated and retained where automatic removal could not be justified.

## Conclusion

This project provided an opportunity to apply SQL to a real-world hospitality dataset, moving from data import and quality assessment to deeper analysis and business interpretation.

The findings show that cancellation behaviour varies considerably across hotel types, customer groups, booking channels, deposit policies, and lead times.

Beyond writing SQL queries, the project reinforced the importance of validating data, interpreting results within their proper context, and translating analytical findings into practical business recommendations.

---

**Project:** Hotel Booking & Cancellation Analysis Using SQL  
**Challenge:** 92-Day Data Analysis Challenge  
**Tools:** SQL Server | SSMS | SQL