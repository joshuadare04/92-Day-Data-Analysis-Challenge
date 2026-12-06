USE BikeStores;
GO

-- =====================================================
-- DATA CLEANING AND VALIDATION
-- PROJECT: RETAIL BUSINESS PERFORMANCE ANALYSIS
-- =====================================================


-- STEP 1: CHECK FOR LEADING AND TRAILING SPACES

SELECT 'Brands' AS table_name, brand_id AS record_id, brand_name AS value
FROM production.brands
WHERE brand_name <> LTRIM(RTRIM(brand_name))

UNION ALL

SELECT 'Categories', category_id, category_name
FROM production.categories
WHERE category_name <> LTRIM(RTRIM(category_name))

UNION ALL

SELECT 'Products', product_id, product_name
FROM production.products
WHERE product_name <> LTRIM(RTRIM(product_name))

UNION ALL

SELECT 'Customers', customer_id, first_name
FROM sales.customers
WHERE first_name <> LTRIM(RTRIM(first_name))

UNION ALL

SELECT 'Customers', customer_id, last_name
FROM sales.customers
WHERE last_name <> LTRIM(RTRIM(last_name))

UNION ALL

SELECT 'Customers', customer_id, email
FROM sales.customers
WHERE email <> LTRIM(RTRIM(email))

UNION ALL

SELECT 'Stores', store_id, store_name
FROM sales.stores
WHERE store_name <> LTRIM(RTRIM(store_name))

UNION ALL

SELECT 'Staffs', staff_id, first_name
FROM sales.staffs
WHERE first_name <> LTRIM(RTRIM(first_name))

UNION ALL

SELECT 'Staffs', staff_id, last_name
FROM sales.staffs
WHERE last_name <> LTRIM(RTRIM(last_name));


-- STEP 2: CHECK TEXT CASING CONSISTENCY

-- Customer names and email addresses
SELECT customer_id, first_name, last_name, email
FROM sales.customers
WHERE first_name <> UPPER(LEFT(first_name, 1))
      + LOWER(SUBSTRING(first_name, 2, LEN(first_name)))
   OR last_name <> UPPER(LEFT(last_name, 1))
      + LOWER(SUBSTRING(last_name, 2, LEN(last_name)))
   OR email <> LOWER(email);


-- Store names with entirely uppercase or lowercase formatting
SELECT store_id, store_name
FROM sales.stores
WHERE store_name = UPPER(store_name)
   OR store_name = LOWER(store_name);


-- Staff names
SELECT staff_id, first_name, last_name
FROM sales.staffs
WHERE first_name <> UPPER(LEFT(first_name, 1))
      + LOWER(SUBSTRING(first_name, 2, LEN(first_name)))
   OR last_name <> UPPER(LEFT(last_name, 1))
      + LOWER(SUBSTRING(last_name, 2, LEN(last_name)));


-- STEP 3: FINAL NUMERIC VALIDATION

-- Invalid or missing product prices
SELECT *
FROM production.products
WHERE list_price IS NULL
   OR list_price <= 0;


-- Invalid or missing stock quantities
SELECT *
FROM production.stocks
WHERE quantity IS NULL
   OR quantity < 0;


-- Invalid or missing order item quantities, prices and discounts
SELECT *
FROM sales.order_items
WHERE quantity IS NULL
   OR quantity <= 0
   OR list_price IS NULL
   OR list_price <= 0
   OR discount IS NULL
   OR discount < 0
   OR discount > 1;


-- Invalid or missing order statuses
SELECT *
FROM sales.orders
WHERE order_status IS NULL
   OR order_status NOT IN (1, 2, 3, 4);


-- =====================================================
-- END OF DATA CLEANING AND VALIDATION
-- =====================================================