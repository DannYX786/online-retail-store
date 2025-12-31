-- ============================================
-- SAMPLE DATA INSERTION
-- Online Retail Store Database
-- ============================================

-- ============================================
-- 1. INSERT CATEGORIES
-- ============================================
INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and accessories'),
('Clothing', 'Apparel and fashion items'),
('Books', 'Physical and digital books'),
('Home & Garden', 'Home improvement and garden supplies'),
('Sports & Outdoors', 'Sports equipment and outdoor gear'),
('Toys & Games', 'Children toys and board games'),
('Health & Beauty', 'Personal care and beauty products'),
('Automotive', 'Car parts and accessories'),
('Food & Beverages', 'Packaged food and drinks'),
('Office Supplies', 'Stationery and office equipment'),
('Jewelry', 'Jewelry and watches'),
('Pet Supplies', 'Pet food and accessories');

-- ============================================
-- 2. INSERT SUPPLIERS
-- ============================================
INSERT INTO suppliers (supplier_name, contact_person, email, phone, address, city, country, rating) VALUES
('TechWorld Inc', 'John Smith', 'john@techworld.com', '+1-555-0101', '123 Tech Street', 'San Francisco', 'USA', 4.5),
('Fashion Hub Ltd', 'Sarah Johnson', 'sarah@fashionhub.com', '+1-555-0102', '456 Fashion Ave', 'New York', 'USA', 4.8),
('BookMasters Co', 'Michael Brown', 'michael@bookmasters.com', '+1-555-0103', '789 Library Road', 'Boston', 'USA', 4.3),
('HomeStyle Suppliers', 'Emily Davis', 'emily@homestyle.com', '+1-555-0104', '321 Home Blvd', 'Chicago', 'USA', 4.6),
('SportsPro International', 'David Wilson', 'david@sportspro.com', '+1-555-0105', '654 Sports Lane', 'Denver', 'USA', 4.7),
('ToyBox Wholesale', 'Lisa Anderson', 'lisa@toybox.com', '+1-555-0106', '987 Play Street', 'Los Angeles', 'USA', 4.4),
('Beauty Essentials', 'Jennifer Taylor', 'jennifer@beautyessentials.com', '+1-555-0107', '147 Beauty Ave', 'Miami', 'USA', 4.9),
('AutoParts Direct', 'Robert Martinez', 'robert@autoparts.com', '+1-555-0108', '258 Auto Road', 'Detroit', 'USA', 4.2),
('Gourmet Foods Inc', 'Amanda Garcia', 'amanda@gourmetfoods.com', '+1-555-0109', '369 Food Street', 'Seattle', 'USA', 4.5),
('Office Depot Wholesale', 'Christopher Lee', 'chris@officedepot.com', '+1-555-0110', '741 Office Blvd', 'Austin', 'USA', 4.6),
('Luxury Jewels Co', 'Michelle White', 'michelle@luxuryjewels.com', '+1-555-0111', '852 Diamond Ave', 'Las Vegas', 'USA', 4.8),
('PetCare Suppliers', 'Daniel Harris', 'daniel@petcare.com', '+1-555-0112', '963 Pet Lane', 'Portland', 'USA', 4.7);

-- ============================================
-- 3. INSERT PRODUCTS
-- ============================================
INSERT INTO products (product_name, description, category_id, supplier_id, unit_price, stock_quantity, reorder_level) VALUES
-- Electronics
('Wireless Bluetooth Headphones', 'High-quality noise-canceling headphones', 1, 1, 89.99, 150, 20),
('4K Smart TV 55 inch', 'Ultra HD Smart Television with streaming apps', 1, 1, 599.99, 45, 10),
('Laptop Computer 15 inch', 'Powerful laptop with 16GB RAM and 512GB SSD', 1, 1, 899.99, 30, 5),
('Smartphone 128GB', 'Latest model smartphone with advanced camera', 1, 1, 699.99, 80, 15),
('Wireless Mouse', 'Ergonomic wireless mouse with USB receiver', 1, 1, 24.99, 200, 30),

-- Clothing
('Men Cotton T-Shirt', 'Comfortable cotton t-shirt in various colors', 2, 2, 19.99, 300, 50),
('Women Denim Jeans', 'Classic fit denim jeans', 2, 2, 49.99, 150, 30),
('Winter Jacket', 'Warm winter jacket with hood', 2, 2, 89.99, 100, 20),
('Running Shoes', 'Lightweight running shoes for men and women', 2, 2, 79.99, 120, 25),
('Leather Belt', 'Genuine leather belt with metal buckle', 2, 2, 29.99, 180, 30),

-- Books
('The Great Novel', 'Bestselling fiction novel', 3, 3, 14.99, 250, 40),
('Cooking Masterclass', 'Comprehensive cooking guide with recipes', 3, 3, 24.99, 180, 30),
('Business Strategy Guide', 'Essential business management book', 3, 3, 34.99, 120, 20),
('Children Story Collection', 'Collection of classic children stories', 3, 3, 19.99, 200, 35),

-- Home & Garden
('LED Desk Lamp', 'Adjustable LED desk lamp with USB charging', 4, 4, 34.99, 150, 25),
('Garden Tool Set', 'Complete set of essential garden tools', 4, 4, 49.99, 90, 15),
('Bed Sheet Set Queen', 'Soft microfiber bed sheet set', 4, 4, 39.99, 140, 25),
('Kitchen Knife Set', 'Professional 8-piece knife set with block', 4, 4, 79.99, 85, 15),

-- Sports & Outdoors
('Yoga Mat', 'Non-slip exercise yoga mat', 5, 5, 29.99, 200, 35),
('Camping Tent 4-Person', 'Waterproof camping tent', 5, 5, 149.99, 60, 10),
('Basketball', 'Official size basketball', 5, 5, 24.99, 150, 25),
('Bicycle Helmet', 'Safety helmet for cycling', 5, 5, 44.99, 110, 20),

-- Toys & Games
('Building Blocks Set', 'Creative building blocks for kids', 6, 6, 34.99, 180, 30),
('Board Game Classic', 'Family board game for all ages', 6, 6, 29.99, 140, 25),
('Remote Control Car', 'High-speed RC car with rechargeable battery', 6, 6, 49.99, 95, 15),
('Puzzle 1000 Pieces', 'Challenging jigsaw puzzle', 6, 6, 19.99, 160, 30),

-- Health & Beauty
('Facial Moisturizer', 'Hydrating facial moisturizer for all skin types', 7, 7, 24.99, 220, 40),
('Electric Toothbrush', 'Rechargeable electric toothbrush', 7, 7, 59.99, 130, 20),
('Hair Dryer Professional', 'Professional salon-quality hair dryer', 7, 7, 69.99, 85, 15),
('Vitamin C Serum', 'Anti-aging vitamin C serum', 7, 7, 34.99, 175, 30),

-- Automotive
('Car Phone Mount', 'Universal smartphone mount for car', 8, 8, 19.99, 200, 35),
('Motor Oil 5W-30', 'Synthetic motor oil 5 quart', 8, 8, 29.99, 150, 25),
('Car Vacuum Cleaner', 'Portable car vacuum cleaner', 8, 8, 44.99, 90, 15),
('Jumper Cables', 'Heavy-duty jumper cables 12 feet', 8, 8, 24.99, 120, 20),

-- Food & Beverages
('Organic Coffee Beans 1lb', 'Premium organic coffee beans', 9, 9, 14.99, 300, 50),
('Green Tea Box 100 Bags', 'Organic green tea bags', 9, 9, 12.99, 250, 45),
('Protein Powder 2lb', 'Whey protein powder chocolate flavor', 9, 9, 39.99, 140, 25),
('Mixed Nuts 16oz', 'Roasted and salted mixed nuts', 9, 9, 16.99, 200, 35),

-- Office Supplies
('Wireless Keyboard', 'Slim wireless keyboard with numeric pad', 10, 10, 39.99, 160, 25),
('Office Chair Ergonomic', 'Adjustable ergonomic office chair', 10, 10, 199.99, 50, 10),
('Printer All-in-One', 'Wireless printer scanner copier', 10, 10, 149.99, 65, 12),
('Notebook Set 5-Pack', 'College ruled notebooks', 10, 10, 14.99, 280, 50),

-- Jewelry
('Silver Necklace', 'Sterling silver necklace with pendant', 11, 11, 79.99, 95, 15),
('Gold Earrings', '14K gold stud earrings', 11, 11, 149.99, 70, 12),
('Leather Watch', 'Classic leather strap watch', 11, 11, 129.99, 85, 15),
('Diamond Ring', 'Elegant diamond engagement ring', 11, 11, 999.99, 25, 5),

-- Pet Supplies
('Dog Food Premium 30lb', 'Premium dry dog food', 12, 12, 49.99, 120, 20),
('Cat Litter 20lb', 'Clumping cat litter', 12, 12, 19.99, 180, 30),
('Pet Bed Large', 'Comfortable pet bed for large dogs', 12, 12, 59.99, 75, 15),
('Aquarium 20 Gallon', 'Complete aquarium starter kit', 12, 12, 89.99, 45, 10);

-- ============================================
-- 4. INSERT CUSTOMERS
-- ============================================
INSERT INTO customers (first_name, last_name, email, phone, address, city, state, postal_code, country) VALUES
('James', 'Anderson', 'james.anderson@email.com', '+1-555-1001', '123 Main St', 'New York', 'NY', '10001', 'USA'),
('Mary', 'Johnson', 'mary.johnson@email.com', '+1-555-1002', '456 Oak Ave', 'Los Angeles', 'CA', '90001', 'USA'),
('Robert', 'Williams', 'robert.williams@email.com', '+1-555-1003', '789 Pine Rd', 'Chicago', 'IL', '60601', 'USA'),
('Patricia', 'Brown', 'patricia.brown@email.com', '+1-555-1004', '321 Elm St', 'Houston', 'TX', '77001', 'USA'),
('Michael', 'Davis', 'michael.davis@email.com', '+1-555-1005', '654 Maple Dr', 'Phoenix', 'AZ', '85001', 'USA'),
('Linda', 'Miller', 'linda.miller@email.com', '+1-555-1006', '987 Cedar Ln', 'Philadelphia', 'PA', '19101', 'USA'),
('William', 'Wilson', 'william.wilson@email.com', '+1-555-1007', '147 Birch Ct', 'San Antonio', 'TX', '78201', 'USA'),
('Elizabeth', 'Moore', 'elizabeth.moore@email.com', '+1-555-1008', '258 Walnut St', 'San Diego', 'CA', '92101', 'USA'),
('David', 'Taylor', 'david.taylor@email.com', '+1-555-1009', '369 Cherry Ave', 'Dallas', 'TX', '75201', 'USA'),
('Jennifer', 'Thomas', 'jennifer.thomas@email.com', '+1-555-1010', '741 Spruce Rd', 'San Jose', 'CA', '95101', 'USA'),
('Richard', 'Jackson', 'richard.jackson@email.com', '+1-555-1011', '852 Ash Dr', 'Austin', 'TX', '78701', 'USA'),
('Susan', 'White', 'susan.white@email.com', '+1-555-1012', '963 Poplar Ln', 'Jacksonville', 'FL', '32099', 'USA'),
('Joseph', 'Harris', 'joseph.harris@email.com', '+1-555-1013', '159 Willow St', 'Fort Worth', 'TX', '76101', 'USA'),
('Jessica', 'Martin', 'jessica.martin@email.com', '+1-555-1014', '357 Hickory Ave', 'Columbus', 'OH', '43085', 'USA'),
('Thomas', 'Thompson', 'thomas.thompson@email.com', '+1-555-1015', '753 Sycamore Rd', 'Charlotte', 'NC', '28201', 'USA');

-- ============================================
-- 5. INSERT EMPLOYEES
-- ============================================
INSERT INTO employees (first_name, last_name, email, phone, hire_date, job_title, department, salary, manager_id) VALUES
('Alice', 'Cooper', 'alice.cooper@retailstore.com', '+1-555-2001', '2020-01-15', 'CEO', 'Executive', 150000.00, NULL),
('Bob', 'Smith', 'bob.smith@retailstore.com', '+1-555-2002', '2020-02-01', 'Sales Manager', 'Sales', 85000.00, 1),
('Carol', 'Jones', 'carol.jones@retailstore.com', '+1-555-2003', '2020-03-10', 'Sales Representative', 'Sales', 55000.00, 2),
('Daniel', 'Brown', 'daniel.brown@retailstore.com', '+1-555-2004', '2020-04-20', 'Sales Representative', 'Sales', 52000.00, 2),
('Emma', 'Davis', 'emma.davis@retailstore.com', '+1-555-2005', '2020-05-15', 'Warehouse Manager', 'Operations', 75000.00, 1),
('Frank', 'Wilson', 'frank.wilson@retailstore.com', '+1-555-2006', '2020-06-01', 'Warehouse Associate', 'Operations', 42000.00, 5),
('Grace', 'Miller', 'grace.miller@retailstore.com', '+1-555-2007', '2020-07-10', 'Warehouse Associate', 'Operations', 40000.00, 5),
('Henry', 'Moore', 'henry.moore@retailstore.com', '+1-555-2008', '2020-08-15', 'Customer Service Manager', 'Support', 70000.00, 1),
('Iris', 'Taylor', 'iris.taylor@retailstore.com', '+1-555-2009', '2020-09-01', 'Customer Service Rep', 'Support', 45000.00, 8),
('Jack', 'Anderson', 'jack.anderson@retailstore.com', '+1-555-2010', '2020-10-05', 'Customer Service Rep', 'Support', 43000.00, 8),
('Karen', 'Thomas', 'karen.thomas@retailstore.com', '+1-555-2011', '2021-01-15', 'Marketing Manager', 'Marketing', 80000.00, 1),
('Leo', 'Jackson', 'leo.jackson@retailstore.com', '+1-555-2012', '2021-03-20', 'IT Manager', 'Technology', 95000.00, 1);

-- ============================================
-- 6. INSERT PAYMENT METHODS
-- ============================================
INSERT INTO payment_methods (method_name, description) VALUES
('Credit Card', 'Payment via credit card'),
('Debit Card', 'Payment via debit card'),
('PayPal', 'Payment via PayPal account'),
('Bank Transfer', 'Direct bank transfer'),
('Cash on Delivery', 'Pay when order is delivered'),
('Gift Card', 'Payment using store gift card'),
('Apple Pay', 'Payment via Apple Pay'),
('Google Pay', 'Payment via Google Pay'),
('Cryptocurrency', 'Payment via Bitcoin or other crypto'),
('Store Credit', 'Payment using store credit balance');

-- ============================================
-- 7. INSERT ORDERS
-- ============================================
INSERT INTO orders (customer_id, employee_id, order_date, required_date, shipped_date, payment_method_id, order_status, shipping_address, shipping_city, shipping_postal_code, shipping_country) VALUES
(1, 3, '2024-01-05 10:30:00', '2024-01-10', '2024-01-07', 1, 'Delivered', '123 Main St', 'New York', '10001', 'USA'),
(2, 3, '2024-01-08 14:20:00', '2024-01-13', '2024-01-10', 2, 'Delivered', '456 Oak Ave', 'Los Angeles', '90001', 'USA'),
(3, 4, '2024-01-12 09:15:00', '2024-01-17', '2024-01-14', 3, 'Delivered', '789 Pine Rd', 'Chicago', '60601', 'USA'),
(4, 3, '2024-01-15 16:45:00', '2024-01-20', '2024-01-18', 1, 'Delivered', '321 Elm St', 'Houston', '77001', 'USA'),
(5, 4, '2024-01-20 11:30:00', '2024-01-25', '2024-01-22', 2, 'Delivered', '654 Maple Dr', 'Phoenix', '85001', 'USA'),
(6, 3, '2024-02-01 13:00:00', '2024-02-06', '2024-02-03', 1, 'Delivered', '987 Cedar Ln', 'Philadelphia', '19101', 'USA'),
(7, 4, '2024-02-05 10:20:00', '2024-02-10', '2024-02-07', 3, 'Delivered', '147 Birch Ct', 'San Antonio', '78201', 'USA'),
(8, 3, '2024-02-10 15:30:00', '2024-02-15', '2024-02-12', 2, 'Delivered', '258 Walnut St', 'San Diego', '92101', 'USA'),
(9, 4, '2024-02-15 09:45:00', '2024-02-20', '2024-02-17', 1, 'Delivered', '369 Cherry Ave', 'Dallas', '75201', 'USA'),
(10, 3, '2024-02-20 14:10:00', '2024-02-25', '2024-02-22', 3, 'Delivered', '741 Spruce Rd', 'San Jose', '95101', 'USA'),
(1, 4, '2024-03-01 11:25:00', '2024-03-06', '2024-03-03', 1, 'Delivered', '123 Main St', 'New York', '10001', 'USA'),
(2, 3, '2024-03-05 16:40:00', '2024-03-10', '2024-03-07', 2, 'Delivered', '456 Oak Ave', 'Los Angeles', '90001', 'USA'),
(11, 4, '2024-03-10 10:15:00', '2024-03-15', '2024-03-12', 1, 'Delivered', '852 Ash Dr', 'Austin', '78701', 'USA'),
(12, 3, '2024-03-15 13:30:00', '2024-03-20', '2024-03-17', 3, 'Delivered', '963 Poplar Ln', 'Jacksonville', '32099', 'USA'),
(13, 4, '2024-03-20 09:50:00', '2024-03-25', '2024-03-22', 2, 'Delivered', '159 Willow St', 'Fort Worth', '76101', 'USA'),
(14, 3, '2024-04-01 14:20:00', '2024-04-06', '2024-04-03', 1, 'Delivered', '357 Hickory Ave', 'Columbus', '43085', 'USA'),
(15, 4, '2024-04-05 11:35:00', '2024-04-10', '2024-04-07', 3, 'Delivered', '753 Sycamore Rd', 'Charlotte', '28201', 'USA'),
(3, 3, '2024-04-10 15:45:00', '2024-04-15', '2024-04-12', 2, 'Delivered', '789 Pine Rd', 'Chicago', '60601', 'USA'),
(4, 4, '2024-04-15 10:00:00', '2024-04-20', '2024-04-17', 1, 'Delivered', '321 Elm St', 'Houston', '77001', 'USA'),
(5, 3, '2024-04-20 13:15:00', '2024-04-25', '2024-04-22', 3, 'Delivered', '654 Maple Dr', 'Phoenix', '85001', 'USA'),
(6, 4, '2024-05-01 09:30:00', '2024-05-06', '2024-05-03', 1, 'Delivered', '987 Cedar Ln', 'Philadelphia', '19101', 'USA'),
(7, 3, '2024-05-05 14:45:00', '2024-05-10', '2024-05-07', 2, 'Delivered', '147 Birch Ct', 'San Antonio', '78201', 'USA'),
(8, 4, '2024-05-10 11:20:00', '2024-05-15', '2024-05-12', 3, 'Delivered', '258 Walnut St', 'San Diego', '92101', 'USA'),
(9, 3, '2024-05-15 16:30:00', '2024-05-20', '2024-05-17', 1, 'Delivered', '369 Cherry Ave', 'Dallas', '75201', 'USA'),
(10, 4, '2024-05-20 10:40:00', '2024-05-25', '2024-05-22', 2, 'Delivered', '741 Spruce Rd', 'San Jose', '95101', 'USA'),
(11, 3, '2024-06-01 13:50:00', '2024-06-06', '2024-06-03', 3, 'Delivered', '852 Ash Dr', 'Austin', '78701', 'USA'),
(12, 4, '2024-06-05 09:10:00', '2024-06-10', '2024-06-07', 1, 'Delivered', '963 Poplar Ln', 'Jacksonville', '32099', 'USA'),
(1, 3, '2024-06-10 15:25:00', '2024-06-15', '2024-06-12', 2, 'Delivered', '123 Main St', 'New York', '10001', 'USA'),
(2, 4, '2024-06-15 11:40:00', '2024-06-20', NULL, 1, 'Shipped', '456 Oak Ave', 'Los Angeles', '90001', 'USA'),
(3, 3, '2024-06-20 14:55:00', '2024-06-25', NULL, 3, 'Processing', '789 Pine Rd', 'Chicago', '60601', 'USA'),
(4, 4, '2024-12-20 10:00:00', '2024-12-27', NULL, 1, 'Pending', '321 Elm St', 'Houston', '77001', 'USA'),
(5, 3, '2024-12-22 13:30:00', '2024-12-29', NULL, 2, 'Pending', '654 Maple Dr', 'Phoenix', '85001', 'USA');

-- ============================================
-- 8. INSERT ORDER ITEMS
-- ============================================
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount) VALUES
-- Order 1
(1, 1, 2, 89.99, 0),
(1, 5, 1, 24.99, 0),
-- Order 2
(2, 3, 1, 899.99, 5),
(2, 15, 1, 34.99, 0),
-- Order 3
(3, 6, 3, 19.99, 10),
(3, 7, 2, 49.99, 0),
-- Order 4
(4, 11, 2, 14.99, 0),
(4, 35, 5, 14.99, 0),
-- Order 5
(5, 19, 1, 29.99, 0),
(5, 21, 1, 24.99, 0),
-- Order 6
(6, 2, 1, 599.99, 10),
(6, 1, 1, 89.99, 0),
-- Order 7
(7, 8, 2, 89.99, 15),
(7, 9, 1, 79.99, 0),
-- Order 8
(8, 26, 1, 24.99, 0),
(8, 27, 2, 34.99, 0),
-- Order 9
(9, 38, 1, 199.99, 0),
(9, 39, 1, 39.99, 0),
-- Order 10
(10, 4, 1, 699.99, 5),
(10, 1, 1, 89.99, 0),
-- Order 11
(11, 33, 3, 14.99, 0),
(11, 34, 2, 12.99, 0),
-- Order 12
(12, 17, 1, 39.99, 0),
(12, 18, 1, 79.99, 10),
-- Order 13
(13, 23, 2, 34.99, 0),
(13, 24, 1, 29.99, 0),
-- Order 14
(14, 41, 1, 79.99, 0),
(14, 42, 1, 149.99, 0),
-- Order 15
(15, 45, 2, 49.99, 0),
(15, 46, 3, 19.99, 0),
-- Order 16
(16, 28, 1, 59.99, 0),
(16, 29, 1, 69.99, 5),
-- Order 17
(17, 20, 1, 149.99, 10),
(17, 19, 2, 29.99, 0),
-- Order 18
(18, 10, 2, 29.99, 0),
(18, 6, 4, 19.99, 15),
-- Order 19
(19, 16, 1, 49.99, 0),
(19, 17, 2, 39.99, 0),
-- Order 20
(20, 35, 10, 14.99, 5),
(20, 36, 5, 16.99, 0),
-- Order 21
(21, 47, 1, 59.99, 0),
(21, 48, 2, 89.99, 10),
-- Order 22
(22, 12, 1, 24.99, 0),
(22, 13, 1, 34.99, 0),
-- Order 23
(23, 31, 1, 19.99, 0),
(23, 32, 2, 29.99, 0),
-- Order 24
(24, 40, 1, 14.99, 0),
(24, 33, 5, 14.99, 0),
-- Order 25
(25, 22, 1, 44.99, 0),
(25, 21, 2, 24.99, 0),
-- Order 26
(26, 43, 1, 129.99, 0),
(26, 41, 1, 79.99, 0),
-- Order 27
(27, 37, 1, 39.99, 0),
(27, 38, 1, 199.99, 5),
-- Order 28
(28, 2, 1, 599.99, 0),
(28, 4, 1, 699.99, 5),
-- Order 29
(29, 3, 1, 899.99, 10),
-- Order 30
(30, 7, 2, 49.99, 0),
(30, 8, 1, 89.99, 0),
-- Order 31
(31, 44, 1, 999.99, 0),
-- Order 32
(32, 39, 1, 149.99, 0),
(32, 40, 2, 14.99, 0);

-- ============================================
-- 9. UPDATE ORDER TOTALS
-- ============================================
UPDATE orders o
SET total_amount = (
    SELECT SUM(line_total)
    FROM order_items oi
    WHERE oi.order_id = o.order_id
);

-- ============================================
-- 10. UPDATE CUSTOMER STATISTICS
-- ============================================
UPDATE customers c
SET 
    last_purchase_date = (
        SELECT MAX(order_date)
        FROM orders o
        WHERE o.customer_id = c.customer_id
    ),
    total_spent = (
        SELECT COALESCE(SUM(total_amount), 0)
        FROM orders o
        WHERE o.customer_id = c.customer_id AND o.order_status != 'Cancelled'
    );

-- ============================================
-- 11. INSERT INVENTORY LOGS
-- ============================================
INSERT INTO inventory_logs (product_id, change_type, quantity_change, old_quantity, new_quantity, changed_by, notes) VALUES
(1, 'Restock', 50, 100, 150, 5, 'Monthly restock from supplier'),
(2, 'Restock', 20, 25, 45, 5, 'Restock due to high demand'),
(3, 'Sale', -1, 31, 30, 3, 'Sold via order #2'),
(4, 'Sale', -1, 81, 80, 4, 'Sold via order #10'),
(6, 'Sale', -3, 303, 300, 3, 'Sold via order #3'),
(7, 'Sale', -2, 152, 150, 3, 'Sold via order #3'),
(11, 'Sale', -2, 252, 250, 3, 'Sold via order #4'),
(19, 'Sale', -1, 201, 200, 4, 'Sold via order #5'),
(2, 'Sale', -1, 45, 44, 3, 'Sold via order #6'),
(3, 'Adjustment', -1, 30, 29, 5, 'Damaged unit removed from inventory');

-- ============================================
-- DATA INSERTION COMPLETE
-- ============================================
