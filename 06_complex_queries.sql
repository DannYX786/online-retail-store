-- ============================================
-- COMPLEX ANALYTICAL QUERIES
-- Online Retail Store Database
-- Using CTEs, Window Functions, and Advanced SQL
-- ============================================

-- ============================================
-- 1. SALES TREND ANALYSIS WITH WINDOW FUNCTIONS
-- ============================================
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(total_amount) AS monthly_revenue,
        COUNT(DISTINCT order_id) AS monthly_orders,
        COUNT(DISTINCT customer_id) AS unique_customers
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY sales_month
)
SELECT 
    sales_month,
    monthly_revenue,
    monthly_orders,
    unique_customers,
    SUM(monthly_revenue) OVER (ORDER BY sales_month) AS running_total_revenue,
    AVG(monthly_revenue) OVER (
        ORDER BY sales_month 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS three_month_moving_avg,
    LAG(monthly_revenue, 1) OVER (ORDER BY sales_month) AS previous_month_revenue,
    ROUND(
        ((monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY sales_month)) / 
         LAG(monthly_revenue, 1) OVER (ORDER BY sales_month)) * 100, 
        2
    ) AS month_over_month_growth_pct
FROM monthly_sales
ORDER BY sales_month;

-- ============================================
-- 2. CUSTOMER SEGMENTATION WITH RFM ANALYSIS
-- ============================================
WITH customer_rfm AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(o.total_amount) AS monetary_value
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status != 'Cancelled'
    GROUP BY c.customer_id, customer_name, c.email
),
rfm_scores AS (
    SELECT 
        customer_id,
        customer_name,
        email,
        recency_days,
        frequency,
        monetary_value,
        NTILE(5) OVER (ORDER BY recency_days ASC) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency DESC) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary_value DESC) AS monetary_score
    FROM customer_rfm
)
SELECT 
    customer_id,
    customer_name,
    email,
    recency_days,
    frequency,
    ROUND(monetary_value, 2) AS monetary_value,
    recency_score,
    frequency_score,
    monetary_score,
    (recency_score + frequency_score + monetary_score) AS rfm_total_score,
    CASE 
        WHEN (recency_score + frequency_score + monetary_score) >= 13 THEN 'Champions'
        WHEN (recency_score + frequency_score + monetary_score) >= 10 THEN 'Loyal Customers'
        WHEN (recency_score + frequency_score + monetary_score) >= 7 THEN 'Potential Loyalists'
        WHEN (recency_score + frequency_score + monetary_score) >= 5 THEN 'At Risk'
        ELSE 'Lost Customers'
    END AS customer_segment
FROM rfm_scores
ORDER BY rfm_total_score DESC;

-- ============================================
-- 3. PRODUCT PERFORMANCE RANKING BY CATEGORY
-- ============================================
WITH product_sales AS (
    SELECT 
        p.product_id,
        p.product_name,
        c.category_name,
        SUM(oi.quantity) AS total_units_sold,
        SUM(oi.line_total) AS total_revenue,
        COUNT(DISTINCT oi.order_id) AS times_ordered,
        AVG(oi.unit_price) AS avg_selling_price
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.order_id 
        AND o.order_status != 'Cancelled'
    GROUP BY p.product_id, p.product_name, c.category_name
)
SELECT 
    category_name,
    product_name,
    total_units_sold,
    ROUND(total_revenue, 2) AS total_revenue,
    times_ordered,
    ROUND(avg_selling_price, 2) AS avg_selling_price,
    RANK() OVER (PARTITION BY category_name ORDER BY total_revenue DESC) AS revenue_rank,
    DENSE_RANK() OVER (PARTITION BY category_name ORDER BY total_units_sold DESC) AS units_rank,
    ROUND(
        total_revenue / SUM(total_revenue) OVER (PARTITION BY category_name) * 100, 
        2
    ) AS pct_of_category_revenue
FROM product_sales
WHERE total_revenue > 0
ORDER BY category_name, revenue_rank;

-- ============================================
-- 4. CUSTOMER LIFETIME VALUE (CLV) CALCULATION
-- ============================================
WITH customer_metrics AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.registration_date,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(o.total_amount) AS total_spent,
        AVG(o.total_amount) AS avg_order_value,
        MAX(o.order_date) AS last_order_date,
        DATEDIFF(MAX(o.order_date), c.registration_date) AS customer_lifespan_days,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_order
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status != 'Cancelled'
    GROUP BY c.customer_id, customer_name, c.registration_date
    HAVING total_orders > 0
)
SELECT 
    customer_id,
    customer_name,
    total_orders,
    ROUND(total_spent, 2) AS total_spent,
    ROUND(avg_order_value, 2) AS avg_order_value,
    customer_lifespan_days,
    days_since_last_order,
    ROUND(
        total_spent / NULLIF(customer_lifespan_days, 0) * 365, 
        2
    ) AS annual_value,
    ROUND(
        (total_spent / NULLIF(customer_lifespan_days, 0) * 365) * 3, 
        2
    ) AS predicted_3year_clv,
    CASE 
        WHEN days_since_last_order <= 30 THEN 'Active'
        WHEN days_since_last_order <= 90 THEN 'Cooling Down'
        WHEN days_since_last_order <= 180 THEN 'At Risk'
        ELSE 'Churned'
    END AS customer_status
FROM customer_metrics
ORDER BY predicted_3year_clv DESC;

-- ============================================
-- 5. COHORT ANALYSIS - Customer Retention
-- ============================================
WITH customer_cohorts AS (
    SELECT 
        customer_id,
        DATE_FORMAT(MIN(order_date), '%Y-%m') AS cohort_month,
        DATE_FORMAT(order_date, '%Y-%m') AS order_month
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY customer_id, order_month
),
cohort_data AS (
    SELECT 
        cohort_month,
        order_month,
        COUNT(DISTINCT customer_id) AS customers,
        PERIOD_DIFF(
            CAST(REPLACE(order_month, '-', '') AS UNSIGNED),
            CAST(REPLACE(cohort_month, '-', '') AS UNSIGNED)
        ) AS months_since_first_purchase
    FROM customer_cohorts
    GROUP BY cohort_month, order_month
),
cohort_sizes AS (
    SELECT 
        cohort_month,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM customer_cohorts
    WHERE cohort_month = order_month
    GROUP BY cohort_month
)
SELECT 
    cd.cohort_month,
    cs.cohort_size AS initial_customers,
    cd.months_since_first_purchase,
    cd.customers AS retained_customers,
    ROUND(cd.customers / cs.cohort_size * 100, 2) AS retention_rate_pct
FROM cohort_data cd
JOIN cohort_sizes cs ON cd.cohort_month = cs.cohort_month
ORDER BY cd.cohort_month, cd.months_since_first_purchase;

-- ============================================
-- 6. PRODUCT AFFINITY ANALYSIS
-- ============================================
WITH product_pairs AS (
    SELECT 
        oi1.product_id AS product_a_id,
        p1.product_name AS product_a_name,
        oi2.product_id AS product_b_id,
        p2.product_name AS product_b_name,
        COUNT(DISTINCT oi1.order_id) AS times_bought_together
    FROM order_items oi1
    JOIN order_items oi2 ON oi1.order_id = oi2.order_id 
        AND oi1.product_id < oi2.product_id
    JOIN products p1 ON oi1.product_id = p1.product_id
    JOIN products p2 ON oi2.product_id = p2.product_id
    GROUP BY oi1.product_id, p1.product_name, oi2.product_id, p2.product_name
    HAVING times_bought_together >= 2
)
SELECT 
    product_a_name,
    product_b_name,
    times_bought_together,
    RANK() OVER (ORDER BY times_bought_together DESC) AS affinity_rank
FROM product_pairs
ORDER BY times_bought_together DESC
LIMIT 20;

-- ============================================
-- 7. INVENTORY TURNOVER ANALYSIS
-- ============================================
WITH product_turnover AS (
    SELECT 
        p.product_id,
        p.product_name,
        c.category_name,
        p.stock_quantity,
        p.unit_price,
        p.stock_quantity * p.unit_price AS inventory_value,
        COALESCE(SUM(oi.quantity), 0) AS units_sold_last_6months,
        COALESCE(SUM(oi.line_total), 0) AS revenue_last_6months
    FROM products p
    LEFT JOIN categories c ON p.category_id = c.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.order_id 
        AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
        AND o.order_status != 'Cancelled'
    WHERE p.discontinued = FALSE
    GROUP BY p.product_id, p.product_name, c.category_name, 
             p.stock_quantity, p.unit_price
)
SELECT 
    product_name,
    category_name,
    stock_quantity,
    ROUND(inventory_value, 2) AS inventory_value,
    units_sold_last_6months,
    ROUND(revenue_last_6months, 2) AS revenue_last_6months,
    CASE 
        WHEN stock_quantity > 0 THEN ROUND(units_sold_last_6months / stock_quantity, 2)
        ELSE NULL
    END AS turnover_ratio,
    CASE 
        WHEN units_sold_last_6months > 0 THEN ROUND(stock_quantity / (units_sold_last_6months / 180), 0)
        ELSE NULL
    END AS days_of_inventory,
    CASE 
        WHEN stock_quantity > 0 AND units_sold_last_6months / stock_quantity < 0.5 THEN 'Slow Moving'
        WHEN stock_quantity > 0 AND units_sold_last_6months / stock_quantity >= 2 THEN 'Fast Moving'
        WHEN units_sold_last_6months = 0 THEN 'No Sales'
        ELSE 'Normal'
    END AS movement_category
FROM product_turnover
ORDER BY turnover_ratio DESC;

-- ============================================
-- 8. EMPLOYEE PERFORMANCE COMPARISON
-- ============================================
WITH employee_sales AS (
    SELECT 
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.job_title,
        e.department,
        COUNT(DISTINCT o.order_id) AS orders_processed,
        SUM(o.total_amount) AS total_sales,
        AVG(o.total_amount) AS avg_order_value,
        COUNT(DISTINCT o.customer_id) AS unique_customers
    FROM employees e
    LEFT JOIN orders o ON e.employee_id = o.employee_id 
        AND o.order_status != 'Cancelled'
    WHERE e.department = 'Sales' AND e.active = TRUE
    GROUP BY e.employee_id, employee_name, e.job_title, e.department
)
SELECT 
    employee_name,
    job_title,
    orders_processed,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(avg_order_value, 2) AS avg_order_value,
    unique_customers,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank,
    ROUND(
        total_sales / SUM(total_sales) OVER () * 100, 
        2
    ) AS pct_of_total_sales,
    ROUND(
        total_sales - AVG(total_sales) OVER (), 
        2
    ) AS variance_from_avg
FROM employee_sales
ORDER BY total_sales DESC;

-- ============================================
-- 9. SEASONAL SALES PATTERNS
-- ============================================
WITH daily_sales AS (
    SELECT 
        DATE(order_date) AS sale_date,
        YEAR(order_date) AS sale_year,
        QUARTER(order_date) AS sale_quarter,
        MONTH(order_date) AS sale_month,
        SUM(total_amount) AS daily_revenue,
        COUNT(DISTINCT order_id) AS daily_orders
    FROM orders
    WHERE order_status != 'Cancelled'
    GROUP BY sale_date, sale_year, sale_quarter, sale_month
)
SELECT 
    sale_year,
    sale_quarter,
    sale_month,
    SUM(daily_revenue) AS quarterly_revenue,
    AVG(daily_revenue) AS avg_daily_revenue,
    SUM(daily_orders) AS total_orders,
    ROUND(
        SUM(daily_revenue) / SUM(SUM(daily_revenue)) OVER (PARTITION BY sale_year) * 100,
        2
    ) AS pct_of_annual_revenue,
    RANK() OVER (PARTITION BY sale_year ORDER BY SUM(daily_revenue) DESC) AS quarter_rank
FROM daily_sales
GROUP BY sale_year, sale_quarter, sale_month
ORDER BY sale_year, sale_quarter;

-- ============================================
-- 10. CUSTOMER CHURN PREDICTION
-- ============================================
WITH customer_activity AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        c.total_spent,
        COUNT(DISTINCT o.order_id) AS total_orders,
        MAX(o.order_date) AS last_order_date,
        MIN(o.order_date) AS first_order_date,
        DATEDIFF(CURRENT_DATE, MAX(o.order_date)) AS days_since_last_order,
        DATEDIFF(MAX(o.order_date), MIN(o.order_date)) AS customer_lifetime_days,
        AVG(DATEDIFF(
            o.order_date,
            LAG(o.order_date) OVER (PARTITION BY c.customer_id ORDER BY o.order_date)
        )) AS avg_days_between_orders
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id 
        AND o.order_status != 'Cancelled'
    GROUP BY c.customer_id, customer_name, c.email, c.total_spent
    HAVING total_orders > 0
)
SELECT 
    customer_id,
    customer_name,
    email,
    ROUND(total_spent, 2) AS total_spent,
    total_orders,
    last_order_date,
    days_since_last_order,
    ROUND(avg_days_between_orders, 0) AS avg_days_between_orders,
    CASE 
        WHEN days_since_last_order > (avg_days_between_orders * 2) THEN 'High Risk'
        WHEN days_since_last_order > avg_days_between_orders THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS churn_risk,
    CASE 
        WHEN days_since_last_order > (avg_days_between_orders * 2) THEN 'Send re-engagement email'
        WHEN days_since_last_order > avg_days_between_orders THEN 'Send promotional offer'
        ELSE 'Continue regular communication'
    END AS recommended_action
FROM customer_activity
WHERE days_since_last_order > 30
ORDER BY days_since_last_order DESC, total_spent DESC;

-- ============================================
-- 11. REVENUE ATTRIBUTION BY CATEGORY
-- ============================================
WITH category_revenue AS (
    SELECT 
        c.category_name,
        SUM(oi.line_total) AS total_revenue,
        SUM(oi.quantity) AS total_units_sold,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(DISTINCT p.product_id) AS products_in_category,
        AVG(oi.unit_price) AS avg_price_point
    FROM categories c
    LEFT JOIN products p ON c.category_id = p.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o ON oi.order_id = o.order_id 
        AND o.order_status != 'Cancelled'
    GROUP BY c.category_name
)
SELECT 
    category_name,
    ROUND(total_revenue, 2) AS total_revenue,
    total_units_sold,
    total_orders,
    products_in_category,
    ROUND(avg_price_point, 2) AS avg_price_point,
    ROUND(total_revenue / SUM(total_revenue) OVER () * 100, 2) AS revenue_contribution_pct,
    ROUND(total_revenue / NULLIF(products_in_category, 0), 2) AS revenue_per_product,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM category_revenue
WHERE total_revenue > 0
ORDER BY total_revenue DESC;

-- ============================================
-- 12. RECURSIVE CTE - EMPLOYEE HIERARCHY
-- ============================================
WITH RECURSIVE employee_hierarchy AS (
    SELECT 
        employee_id,
        CONCAT(first_name, ' ', last_name) AS employee_name,
        job_title,
        department,
        manager_id,
        salary,
        1 AS level,
        CAST(CONCAT(first_name, ' ', last_name) AS CHAR(500)) AS hierarchy_path
    FROM employees
    WHERE manager_id IS NULL
    
    UNION ALL
    
    SELECT 
        e.employee_id,
        CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
        e.job_title,
        e.department,
        e.manager_id,
        e.salary,
        eh.level + 1,
        CONCAT(eh.hierarchy_path, ' > ', e.first_name, ' ', e.last_name)
    FROM employees e
    INNER JOIN employee_hierarchy eh ON e.manager_id = eh.employee_id
)
SELECT 
    employee_id,
    employee_name,
    job_title,
    department,
    ROUND(salary, 2) AS salary,
    level,
    hierarchy_path
FROM employee_hierarchy
ORDER BY level, employee_name;

-- ============================================
-- COMPLEX QUERIES COMPLETE
-- ============================================

