-- ============================================
-- VIEWS FOR SIMPLIFIED QUERIES
-- Online Retail Store Database
-- ============================================

-- ============================================
-- 1. PRODUCT CATALOG VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_product_catalog AS
SELECT 
    p.product_id,
    p.product_name,
    p.description,
    c.category_name,
    s.supplier_name,
    p.unit_price,
    p.stock_quantity,
    p.reorder_level,
    CASE 
        WHEN p.stock_quantity <= p.reorder_level THEN 'Low Stock'
        WHEN p.stock_quantity = 0 THEN 'Out of Stock'
        ELSE 'In Stock'
    END AS stock_status,
    p.discontinued
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id;

-- ============================================
-- 2. ORDER SUMMARY VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT 
    o.order_id,
    o.order_date,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email AS customer_email,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    o.order_status,
    pm.method_name AS payment_method,
    o.total_amount,
    o.shipped_date,
    DATEDIFF(o.shipped_date, o.order_date) AS days_to_ship
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN employees e ON o.employee_id = e.employee_id
LEFT JOIN payment_methods pm ON o.payment_method_id = pm.payment_method_id;

-- ============================================
-- 3. CUSTOMER PROFILE VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_customer_profile AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    c.phone,
    CONCAT(c.city, ', ', c.state) AS location,
    c.registration_date,
    c.last_purchase_date,
    c.total_spent,
    COUNT(DISTINCT o.order_id) AS total_orders,
    CASE 
        WHEN c.total_spent >= 5000 THEN 'VIP'
        WHEN c.total_spent >= 2000 THEN 'Gold'
        WHEN c.total_spent >= 500 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status != 'Cancelled'
GROUP BY c.customer_id, customer_name, c.email, c.phone, location, 
         c.registration_date, c.last_purchase_date, c.total_spent;

-- ============================================
-- 4. SALES PERFORMANCE VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_sales_performance AS
SELECT 
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    e.department,
    COUNT(DISTINCT o.order_id) AS total_orders_processed,
    COALESCE(SUM(o.total_amount), 0) AS total_sales_amount,
    COALESCE(AVG(o.total_amount), 0) AS average_order_value
FROM employees e
LEFT JOIN orders o ON e.employee_id = o.employee_id AND o.order_status != 'Cancelled'
WHERE e.department = 'Sales'
GROUP BY e.employee_id, employee_name, e.job_title, e.department;

-- ============================================
-- 5. INVENTORY STATUS VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_inventory_status AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    s.email AS supplier_email,
    p.stock_quantity,
    p.reorder_level,
    p.unit_price,
    p.stock_quantity * p.unit_price AS inventory_value,
    CASE 
        WHEN p.stock_quantity = 0 THEN 'URGENT: Out of Stock'
        WHEN p.stock_quantity <= p.reorder_level THEN 'ACTION REQUIRED: Below Reorder Level'
        WHEN p.stock_quantity <= p.reorder_level * 1.5 THEN 'WARNING: Approaching Reorder Level'
        ELSE 'OK'
    END AS reorder_status
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE p.discontinued = FALSE;

-- ============================================
-- 6. TOP SELLING PRODUCTS VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_top_selling_products AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    COUNT(DISTINCT oi.order_id) AS times_ordered,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.line_total) AS total_revenue,
    AVG(oi.unit_price) AS average_selling_price,
    p.unit_price AS current_price,
    p.stock_quantity AS current_stock
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o ON oi.order_id = o.order_id
LEFT JOIN categories c ON p.category_id = c.category_id
WHERE o.order_status != 'Cancelled'
GROUP BY p.product_id, p.product_name, c.category_name, p.unit_price, p.stock_quantity
ORDER BY total_revenue DESC;

-- ============================================
-- 7. MONTHLY SALES SUMMARY VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_monthly_sales_summary AS
SELECT 
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    YEAR(o.order_date) AS sales_year,
    MONTH(o.order_date) AS month_number,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.total_amount) AS total_revenue,
    AVG(o.total_amount) AS average_order_value,
    SUM(oi.quantity) AS total_items_sold
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status != 'Cancelled'
GROUP BY sales_month, sales_year, month_number
ORDER BY sales_month DESC;

-- ============================================
-- 8. SUPPLIER PERFORMANCE VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_supplier_performance AS
SELECT 
    s.supplier_id,
    s.supplier_name,
    s.contact_person,
    s.email,
    s.rating AS supplier_rating,
    COUNT(DISTINCT p.product_id) AS products_supplied,
    SUM(p.stock_quantity) AS total_inventory_units,
    SUM(p.stock_quantity * p.unit_price) AS total_inventory_value,
    COALESCE(SUM(oi.quantity), 0) AS total_units_sold,
    COALESCE(SUM(oi.line_total), 0) AS total_revenue_generated
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o ON oi.order_id = o.order_id AND o.order_status != 'Cancelled'
GROUP BY s.supplier_id, s.supplier_name, s.contact_person, s.email, s.rating
ORDER BY total_revenue_generated DESC;

-- ============================================
-- 9. CUSTOMER PURCHASE HISTORY VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_customer_purchase_history AS
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_id,
    o.order_date,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.discount,
    oi.line_total,
    o.order_status
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
LEFT JOIN categories cat ON p.category_id = cat.category_id
ORDER BY c.customer_id, o.order_date DESC;

-- ============================================
-- 10. LOW STOCK ALERT VIEW
-- ============================================
CREATE OR REPLACE VIEW vw_low_stock_alert AS
SELECT 
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    s.email AS supplier_email,
    s.phone AS supplier_phone,
    p.stock_quantity,
    p.reorder_level,
    (p.reorder_level * 2) - p.stock_quantity AS recommended_order_quantity,
    p.unit_price,
    ((p.reorder_level * 2) - p.stock_quantity) * p.unit_price AS estimated_order_cost,
    CASE 
        WHEN p.stock_quantity = 0 THEN 1
        WHEN p.stock_quantity <= p.reorder_level * 0.5 THEN 2
        ELSE 3
    END AS priority_level
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE p.stock_quantity <= p.reorder_level 
  AND p.discontinued = FALSE
ORDER BY priority_level, p.stock_quantity;

-- ============================================
-- VIEWS CREATION COMPLETE
-- ============================================

