USE BikeStores;
GO

SELECT TOP 10 *
FROM production.products;


SELECT *
FROM production.brands;


SELECT *
FROM production.categories;


-- INVENTORY
SELECT TOP 5 * FROM production.stocks;

-- CUSTOMERS
SELECT TOP 5 * FROM sales.customers;

-- STORES
SELECT * FROM sales.stores;

-- STAFF
SELECT TOP 5 * FROM sales.staffs;

-- ORDERS
SELECT TOP 5 * FROM sales.orders;

-- ORDER ITEMS
SELECT TOP 5 * FROM sales.order_items;



USE BikeStores;
GO

-- 1. Check for missing product information
SELECT *
FROM production.products
WHERE product_name IS NULL
   OR brand_id IS NULL
   OR category_id IS NULL
   OR list_price IS NULL;

-- 2. Check for invalid product prices
SELECT *
FROM production.products
WHERE list_price <= 0;

-- 3. Check for invalid inventory quantities
SELECT *
FROM production.stocks
WHERE quantity < 0;

-- 4. Check for invalid order item values
SELECT *
FROM sales.order_items
WHERE quantity <= 0
   OR list_price <= 0
   OR discount < 0
   OR discount > 1;

-- 5. Examine orders by status
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM sales.orders
GROUP BY order_status
ORDER BY order_status;

-- 6. Check shipping dates against order status
SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN shipped_date IS NULL THEN 1 ELSE 0 END)
        AS unshipped_orders
FROM sales.orders
GROUP BY order_status
ORDER BY order_status;



-- BUSINESS QUESTION 1:
-- Which products generate the highest revenue?

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM production.products p
JOIN sales.order_items oi
    ON p.product_id = oi.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_revenue DESC;


-- BUSINESS QUESTION 2:
-- Which brands generate the highest revenue?

SELECT
    b.brand_name,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM production.brands b
JOIN production.products p
    ON b.brand_id = p.brand_id
JOIN sales.order_items oi
    ON p.product_id = oi.product_id
GROUP BY b.brand_name
ORDER BY total_revenue DESC;


-- BUSINESS QUESTION 3:
-- Which store generates the highest revenue?

SELECT
    s.store_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM sales.stores s
JOIN sales.orders o
    ON s.store_id = o.store_id
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY s.store_name
ORDER BY total_revenue DESC;


-- BUSINESS QUESTION 4:
-- Which customers generate the highest revenue?

SELECT
    c.customer_id,
    c.first_name + ' ' + c.last_name AS customer_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_purchased,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_spent
FROM sales.customers c
JOIN sales.orders o
    ON c.customer_id = o.customer_id
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY total_spent DESC;


-- BUSINESS QUESTION 5:
-- Which product categories generate the highest revenue?

SELECT
    c.category_name,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM production.categories c
JOIN production.products p
    ON c.category_id = p.category_id
JOIN sales.order_items oi
    ON p.product_id = oi.product_id
GROUP BY c.category_name
ORDER BY total_revenue DESC;


-- BUSINESS QUESTION 6:
-- What is the monthly revenue trend?

SELECT
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    YEAR(o.order_date),
    MONTH(o.order_date)
ORDER BY
    order_year,
    order_month;


    -- BUSINESS QUESTION 7:
-- Which staff members generate the highest revenue?

SELECT
    st.staff_id,
    st.first_name + ' ' + st.last_name AS staff_name,
    s.store_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue
FROM sales.staffs st
JOIN sales.stores s
    ON st.store_id = s.store_id
JOIN sales.orders o
    ON st.staff_id = o.staff_id
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    st.staff_id,
    st.first_name,
    st.last_name,
    s.store_name
ORDER BY total_revenue DESC;


-- BUSINESS QUESTION 8:
-- What is the average order value?

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS total_revenue,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
        / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id;


    -- BUSINESS QUESTION 9:
-- What is the distribution of orders by status?

SELECT
    CASE order_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Processing'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Completed'
    END AS order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM sales.orders), 2
    ) AS percentage
FROM sales.orders
GROUP BY order_status
ORDER BY order_status;


USE BikeStores;
GO

-- =============================================
-- DATA EXPLORATION & DATA QUALITY
-- =============================================


-- 1. RECORD COUNT ACROSS ALL TABLES

SELECT 'production.brands' AS table_name, COUNT(*) AS total_records FROM production.brands
UNION ALL
SELECT 'production.categories', COUNT(*) FROM production.categories
UNION ALL
SELECT 'production.products', COUNT(*) FROM production.products
UNION ALL
SELECT 'production.stocks', COUNT(*) FROM production.stocks
UNION ALL
SELECT 'sales.customers', COUNT(*) FROM sales.customers
UNION ALL
SELECT 'sales.stores', COUNT(*) FROM sales.stores
UNION ALL
SELECT 'sales.staffs', COUNT(*) FROM sales.staffs
UNION ALL
SELECT 'sales.orders', COUNT(*) FROM sales.orders
UNION ALL
SELECT 'sales.order_items', COUNT(*) FROM sales.order_items;


-- =============================================
-- 2. CHECK FOR MISSING VALUES
-- =============================================

SELECT 'brands' AS table_name, COUNT(*) AS missing_records
FROM production.brands
WHERE brand_name IS NULL

UNION ALL

SELECT 'categories', COUNT(*)
FROM production.categories
WHERE category_name IS NULL

UNION ALL

SELECT 'products', COUNT(*)
FROM production.products
WHERE product_name IS NULL
   OR brand_id IS NULL
   OR category_id IS NULL
   OR model_year IS NULL
   OR list_price IS NULL

UNION ALL

SELECT 'stocks', COUNT(*)
FROM production.stocks
WHERE store_id IS NULL
   OR product_id IS NULL
   OR quantity IS NULL

UNION ALL

SELECT 'customers', COUNT(*)
FROM sales.customers
WHERE first_name IS NULL
   OR last_name IS NULL

UNION ALL

SELECT 'stores', COUNT(*)
FROM sales.stores
WHERE store_name IS NULL

UNION ALL

SELECT 'staffs', COUNT(*)
FROM sales.staffs
WHERE first_name IS NULL
   OR last_name IS NULL
   OR store_id IS NULL

UNION ALL

SELECT 'orders', COUNT(*)
FROM sales.orders
WHERE customer_id IS NULL
   OR order_status IS NULL
   OR order_date IS NULL
   OR store_id IS NULL
   OR staff_id IS NULL

UNION ALL

SELECT 'order_items', COUNT(*)
FROM sales.order_items
WHERE order_id IS NULL
   OR item_id IS NULL
   OR product_id IS NULL
   OR quantity IS NULL
   OR list_price IS NULL;


-- =============================================
-- 3. CHECK FOR DUPLICATE RECORDS
-- =============================================

-- Duplicate brand names
SELECT brand_name, COUNT(*) AS occurrences
FROM production.brands
GROUP BY brand_name
HAVING COUNT(*) > 1;

-- Duplicate category names
SELECT category_name, COUNT(*) AS occurrences
FROM production.categories
GROUP BY category_name
HAVING COUNT(*) > 1;

-- Duplicate product names
SELECT product_name, COUNT(*) AS occurrences
FROM production.products
GROUP BY product_name
HAVING COUNT(*) > 1;

-- Duplicate customer emails
SELECT email, COUNT(*) AS occurrences
FROM sales.customers
WHERE email IS NOT NULL
GROUP BY email
HAVING COUNT(*) > 1;

-- Duplicate order item identifiers
SELECT order_id, item_id, COUNT(*) AS occurrences
FROM sales.order_items
GROUP BY order_id, item_id
HAVING COUNT(*) > 1;


-- =============================================
-- 4. CHECK REFERENTIAL INTEGRITY
-- =============================================

-- Products with missing brands
SELECT p.*
FROM production.products p
LEFT JOIN production.brands b
    ON p.brand_id = b.brand_id
WHERE b.brand_id IS NULL;

-- Products with missing categories
SELECT p.*
FROM production.products p
LEFT JOIN production.categories c
    ON p.category_id = c.category_id
WHERE c.category_id IS NULL;

-- Stocks referencing missing products or stores
SELECT st.*
FROM production.stocks st
LEFT JOIN production.products p
    ON st.product_id = p.product_id
LEFT JOIN sales.stores s
    ON st.store_id = s.store_id
WHERE p.product_id IS NULL
   OR s.store_id IS NULL;

-- Orders referencing missing customers, stores or staff
SELECT o.*
FROM sales.orders o
LEFT JOIN sales.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN sales.stores s
    ON o.store_id = s.store_id
LEFT JOIN sales.staffs st
    ON o.staff_id = st.staff_id
WHERE c.customer_id IS NULL
   OR s.store_id IS NULL
   OR st.staff_id IS NULL;

-- Order items referencing missing orders or products
SELECT oi.*
FROM sales.order_items oi
LEFT JOIN sales.orders o
    ON oi.order_id = o.order_id
LEFT JOIN production.products p
    ON oi.product_id = p.product_id
WHERE o.order_id IS NULL
   OR p.product_id IS NULL;


-- =============================================
-- 5. CHECK DATE CONSISTENCY
-- =============================================

-- Orders with required dates before order dates
SELECT *
FROM sales.orders
WHERE required_date < order_date;

-- Orders shipped before they were placed
SELECT *
FROM sales.orders
WHERE shipped_date < order_date;

-- Orders with shipped dates before required dates
SELECT *
FROM sales.orders
WHERE shipped_date > required_date;


-- =============================================
-- 6. EXPLORE PRODUCT PRICE DISTRIBUTION
-- =============================================

SELECT
    MIN(list_price) AS minimum_price,
    MAX(list_price) AS maximum_price,
    AVG(list_price) AS average_price,
    COUNT(*) AS total_products
FROM production.products;


-- =============================================
-- 7. EXPLORE INVENTORY DISTRIBUTION
-- =============================================

SELECT
    s.store_name,
    COUNT(st.product_id) AS total_products,
    SUM(st.quantity) AS total_stock,
    AVG(st.quantity) AS average_stock
FROM production.stocks st
JOIN sales.stores s
    ON st.store_id = s.store_id
GROUP BY s.store_name;


-- =============================================
-- 8. EXPLORE ORDER VALUE DISTRIBUTION
-- =============================================

SELECT
    o.order_id,
    o.order_status,
    SUM(oi.quantity) AS total_items,
    ROUND(
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)), 2
    ) AS order_value
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_status
ORDER BY order_value DESC;


-- =============================================
-- 9. CHECK VALID ORDER STATUS VALUES
-- =============================================

SELECT DISTINCT order_status
FROM sales.orders
ORDER BY order_status;


-- =============================================
-- END OF DATA EXPLORATION CHECKS
-- =============================================


USE BikeStores;
GO

-- =============================================
-- 1. CUSTOMER CONTACT INFORMATION
-- =============================================

-- Check missing or blank contact information
SELECT *
FROM sales.customers
WHERE email IS NULL
   OR LTRIM(RTRIM(email)) = ''
   OR phone IS NULL
   OR LTRIM(RTRIM(phone)) = '';

-- Check email format
SELECT *
FROM sales.customers
WHERE email IS NOT NULL
  AND email NOT LIKE '%_@_%._%';


-- =============================================
-- 2. INVENTORY DISTRIBUTION
-- =============================================

-- Products with zero stock
SELECT
    s.store_name,
    p.product_name,
    st.quantity
FROM production.stocks st
JOIN production.products p
    ON st.product_id = p.product_id
JOIN sales.stores s
    ON st.store_id = s.store_id
WHERE st.quantity = 0;

-- Highest and lowest stock levels
SELECT
    MIN(quantity) AS minimum_stock,
    MAX(quantity) AS maximum_stock,
    AVG(CAST(quantity AS DECIMAL(10,2))) AS average_stock
FROM production.stocks;

-- Products with the lowest total inventory
SELECT
    p.product_name,
    SUM(st.quantity) AS total_stock
FROM production.products p
JOIN production.stocks st
    ON p.product_id = st.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_stock ASC;


-- =============================================
-- 3. DISCOUNT DISTRIBUTION
-- =============================================

SELECT
    discount,
    COUNT(*) AS total_order_items,
    SUM(quantity) AS total_quantity
FROM sales.order_items
GROUP BY discount
ORDER BY discount;

-- Check unusually high discounts
SELECT *
FROM sales.order_items
WHERE discount > 0.50;


-- =============================================
-- 4. PRODUCT PRICE CONSISTENCY
-- =============================================

-- Compare order item prices with current product list prices
SELECT
    oi.order_id,
    p.product_name,
    p.list_price AS current_product_price,
    oi.list_price AS order_item_price,
    oi.discount
FROM sales.order_items oi
JOIN production.products p
    ON oi.product_id = p.product_id
WHERE oi.list_price <> p.list_price;


-- =============================================
-- 5. ORDER DATE AND SHIPPING STATUS
-- =============================================

SELECT
    order_id,
    order_status,
    order_date,
    required_date,
    shipped_date
FROM sales.orders
WHERE (order_status = 4 AND shipped_date IS NULL)
   OR (order_status <> 4 AND shipped_date IS NOT NULL);


-- =============================================
-- END OF ADDITIONAL EXPLORATION
-- =============================================