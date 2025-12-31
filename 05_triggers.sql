-- ============================================
-- TRIGGERS
-- Online Retail Store Database
-- ============================================

DELIMITER //

-- ============================================
-- 1. TRIGGER: Update Product Timestamp
-- ============================================
CREATE TRIGGER trg_products_before_update
BEFORE UPDATE ON products
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
END //

-- ============================================
-- 2. TRIGGER: Validate Product Price
-- ============================================
CREATE TRIGGER trg_products_validate_price
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    IF NEW.unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product price must be positive';
    END IF;
    
    IF NEW.stock_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock quantity cannot be negative';
    END IF;
END //

-- ============================================
-- 3. TRIGGER: Update Customer Last Purchase Date
-- ============================================
CREATE TRIGGER trg_orders_after_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE customers
    SET last_purchase_date = NEW.order_date
    WHERE customer_id = NEW.customer_id;
END //

-- ============================================
-- 4. TRIGGER: Update Customer Total Spent
-- ============================================
CREATE TRIGGER trg_orders_after_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF NEW.order_status = 'Delivered' AND OLD.order_status != 'Delivered' THEN
        UPDATE customers
        SET total_spent = total_spent + NEW.total_amount
        WHERE customer_id = NEW.customer_id;
    END IF;
    
    IF NEW.order_status = 'Cancelled' AND OLD.order_status = 'Delivered' THEN
        UPDATE customers
        SET total_spent = total_spent - NEW.total_amount
        WHERE customer_id = NEW.customer_id;
    END IF;
END //

-- ============================================
-- 5. TRIGGER: Validate Order Item Quantity
-- ============================================
CREATE TRIGGER trg_order_items_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order quantity must be greater than zero';
    END IF;
    
    IF NEW.discount < 0 OR NEW.discount > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Discount must be between 0 and 100';
    END IF;
END //

-- ============================================
-- 6. TRIGGER: Update Order Total After Item Insert
-- ============================================
CREATE TRIGGER trg_order_items_after_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET total_amount = (
        SELECT SUM(line_total)
        FROM order_items
        WHERE order_id = NEW.order_id
    )
    WHERE order_id = NEW.order_id;
END //

-- ============================================
-- 7. TRIGGER: Update Order Total After Item Update
-- ============================================
CREATE TRIGGER trg_order_items_after_update
AFTER UPDATE ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET total_amount = (
        SELECT SUM(line_total)
        FROM order_items
        WHERE order_id = NEW.order_id
    )
    WHERE order_id = NEW.order_id;
END //

-- ============================================
-- 8. TRIGGER: Update Order Total After Item Delete
-- ============================================
CREATE TRIGGER trg_order_items_after_delete
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET total_amount = COALESCE((
        SELECT SUM(line_total)
        FROM order_items
        WHERE order_id = OLD.order_id
    ), 0)
    WHERE order_id = OLD.order_id;
END //

-- ============================================
-- 9. TRIGGER: Prevent Deletion of Products with Orders
-- ============================================
CREATE TRIGGER trg_products_before_delete
BEFORE DELETE ON products
FOR EACH ROW
BEGIN
    DECLARE order_count INT;
    
    SELECT COUNT(*) INTO order_count
    FROM order_items
    WHERE product_id = OLD.product_id;
    
    IF order_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete product with existing orders. Mark as discontinued instead.';
    END IF;
END //

-- ============================================
-- 10. TRIGGER: Log Inventory Changes
-- ============================================
CREATE TRIGGER trg_products_after_update_stock
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.stock_quantity != OLD.stock_quantity THEN
        INSERT INTO inventory_logs (
            product_id,
            change_type,
            quantity_change,
            old_quantity,
            new_quantity,
            notes
        )
        VALUES (
            NEW.product_id,
            'Adjustment',
            NEW.stock_quantity - OLD.stock_quantity,
            OLD.stock_quantity,
            NEW.stock_quantity,
            'Automatic log from stock update'
        );
    END IF;
END //

-- ============================================
-- 11. TRIGGER: Validate Employee Salary
-- ============================================
CREATE TRIGGER trg_employees_before_insert
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary cannot be negative';
    END IF;
    
    IF NEW.hire_date > CURRENT_DATE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hire date cannot be in the future';
    END IF;
END //

-- ============================================
-- 12. TRIGGER: Validate Supplier Rating
-- ============================================
CREATE TRIGGER trg_suppliers_before_insert
BEFORE INSERT ON suppliers
FOR EACH ROW
BEGIN
    IF NEW.rating IS NOT NULL AND (NEW.rating < 0 OR NEW.rating > 5) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Supplier rating must be between 0 and 5';
    END IF;
END //

DELIMITER ;

-- ============================================
-- TRIGGERS CREATION COMPLETE
-- ============================================

