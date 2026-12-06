# Retail Business Performance Analysis Using SQL

## Project Overview

This project explores retail business performance using SQL Server and the BikeStores database structure.

The objective was to build a relational database, populate it with sample retail data, perform data exploration and quality checks, and use SQL queries to uncover insights into product performance, customer behaviour, store operations, sales trends, and inventory management.

The project was completed as part of my **92-Day Data Analysis Challenge – Week 9 (SQL)**.

## Objectives

- Create and manage a relational database using SQL Server.
- Understand table relationships, primary keys, and foreign keys.
- Insert and validate structured retail data.
- Perform data exploration and quality checks.
- Analyse product, brand, category, customer, store, and staff performance.
- Apply advanced SQL techniques to answer business questions.
- Translate query results into meaningful business insights.

## Tools & Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL

## Dataset Overview

The project uses an adapted BikeStores database structure with custom sample retail records.

The database contains **164 records across nine tables**:

| Table | Records |
|---|---:|
| brands | 9 |
| categories | 7 |
| products | 21 |
| stocks | 63 |
| customers | 10 |
| stores | 3 |
| staffs | 6 |
| orders | 15 |
| order_items | 30 |
| **Total** | **164** |

The sample dataset covers three retail stores and order transactions from January to March 2025.

## Database Structure

The database is organised into two schemas:

**Production**
- `brands`
- `categories`
- `products`
- `stocks`

**Sales**
- `customers`
- `stores`
- `staffs`
- `orders`
- `order_items`

Primary and foreign key relationships connect the tables, allowing related information to be queried across the database.

## Project Workflow

### 1. Database Creation
- Created the `BikeStores` database.
- Established the production and sales schemas.
- Created the required tables and relationships.

### 2. Data Insertion
- Populated the tables with sample retail records.
- Established relationships between products, brands, and categories.
- Connected stores, staff, customers, orders, and order items.

### 3. Data Exploration
- Inspected table structures and records.
- Checked record counts and missing values.
- Identified potential duplicates.
- Validated referential integrity.
- Examined date consistency, product prices, inventory, and order values.

### 4. Data Cleaning and Validation
- Checked for leading and trailing spaces.
- Reviewed name and email formatting.
- Checked for invalid prices, quantities, discounts, and order statuses.
- Validated inventory and shipping information.

The checks did not identify any data quality issues requiring corrective changes.

### 5. Business Analysis
Performed SQL analysis across several business areas:

- Product and brand performance
- Category performance
- Store performance
- Customer spending
- Staff performance
- Monthly order value trends
- Average order value
- Order status distribution
- Repeat customer behaviour
- Inventory levels and distribution
- Delivery performance

### 6. Advanced SQL Analysis
Applied:
- Common Table Expressions (CTEs)
- Window functions
- `RANK()` and `DENSE_RANK()`
- `LAG()`
- `SUM() OVER()`
- `PARTITION BY`
- Conditional aggregation
- Subqueries and joins

These techniques supported ranking, cumulative calculations, month-over-month comparisons, and customer and product performance analysis.

## Key Findings

### Overall Order Performance

| Metric | Result |
|---|---:|
| Total Orders | 15 |
| Total Order Value | $49,392.15 |
| Average Order Value | $3,292.81 |
| Completed Orders | 8 |
| Completed Order Value | $23,534.80 |

*Total order value includes all order statuses, not just completed orders.*

### Product Performance
- Trek Allant+ 7 generated the highest product order value at approximately $7,199.98.
- The top three products contributed approximately 37.45% of total product order value.
- Electric Bikes generated the highest category order value at $15,164.95.
- Mountain Bikes recorded the highest quantity sold, with seven units.

### Store Performance
- Bike World Texas recorded the highest order value at $17,802.39.
- California followed with $16,364.89.
- New York recorded $15,224.88.
- New York had the highest total inventory, with 185 units.

### Customer Performance
- Linda Martinez was the highest-spending customer, with $10,014.95 in order value.
- Five repeat customers accounted for approximately 70% of total order value.

### Monthly Trends
- February recorded the highest monthly order value at $23,189.91.
- February experienced 44.44% growth compared with January.
- March recorded a 56.24% decline compared with February.

### Inventory
- Total inventory across the three stores was 503 units.
- Nine products had inventory levels below the overall average.
- Trek Allant+ 7 had the lowest combined stock, with 10 units.

### Delivery Performance
- All eight completed orders were delivered on or before their required dates.
- This represents a 100% on-time delivery rate among completed orders.

*This result is based on a small sample of eight completed orders.*

## Business Recommendations

Based on the sample data:

1. **Inventory Management:** Monitor products with low stock levels, particularly high-value products such as Trek Allant+ 7, to reduce potential stock shortages.

2. **Product Strategy:** Give attention to high-performing categories, especially Electric Bikes, while reviewing opportunities to improve lower-performing categories.

3. **Customer Retention:** Strengthen customer retention efforts by rewarding repeat customers and encouraging additional purchases.

4. **Sales Monitoring:** Investigate the decline in March order value to understand possible changes in demand and purchasing patterns.

5. **Order Fulfilment:** Maintain the observed on-time delivery performance and monitor pending and processing orders to improve completion rates.

## SQL Scripts

The project scripts are organised as follows:

| Script | Description |
|---|---|
| `01_Database_and_Table_Creation.sql` | Database and table creation |
| `02_Data_Insertion.sql` | Sample data insertion and record verification |
| `03_Data_Exploration.sql` | Initial exploration and data quality checks |
| `04_Data_Cleaning.sql` | Cleaning checks and validation |
| `05_Business_Analysis.sql` | Business analysis queries |

## Challenges & Learning

One of the main challenges was adapting the original database structure and SQL scripts for SQL Server.

This involved working with SQL Server-specific syntax, identity columns, schemas, and foreign key relationships. I also had to troubleshoot data insertion issues and ensure that the relationships between the tables were correctly established.

The project strengthened my understanding of relational databases and improved my ability to use SQL for data validation, analysis, and business problem-solving.

## Limitations

This project uses a small, custom sample dataset based on an adapted BikeStores database structure. The findings are useful for demonstrating SQL analysis techniques but should not be treated as conclusions about an actual retail business.

The analysis covers only 15 orders across three months, so larger datasets and longer reporting periods would be needed for more reliable business conclusions.

## Conclusion

This project provided practical experience in working with relational databases, writing SQL queries, validating data, and extracting business insights.

Beyond writing queries, the focus was on understanding what the data reveals and how those findings can support business decisions.

**Week 9 completed — one more step forward in the 92-Day Data Analysis Challenge.**