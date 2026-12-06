-- VERIFY RECORD COUNTS ACROSS ALL TABLES

USE BikeStores;
GO

DBCC CHECKIDENT ('production.brands', RESEED, 0);
GO

INSERT INTO production.brands (brand_name)
VALUES
('Trek'),
('Electra'),
('Surly'),
('Haro'),
('Ritchey'),
('Strider'),
('Pure Cycles'),
('Heller'),
('Sun Bicycles');
GO

SELECT * 
FROM production.brands;


INSERT INTO production.categories (category_name)
VALUES
('Children Bicycles'),
('Comfort Bicycles'),
('Cruisers Bicycles'),
('Cyclocross Bicycles'),
('Electric Bikes'),
('Mountain Bikes'),
('Road Bikes');
GO

SELECT *
FROM production.categories;


SELECT * FROM production.brands;
SELECT * FROM production.categories;


SELECT category_id, category_name
FROM production.categories
ORDER BY category_id;


USE BikeStores;
GO

DBCC CHECKIDENT ('production.products', RESEED, 0);
GO

INSERT INTO production.products
    (product_name, brand_id, category_id, model_year, list_price)
VALUES
-- Children Bicycles (Category 8)
('Trek Precaliber 16', 1, 8, 2025, 299.99),
('Haro Shredder 20', 4, 8, 2025, 349.99),
('Strider 14x Sport', 6, 8, 2024, 249.99),

-- Comfort Bicycles (Category 9)
('Electra Townie 7D', 2, 9, 2025, 629.99),
('Sun Bicycles Cruz 7', 9, 9, 2024, 499.99),
('Trek Verve 2', 1, 9, 2025, 749.99),

-- Cruisers Bicycles (Category 10)
('Electra Cruiser 1', 2, 10, 2025, 549.99),
('Pure Cycles Urban Cruiser', 7, 10, 2024, 599.99),
('Sun Bicycles Revolutions', 9, 10, 2025, 699.99),

-- Cyclocross Bicycles (Category 11)
('Trek Boone 5', 1, 11, 2025, 3499.99),
('Ritchey Swiss Cross', 5, 11, 2024, 2999.99),
('Surly Cross-Check', 3, 11, 2025, 1799.99),

-- Electric Bikes (Category 12)
('Electra Townie Go! 5i', 2, 12, 2025, 2699.99),
('Trek Allant+ 7', 1, 12, 2025, 3999.99),
('Heller Shagamaw E', 8, 12, 2024, 3299.99),

-- Mountain Bikes (Category 13)
('Trek Marlin 7', 1, 13, 2025, 1299.99),
('Haro Double Peak', 4, 13, 2024, 899.99),
('Surly Karate Monkey', 3, 13, 2025, 1999.99),

-- Road Bikes (Category 14)
('Trek Domane AL 2', 1, 14, 2025, 1199.99),
('Ritchey Road Logic', 5, 14, 2024, 2499.99),
('Pure Cycles Pro Road', 7, 14, 2025, 999.99);
GO

SELECT
    product_id,
    product_name,
    brand_id,
    category_id,
    model_year,
    list_price
FROM production.products
ORDER BY product_id;


USE BikeStores;
GO

DBCC CHECKIDENT ('sales.stores', RESEED, 0);
GO

INSERT INTO sales.stores
    (store_name, phone, email, street, city, state, zip_code)
VALUES
('Bike World New York', '212-555-0101',
 'newyork@bikeworld.com', '123 Broadway',
 'New York', 'NY', '10001'),

('Bike World California', '415-555-0102',
 'california@bikeworld.com', '456 Market Street',
 'San Francisco', 'CA', '94105'),

('Bike World Texas', '214-555-0103',
 'texas@bikeworld.com', '789 Main Street',
 'Dallas', 'TX', '75201');
GO

SELECT *
FROM sales.stores;


INSERT INTO sales.staffs
    (first_name, last_name, email, phone, active, store_id, manager_id)
VALUES
-- Store managers
('James', 'Wilson', 'james.wilson@bikeworld.com',
 '212-555-0201', 1, 0, NULL),

('Sarah', 'Johnson', 'sarah.johnson@bikeworld.com',
 '415-555-0202', 1, 1, NULL),

('Michael', 'Brown', 'michael.brown@bikeworld.com',
 '214-555-0203', 1, 2, NULL);
GO

-- Staff members reporting to their respective managers
INSERT INTO sales.staffs
    (first_name, last_name, email, phone, active, store_id, manager_id)
VALUES
('David', 'Miller', 'david.miller@bikeworld.com',
 '212-555-0204', 1, 0, 1),

('Emily', 'Davis', 'emily.davis@bikeworld.com',
 '415-555-0205', 1, 1, 2),

('Daniel', 'Taylor', 'daniel.taylor@bikeworld.com',
 '214-555-0206', 1, 2, 3);
GO

SELECT *
FROM sales.staffs
ORDER BY staff_id;


SELECT
    staff_id,
    first_name,
    last_name,
    store_id,
    manager_id
FROM sales.staffs
ORDER BY staff_id;


INSERT INTO sales.staffs
    (first_name, last_name, email, phone, active, store_id, manager_id)
VALUES
('David', 'Miller', 'david.miller@bikeworld.com',
 '212-555-0204', 1, 0, 11),

('Emily', 'Davis', 'emily.davis@bikeworld.com',
 '415-555-0205', 1, 1, 12),

('Daniel', 'Taylor', 'daniel.taylor@bikeworld.com',
 '214-555-0206', 1, 2, 13);
GO

SELECT
    staff_id,
    first_name,
    last_name,
    store_id,
    manager_id
FROM sales.staffs
ORDER BY staff_id;


INSERT INTO sales.customers
    (first_name, last_name, phone, email, street, city, state, zip_code)
VALUES
('John', 'Anderson', '212-555-1001', 'john.anderson@email.com',
 '15 Park Avenue', 'New York', 'NY', '10001'),

('Mary', 'Thompson', '212-555-1002', 'mary.thompson@email.com',
 '28 Madison Street', 'New York', 'NY', '10002'),

('Robert', 'Garcia', '415-555-1003', 'robert.garcia@email.com',
 '42 Mission Road', 'San Francisco', 'CA', '94105'),

('Linda', 'Martinez', '415-555-1004', 'linda.martinez@email.com',
 '67 Sunset Boulevard', 'San Francisco', 'CA', '94110'),

('William', 'Robinson', '214-555-1005', 'william.robinson@email.com',
 '19 Oak Street', 'Dallas', 'TX', '75201'),

('Patricia', 'Clark', '214-555-1006', 'patricia.clark@email.com',
 '33 Elm Avenue', 'Dallas', 'TX', '75202'),

('Charles', 'Lewis', '312-555-1007', 'charles.lewis@email.com',
 '81 Lake Drive', 'Chicago', 'IL', '60601'),

('Jennifer', 'Walker', '312-555-1008', 'jennifer.walker@email.com',
 '24 River Road', 'Chicago', 'IL', '60602'),

('Thomas', 'Hall', '305-555-1009', 'thomas.hall@email.com',
 '56 Ocean Drive', 'Miami', 'FL', '33101'),

('Elizabeth', 'Young', '305-555-1010', 'elizabeth.young@email.com',
 '92 Palm Street', 'Miami', 'FL', '33102');
GO

SELECT *
FROM sales.customers
ORDER BY customer_id;


INSERT INTO production.stocks
    (store_id, product_id, quantity)
VALUES
-- Store 0: New York
(0, 1, 15), (0, 2, 8), (0, 3, 20),
(0, 4, 12), (0, 5, 6), (0, 6, 10),
(0, 7, 14), (0, 8, 9), (0, 9, 7),
(0, 10, 4), (0, 11, 5), (0, 12, 8),
(0, 13, 6), (0, 14, 3), (0, 15, 5),
(0, 16, 12), (0, 17, 10), (0, 18, 7),
(0, 19, 9), (0, 20, 4), (0, 21, 11),

-- Store 1: California
(1, 1, 10), (1, 2, 12), (1, 3, 15),
(1, 4, 8), (1, 5, 10), (1, 6, 7),
(1, 7, 9), (1, 8, 13), (1, 9, 5),
(1, 10, 6), (1, 11, 3), (1, 12, 7),
(1, 13, 4), (1, 14, 5), (1, 15, 2),
(1, 16, 14), (1, 17, 8), (1, 18, 6),
(1, 19, 11), (1, 20, 5), (1, 21, 9),

-- Store 2: Texas
(2, 1, 8), (2, 2, 10), (2, 3, 12),
(2, 4, 6), (2, 5, 8), (2, 6, 9),
(2, 7, 11), (2, 8, 7), (2, 9, 10),
(2, 10, 3), (2, 11, 6), (2, 12, 4),
(2, 13, 5), (2, 14, 2), (2, 15, 4),
(2, 16, 9), (2, 17, 12), (2, 18, 5),
(2, 19, 7), (2, 20, 3), (2, 21, 8);
GO

SELECT COUNT(*) AS total_stock_records
FROM production.stocks;


SELECT staff_id, first_name, last_name, store_id
FROM sales.staffs
ORDER BY staff_id;


INSERT INTO sales.orders
    (customer_id, order_status, order_date, required_date,
     shipped_date, store_id, staff_id)
VALUES
-- New York Store (0)
(1, 4, '2025-01-05', '2025-01-12', '2025-01-08', 0, 11),
(2, 4, '2025-01-10', '2025-01-17', '2025-01-14', 0, 17),
(3, 1, '2025-02-03', '2025-02-10', NULL, 0, 11),
(4, 2, '2025-02-15', '2025-02-22', NULL, 0, 17),
(5, 3, '2025-03-01', '2025-03-08', NULL, 0, 11),

-- California Store (1)
(3, 4, '2025-01-07', '2025-01-14', '2025-01-11', 1, 12),
(4, 4, '2025-01-20', '2025-01-27', '2025-01-25', 1, 18),
(6, 2, '2025-02-08', '2025-02-15', NULL, 1, 12),
(7, 1, '2025-02-25', '2025-03-04', NULL, 1, 18),
(8, 4, '2025-03-10', '2025-03-17', '2025-03-14', 1, 12),

-- Texas Store (2)
(5, 4, '2025-01-12', '2025-01-19', '2025-01-16', 2, 13),
(6, 2, '2025-01-28', '2025-02-04', NULL, 2, 19),
(9, 4, '2025-02-12', '2025-02-19', '2025-02-16', 2, 13),
(10, 1, '2025-03-05', '2025-03-12', NULL, 2, 19),
(1, 4, '2025-03-15', '2025-03-22', '2025-03-19', 2, 13);
GO

SELECT *
FROM sales.orders
ORDER BY order_id;


INSERT INTO sales.order_items
    (order_id, item_id, product_id, quantity, list_price, discount)
VALUES
-- Order 1616
(1616, 1, 1, 2, 299.99, 0.05),
(1616, 2, 16, 1, 1299.99, 0.10),

-- Order 1617
(1617, 1, 4, 1, 629.99, 0.00),
(1617, 2, 7, 2, 549.99, 0.05),

-- Order 1618
(1618, 1, 10, 1, 3499.99, 0.10),
(1618, 2, 19, 1, 1199.99, 0.05),

-- Order 1619
(1619, 1, 13, 1, 2699.99, 0.05),
(1619, 2, 14, 1, 3999.99, 0.10),

-- Order 1620
(1620, 1, 3, 2, 249.99, 0.00),
(1620, 2, 17, 1, 899.99, 0.05),

-- Order 1621
(1621, 1, 8, 1, 599.99, 0.05),
(1621, 2, 12, 1, 1799.99, 0.10),

-- Order 1622
(1622, 1, 5, 2, 499.99, 0.00),
(1622, 2, 11, 1, 2999.99, 0.05),

-- Order 1623
(1623, 1, 15, 1, 3299.99, 0.10),
(1623, 2, 18, 1, 1999.99, 0.05),

-- Order 1624
(1624, 1, 6, 1, 749.99, 0.00),
(1624, 2, 20, 1, 2499.99, 0.05),

-- Order 1625
(1625, 1, 9, 2, 699.99, 0.05),
(1625, 2, 21, 1, 999.99, 0.00),

-- Order 1626
(1626, 1, 2, 1, 349.99, 0.00),
(1626, 2, 10, 1, 3499.99, 0.10),

-- Order 1627
(1627, 1, 16, 2, 1299.99, 0.05),
(1627, 2, 4, 1, 629.99, 0.00),

-- Order 1628
(1628, 1, 14, 1, 3999.99, 0.10),
(1628, 2, 19, 1, 1199.99, 0.05),

-- Order 1629
(1629, 1, 7, 1, 549.99, 0.05),
(1629, 2, 13, 1, 2699.99, 0.10),

-- Order 1630
(1630, 1, 12, 1, 1799.99, 0.05),
(1630, 2, 17, 2, 899.99, 0.00);
GO

SELECT COUNT(*) AS total_order_items
FROM sales.order_items;



USE BikeStores;
GO

SELECT 'brands' AS table_name, COUNT(*) AS total_records
FROM production.brands

UNION ALL
SELECT 'categories', COUNT(*) FROM production.categories

UNION ALL
SELECT 'products', COUNT(*) FROM production.products

UNION ALL
SELECT 'stocks', COUNT(*) FROM production.stocks

UNION ALL
SELECT 'customers', COUNT(*) FROM sales.customers

UNION ALL
SELECT 'stores', COUNT(*) FROM sales.stores

UNION ALL
SELECT 'staffs', COUNT(*) FROM sales.staffs

UNION ALL
SELECT 'orders', COUNT(*) FROM sales.orders

UNION ALL
SELECT 'order_items', COUNT(*) FROM sales.order_items;