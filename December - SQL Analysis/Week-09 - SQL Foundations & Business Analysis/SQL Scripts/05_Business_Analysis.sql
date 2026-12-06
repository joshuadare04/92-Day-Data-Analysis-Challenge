USE BikeStores;
GO

-- =========================================
-- WEEK 9: ADVANCED SQL BUSINESS ANALYSIS
-- PROJECT: RETAIL BUSINESS PERFORMANCE
-- DAY 66
-- =========================================

-- 1. Rank products by revenue within each category

WITH ProductRevenue AS (
    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
            AS total_revenue
    FROM sales.order_items oi
    JOIN production.products p
        ON oi.product_id = p.product_id
    JOIN production.categories c
        ON p.category_id = c.category_id
    GROUP BY
        p.product_id,
        p.product_name,
        c.category_name
)

SELECT
    category_name,
    product_name,
    total_revenue,
    DENSE_RANK() OVER (
        PARTITION BY category_name
        ORDER BY total_revenue DESC
    ) AS category_rank
FROM ProductRevenue
ORDER BY
    category_name,
    category_rank;


    -- 2. Monthly revenue and cumulative revenue

WITH MonthlyRevenue AS (
    SELECT
        FORMAT(o.order_date, 'yyyy-MM') AS sales_month,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
            AS monthly_revenue
    FROM sales.orders o
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY FORMAT(o.order_date, 'yyyy-MM')
)

SELECT
    sales_month,
    monthly_revenue,
    SUM(monthly_revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
FROM MonthlyRevenue
ORDER BY sales_month;


-- 3. Customer revenue ranking and contribution

WITH CustomerRevenue AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
            AS total_spending
    FROM sales.customers c
    JOIN sales.orders o
        ON c.customer_id = o.customer_id
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT
    customer_name,
    total_spending,

    RANK() OVER (
        ORDER BY total_spending DESC
    ) AS customer_rank,

    SUM(total_spending) OVER () AS total_business_revenue,

    ROUND(
        total_spending * 100.0 /
        SUM(total_spending) OVER (), 2
    ) AS revenue_contribution_percentage

FROM CustomerRevenue
ORDER BY customer_rank;


-- 4. Store revenue ranking and contribution

WITH StoreRevenue AS (
    SELECT
        s.store_id,
        s.store_name,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount))
            AS total_revenue
    FROM sales.stores s
    JOIN sales.orders o
        ON s.store_id = o.store_id
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        s.store_id,
        s.store_name
)

SELECT
    store_name,
    total_revenue,

    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS revenue_rank,

    ROUND(
        total_revenue * 100.0 /
        SUM(total_revenue) OVER (), 2
    ) AS revenue_contribution_percentage

FROM StoreRevenue
ORDER BY revenue_rank;


-- 5. Month-over-month revenue growth

WITH MonthlyRevenue AS (
    SELECT
        FORMAT(o.order_date, 'yyyy-MM') AS sales_month,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS monthly_revenue
    FROM sales.orders o
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY FORMAT(o.order_date, 'yyyy-MM')
),

RevenueComparison AS (
    SELECT
        sales_month,
        monthly_revenue,

        LAG(monthly_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM MonthlyRevenue
)

SELECT
    sales_month,
    monthly_revenue,
    previous_month_revenue,

    ROUND(
        (monthly_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0),
        2
    ) AS month_over_month_growth_percentage

FROM RevenueComparison
ORDER BY sales_month;


-- 6. Staff performance ranking

WITH StaffRevenue AS (
    SELECT
        st.staff_id,
        CONCAT(st.first_name, ' ', st.last_name) AS staff_name,
        s.store_name,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_revenue
    FROM sales.staffs st
    JOIN sales.orders o
        ON st.staff_id = o.staff_id
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    JOIN sales.stores s
        ON st.store_id = s.store_id
    GROUP BY
        st.staff_id,
        st.first_name,
        st.last_name,
        s.store_name
)

SELECT
    staff_name,
    store_name,
    total_orders,
    total_revenue,

    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS performance_rank

FROM StaffRevenue
ORDER BY performance_rank;


-- 7. Products performing above average

WITH ProductRevenue AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_revenue
    FROM production.products p
    JOIN sales.order_items oi
        ON p.product_id = oi.product_id
    GROUP BY
        p.product_id,
        p.product_name
),

AverageRevenue AS (
    SELECT
        AVG(total_revenue) AS average_product_revenue
    FROM ProductRevenue
)

SELECT
    pr.product_name,
    pr.total_revenue,
    ar.average_product_revenue

FROM ProductRevenue pr
CROSS JOIN AverageRevenue ar
WHERE pr.total_revenue > ar.average_product_revenue
ORDER BY pr.total_revenue DESC;


-- 8. Repeat customer analysis

WITH CustomerOrders AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_spending
    FROM sales.customers c
    JOIN sales.orders o
        ON c.customer_id = o.customer_id
    JOIN sales.order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name
)

SELECT
    customer_name,
    total_orders,
    total_spending,
    ROUND(
        total_spending / total_orders,
        2
    ) AS average_order_value
FROM CustomerOrders
WHERE total_orders > 1
ORDER BY total_spending DESC;



-- 9. Products with below-average inventory

WITH ProductStock AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(s.quantity) AS total_stock
    FROM production.products p
    JOIN production.stocks s
        ON p.product_id = s.product_id
    GROUP BY
        p.product_id,
        p.product_name
),

AverageStock AS (
    SELECT
        AVG(CAST(total_stock AS DECIMAL(10,2)))
            AS average_stock
    FROM ProductStock
)

SELECT
    ps.product_name,
    ps.total_stock,
    ast.average_stock
FROM ProductStock ps
CROSS JOIN AverageStock ast
WHERE ps.total_stock < ast.average_stock
ORDER BY ps.total_stock;


-- 10. Product revenue contribution

WITH ProductRevenue AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(
            oi.quantity * oi.list_price * (1 - oi.discount)
        ) AS total_revenue
    FROM production.products p
    JOIN sales.order_items oi
        ON p.product_id = oi.product_id
    GROUP BY
        p.product_id,
        p.product_name
)

SELECT
    product_name,
    total_revenue,

    ROUND(
        total_revenue * 100.0 /
        SUM(total_revenue) OVER (),
        2
    ) AS revenue_contribution_percentage

FROM ProductRevenue
ORDER BY total_revenue DESC;


-- 11. Inventory Distribution Across Stores

SELECT
    p.product_name,
    SUM(CASE WHEN s.store_id = 0 THEN s.quantity ELSE 0 END) AS new_york_stock,
    SUM(CASE WHEN s.store_id = 1 THEN s.quantity ELSE 0 END) AS california_stock,
    SUM(CASE WHEN s.store_id = 2 THEN s.quantity ELSE 0 END) AS texas_stock,
    SUM(s.quantity) AS total_stock
FROM production.products p
JOIN production.stocks s
    ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name
ORDER BY p.product_name;


SELECT
    CASE o.order_status
        WHEN 1 THEN 'Pending'
        WHEN 2 THEN 'Processing'
        WHEN 3 THEN 'Rejected'
        WHEN 4 THEN 'Completed'
    END AS order_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_order_value
FROM sales.orders o
JOIN sales.order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY o.order_status;



SELECT
    COUNT(*) AS total_completed_orders,
    SUM(CASE
        WHEN shipped_date <= required_date THEN 1
        ELSE 0
    END) AS on_time_orders,
    SUM(CASE
        WHEN shipped_date > required_date THEN 1
        ELSE 0
    END) AS late_orders,
    ROUND(
        SUM(CASE WHEN shipped_date <= required_date THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS on_time_delivery_percentage,
    ROUND(
        SUM(CASE WHEN shipped_date > required_date THEN 1.0 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM sales.orders
WHERE order_status = 4;