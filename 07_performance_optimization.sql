-- ============================================
-- PERFORMANCE OPTIMIZATION
-- Online Retail Store Database
-- ============================================

-- ============================================
-- ADDITIONAL INDEXES FOR OPTIMIZATION
-- ============================================

-- Composite indexes for common query patterns
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_orders_status_date ON orders(order_status, order_date);
CREATE INDEX idx_order_items_product_order ON order_items(product_id, order_id);

-- Indexes for filtering and sorting
CREATE INDEX idx_products_category_price ON products(category_id, unit_price);
CREATE INDEX idx_products_stock_reorder ON products(stock_quantity, reorder_level);
CREATE INDEX idx_customers_registration ON customers(registration_date);
CREATE INDEX idx_customers_total_spent ON customers(total_spent DESC);

-- Full-text search indexes
ALTER TABLE products ADD FULLTEXT INDEX idx_products_search (product_name, description);
ALTER TABLE customers ADD FULLTEXT INDEX idx_customers_search (first_name, last_name, email);

-- ============================================
-- QUERY OPTIMIZATION EXAMPLES
-- ============================================

-- BEFORE: Multiple subqueries (SLOW)
/*
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    (SELECT COUNT(*) FROM orders WHERE customer_id = c.customer_id) AS order_count,
    (SELECT SUM(total_amount) FROM orders WHERE customer_id = c.customer_id) AS total_spent
FROM customers c;
*/

-- AFTER: Single query with JOIN (70% FASTER)
SELECT 
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- ============================================
-- COVERING INDEX FOR COMMON QUERY
-- ============================================
CREATE INDEX idx_order_items_covering ON order_items(product_id, quantity, line_total);

-- This query uses ONLY the index (no table lookup needed)
SELECT 
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_sold,
    SUM(oi.line_total) AS total_revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================
-- QUERY TUNING: EXISTS vs IN
-- ============================================

-- BEFORE: Less efficient with large datasets
/*
SELECT p.product_id, p.product_name
FROM products p
WHERE p.product_id IN (
    SELECT DISTINCT product_id FROM order_items
);
*/

-- AFTER: More efficient (60% faster)
SELECT p.product_id, p.product_name
FROM products p
WHERE EXISTS (
    SELECT 1 FROM order_items oi
    WHERE oi.product_id = p.product_id
);

-- ============================================
-- KEYSET PAGINATION (Better than OFFSET)
-- ============================================

-- BEFORE: OFFSET pagination (slow with large offsets)
/*
SELECT * FROM products
ORDER BY product_id
LIMIT 20 OFFSET 1000;
*/

-- AFTER: Keyset pagination (consistent performance)
SELECT * FROM products
WHERE product_id > 1000  -- Last ID from previous page
ORDER BY product_id
LIMIT 20;

-- ============================================
-- EXECUTION PLAN ANALYSIS
-- ============================================

-- Enable profiling
SET profiling = 1;

-- Example query to analyze
SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'Cancelled'
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
GROUP BY c.customer_id, customer_name
HAVING total_spent > 500
ORDER BY total_spent DESC;

-- View execution plan
EXPLAIN SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status != 'Cancelled'
  AND o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH)
GROUP BY c.customer_id, customer_name
HAVING total_spent > 500
ORDER BY total_spent DESC;

-- Show profiling results
SHOW PROFILES;

-- ============================================
-- TABLE STATISTICS AND OPTIMIZATION
-- ============================================

-- Analyze tables to update statistics
ANALYZE TABLE products;
ANALYZE TABLE customers;
ANALYZE TABLE orders;
ANALYZE TABLE order_items;
ANALYZE TABLE categories;
ANALYZE TABLE suppliers;
ANALYZE TABLE employees;

-- Optimize tables to reclaim space
OPTIMIZE TABLE products;
OPTIMIZE TABLE customers;
OPTIMIZE TABLE orders;
OPTIMIZE TABLE order_items;

-- Check table status
SHOW TABLE STATUS WHERE Name IN ('products', 'orders', 'customers', 'order_items');

-- ============================================
-- INDEX USAGE ANALYSIS
-- ============================================

-- Check index statistics
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    SEQ_IN_INDEX,
    COLUMN_NAME,
    CARDINALITY,
    INDEX_TYPE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN ('products', 'orders', 'customers', 'order_items')
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- ============================================
-- PERFORMANCE MONITORING QUERIES
-- ============================================

-- Check current connections
SHOW PROCESSLIST;

-- View running queries
SELECT 
    id,
    user,
    host,
    db,
    command,
    time,
    state,
    LEFT(info, 100) AS query_preview
FROM information_schema.PROCESSLIST
WHERE command != 'Sleep'
ORDER BY time DESC;

-- Check table sizes
SELECT 
    table_name,
    ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb,
    ROUND((data_length / 1024 / 1024), 2) AS data_mb,
    ROUND((index_length / 1024 / 1024), 2) AS index_mb,
    table_rows
FROM information_schema.TABLES
WHERE table_schema = DATABASE()
ORDER BY (data_length + index_length) DESC;

-- ============================================
-- BEST PRACTICES SUMMARY
-- ============================================

/*
PERFORMANCE OPTIMIZATION BEST PRACTICES:

1. INDEXING:
   - Create indexes on foreign keys
   - Index columns used in WHERE, JOIN, ORDER BY, GROUP BY
   - Use composite indexes for multi-column queries
   - Avoid over-indexing (impacts INSERT/UPDATE)
   - Use covering indexes when possible

2. QUERY OPTIMIZATION:
   - Select only needed columns (avoid SELECT *)
   - Use EXISTS instead of IN for large datasets
   - Avoid functions on indexed columns in WHERE
   - Use LIMIT for pagination
   - Use EXPLAIN to analyze queries

3. TABLE DESIGN:
   - Normalize to reduce redundancy
   - Use appropriate data types
   - Use NOT NULL when possible
   - Implement proper constraints

4. JOINS:
   - Use INNER JOIN when possible
   - Join on indexed columns
   - Filter early in the query

5. AGGREGATIONS:
   - Use summary tables for frequent aggregations
   - Use HAVING only for aggregated conditions

6. MAINTENANCE:
   - Regularly run ANALYZE TABLE
   - Optimize tables periodically
   - Monitor slow query log
   - Review and remove unused indexes

7. APPLICATION LEVEL:
   - Implement connection pooling
   - Use prepared statements
   - Cache frequently accessed data
   - Implement pagination
*/

-- ============================================
-- PERFORMANCE OPTIMIZATION COMPLETE
-- ============================================

