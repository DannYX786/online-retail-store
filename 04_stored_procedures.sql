-- ============================================
-- STORED PROCEDURES
-- Online Retail Store Database
-- ============================================

DELIMITER //

-- ============================================
-- 1. PROCEDURE: Add New Product
-- ============================================
CREATE PROCEDURE sp_add_product(
    IN p_product_name VARCHAR(200),
    IN p_description TEXT,
    IN p_category_id INT,
    IN p_supplier_id INT,
    IN p_unit_price DECIMAL(10,2),
    IN p_stock_quantity INT,
    IN p_reorder_level INT
)
BEGIN
    INSERT INTO products (
        product_name, description, category_id, supplier_id,
        unit_price, stock_quantity, reorder_level
    )
    VALUES (
        p_product_name, p_description, p_category_id, p_supplier_id,
        p_unit_price, p_stock_quantity, p_reorder_level
    );
    
    SELECT LAST_INSERT_ID() AS new_product_id;
END //

-- ============================================
-- 2. PROCEDURE: Register New Customer
-- ============================================
CREATE PROCEDURE sp_register_customer(
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_address VARCHAR(255),
    IN p_city VARCHAR(100),
    IN p_state VARCHAR(100),
    IN p_postal_code VARCHAR(20),
    IN p_country VARCHAR(100)
)
BEGIN
    DECLARE customer_exists INT;
    
    SELECT COUNT(*) INTO customer_exists
    FROM customers WHERE email = p_email;
    
    IF customer_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Customer with this email already exists';
    ELSE
        INSERT INTO customers (
            first_name, last_name, email, phone,
            address, city, state, postal_code, country
        )
        VALUES (
            p_first_name, p_last_name, p_email, p_phone,
            p_address, p_city, p_state, p_postal_code, p_country
        );
        
        SELECT LAST_INSERT_ID() AS new_customer_id;
    END IF;
END //

-- ============================================
-- 3. PROCEDURE: Create New Order
-- ============================================
CREATE PROCEDURE sp_create_order(
    IN p_customer_id INT,
    IN p_employee_id INT,
    IN p_payment_method_id INT,
    IN p_shipping_address VARCHAR(255),
    IN p_shipping_city VARCHAR(100),
    IN p_shipping_postal_code VARCHAR(20),
    IN p_shipping_country VARCHAR(100)
)
BEGIN
    INSERT INTO orders (
        customer_id, employee_id, payment_method_id,
        shipping_address, shipping_city, shipping_postal_code, shipping_country,
        order_status
    )
    VALUES (
        p_customer_id, p_employee_id, p_payment_method_id,
        p_shipping_address, p_shipping_city, p_shipping_postal_code, p_shipping_country,
        'Pending'
    );
    
    SELECT LAST_INSERT_ID() AS new_order_id;
END //

-- ============================================
-- 4. PROCEDURE: Add Item to Order
-- ============================================
CREATE PROCEDURE sp_add_order_item(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_discount DECIMAL(5,2)
)
BEGIN
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE v_stock INT;
    
    SELECT unit_price, stock_quantity 
    INTO v_unit_price, v_stock
    FROM products
    WHERE product_id = p_product_id;
    
    IF v_unit_price IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    END IF;
    
    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available';
    END IF;
    
    INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount)
    VALUES (p_order_id, p_product_id, p_quantity, v_unit_price, IFNULL(p_discount, 0));
    
    UPDATE orders
    SET total_amount = (
        SELECT SUM(line_total)
        FROM order_items
        WHERE order_id = p_order_id
    )
    WHERE order_id = p_order_id;
    
    SELECT 'Order item added successfully' AS message;
END //

-- ============================================
-- 5. PROCEDURE: Process Order
-- ============================================
CREATE PROCEDURE sp_process_order(
    IN p_order_id INT
)
BEGIN
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_stock INT;
    DECLARE done INT DEFAULT FALSE;
    
    DECLARE order_cursor CURSOR FOR
        SELECT product_id, quantity
        FROM order_items
        WHERE order_id = p_order_id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    START TRANSACTION;
    
    IF NOT EXISTS (
        SELECT 1 FROM orders 
        WHERE order_id = p_order_id AND order_status = 'Pending'
    ) THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order not found or already processed';
    END IF;
    
    OPEN order_cursor;
    
    read_loop: LOOP
        FETCH order_cursor INTO v_product_id, v_quantity;
        
        IF done THEN
            LEAVE read_loop;
        END IF;
        
        SELECT stock_quantity INTO v_stock
        FROM products
        WHERE product_id = v_product_id;
        
        IF v_stock < v_quantity THEN
            CLOSE order_cursor;
            ROLLBACK;
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for one or more products';
        END IF;
        
        UPDATE products
        SET stock_quantity = stock_quantity - v_quantity
        WHERE product_id = v_product_id;
        
        INSERT INTO inventory_logs (
            product_id, change_type, quantity_change, 
            old_quantity, new_quantity, notes
        )
        VALUES (
            v_product_id, 'Sale', -v_quantity,
            v_stock, v_stock - v_quantity,
            CONCAT('Order #', p_order_id)
        );
    END LOOP;
    
    CLOSE order_cursor;
    
    UPDATE orders
    SET order_status = 'Processing'
    WHERE order_id = p_order_id;
    
    COMMIT;
    
    SELECT 'Order processed successfully' AS message;
END //

-- ============================================
-- 6. PROCEDURE: Update Product Stock
-- ============================================
CREATE PROCEDURE sp_update_stock(
    IN p_product_id INT,
    IN p_quantity_change INT,
    IN p_change_type ENUM('Restock', 'Sale', 'Adjustment', 'Return'),
    IN p_employee_id INT,
    IN p_notes TEXT
)
BEGIN
    DECLARE v_old_quantity INT;
    DECLARE v_new_quantity INT;
    
    SELECT stock_quantity INTO v_old_quantity
    FROM products
    WHERE product_id = p_product_id;
    
    IF v_old_quantity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';
    END IF;
    
    SET v_new_quantity = v_old_quantity + p_quantity_change;
    
    IF v_new_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock quantity cannot be negative';
    END IF;
    
    UPDATE products
    SET stock_quantity = v_new_quantity
    WHERE product_id = p_product_id;
    
    INSERT INTO inventory_logs (
        product_id, change_type, quantity_change,
        old_quantity, new_quantity, changed_by, notes
    )
    VALUES (
        p_product_id, p_change_type, p_quantity_change,
        v_old_quantity, v_new_quantity, p_employee_id, p_notes
    );
    
    SELECT 'Stock updated successfully' AS message,
           v_old_quantity AS old_stock,
           v_new_quantity AS new_stock;
END //

-- ============================================
-- 7. PROCEDURE: Get Customer Order History
-- ============================================
CREATE PROCEDURE sp_get_customer_orders(
    IN p_customer_id INT
)
BEGIN
    SELECT 
        o.order_id,
        o.order_date,
        o.order_status,
        o.total_amount,
        o.shipped_date,
        pm.method_name AS payment_method,
        COUNT(oi.order_item_id) AS total_items
    FROM orders o
    LEFT JOIN payment_methods pm ON o.payment_method_id = pm.payment_method_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id
    GROUP BY o.order_id, o.order_date, o.order_status, o.total_amount, 
             o.shipped_date, pm.method_name
    ORDER BY o.order_date DESC;
END //

-- ============================================
-- 8. PROCEDURE: Generate Sales Report
-- ============================================
CREATE PROCEDURE sp_sales_report(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    SELECT 
        DATE(o.order_date) AS sale_date,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(DISTINCT o.customer_id) AS unique_customers,
        SUM(o.total_amount) AS total_revenue,
        AVG(o.total_amount) AS average_order_value,
        SUM(oi.quantity) AS total_items_sold
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    WHERE DATE(o.order_date) BETWEEN p_start_date AND p_end_date
      AND o.order_status != 'Cancelled'
    GROUP BY DATE(o.order_date)
    ORDER BY sale_date;
END //

-- ============================================
-- 9. PROCEDURE: Get Top Customers
-- ============================================
CREATE PROCEDURE sp_top_customers(
    IN p_limit INT
)
BEGIN
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        c.city,
        COUNT(DISTINCT o.order_id) AS total_orders,
        c.total_spent,
        c.last_purchase_date,
        CASE 
            WHEN c.total_spent >= 5000 THEN 'VIP'
            WHEN c.total_spent >= 2000 THEN 'Gold'
            WHEN c.total_spent >= 500 THEN 'Silver'
            ELSE 'Bronze'
        END AS customer_tier
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id AND o.order_status != 'Cancelled'
    GROUP BY c.customer_id, customer_name, c.email, c.city, 
             c.total_spent, c.last_purchase_date
    ORDER BY c.total_spent DESC
    LIMIT p_limit;
END //

-- ============================================
-- 10. PROCEDURE: Cancel Order
-- ============================================
CREATE PROCEDURE sp_cancel_order(
    IN p_order_id INT
)
BEGIN
    DECLARE v_order_status VARCHAR(20);
    DECLARE v_product_id INT;
    DECLARE v_quantity INT;
    DECLARE v_stock INT;
    DECLARE done INT DEFAULT FALSE;
    
    DECLARE order_cursor CURSOR FOR
        SELECT product_id, quantity
        FROM order_items
        WHERE order_id = p_order_id;
    
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    SELECT order_status INTO v_order_status
    FROM orders
    WHERE order_id = p_order_id;
    
    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order not found';
    END IF;
    
    IF v_order_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order is already cancelled';
    END IF;
    
    IF v_order_status IN ('Shipped', 'Delivered') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot cancel shipped or delivered orders';
    END IF;
    
    START TRANSACTION;
    
    IF v_order_status = 'Processing' THEN
        OPEN order_cursor;
        
        read_loop: LOOP
            FETCH order_cursor INTO v_product_id, v_quantity;
            
            IF done THEN
                LEAVE read_loop;
            END IF;
            
            SELECT stock_quantity INTO v_stock
            FROM products
            WHERE product_id = v_product_id;
            
            UPDATE products
            SET stock_quantity = stock_quantity + v_quantity
            WHERE product_id = v_product_id;
            
            INSERT INTO inventory_logs (
                product_id, change_type, quantity_change,
                old_quantity, new_quantity, notes
            )
            VALUES (
                v_product_id, 'Return', v_quantity,
                v_stock, v_stock + v_quantity,
                CONCAT('Order #', p_order_id, ' cancelled')
            );
        END LOOP;
        
        CLOSE order_cursor;
    END IF;
    
    UPDATE orders
    SET order_status = 'Cancelled'
    WHERE order_id = p_order_id;
    
    COMMIT;
    
    SELECT 'Order cancelled successfully' AS message;
END //

DELIMITER ;

-- ============================================
-- STORED PROCEDURES CREATION COMPLETE
-- ============================================

