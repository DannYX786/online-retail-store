# 🚀 Quick Start Guide
## Online Retail Store Database - SQL Capstone Project

Get your database up and running in 5 minutes!

---

## ✅ **Prerequisites**

- MySQL 8.0 or higher installed
- MySQL command-line client OR MySQL Workbench
- Basic knowledge of SQL (optional, but helpful)

---

## 📦 **Installation Steps**

### **Step 1: Create the Database**

Open MySQL command line or MySQL Workbench and run:

```sql
CREATE DATABASE online_retail_store;
USE online_retail_store;
```

### **Step 2: Execute SQL Scripts in Order**

#### **Option A: Using Command Line (Windows Git Bash/PowerShell)**

```bash
# Navigate to project directory
cd path/to/sql

# Execute scripts in order
mysql -u root -p online_retail_store < 01_schema_creation.sql
mysql -u root -p online_retail_store < 02_sample_data_insertion.sql
mysql -u root -p online_retail_store < 03_views.sql
mysql -u root -p online_retail_store < 04_stored_procedures.sql
mysql -u root -p online_retail_store < 05_triggers.sql
mysql -u root -p online_retail_store < 07_performance_optimization.sql
```

#### **Option B: Using MySQL Workbench**

1. Open MySQL Workbench
2. Connect to your MySQL server
3. Go to File → Open SQL Script
4. Execute each file in this order:
   - `01_schema_creation.sql`
   - `02_sample_data_insertion.sql`
   - `03_views.sql`
   - `04_stored_procedures.sql`
   - `05_triggers.sql`
   - `07_performance_optimization.sql`

### **Step 3: Verify Installation**

```sql
-- Check tables were created
SHOW TABLES;
-- Should show 9 tables

-- Check data was loaded
SELECT COUNT(*) FROM products;   -- Should return 48
SELECT COUNT(*) FROM customers;  -- Should return 15
SELECT COUNT(*) FROM orders;     -- Should return 32

-- Check views were created
SHOW FULL TABLES WHERE Table_type = 'VIEW';
-- Should show 10 views

-- Check stored procedures
SHOW PROCEDURE STATUS WHERE Db = 'online_retail_store';
-- Should show 10 procedures

-- Check triggers
SHOW TRIGGERS;
-- Should show 12 triggers
```

---

## 🎯 **Test Queries**

Try these queries to explore your database:

### **1. View All Products**
```sql
SELECT * FROM vw_product_catalog LIMIT 10;
```

### **2. View Customer Profiles**
```sql
SELECT * FROM vw_customer_profile;
```

### **3. Check Recent Orders**
```sql
SELECT * FROM vw_order_summary 
ORDER BY order_date DESC 
LIMIT 10;
```

### **4. View Low Stock Items**
```sql
SELECT * FROM vw_low_stock_alert 
WHERE priority_level = 1;
```

### **5. Get Monthly Sales**
```sql
SELECT * FROM vw_monthly_sales_summary 
ORDER BY sales_month DESC;
```

### **6. Test a Stored Procedure**
```sql
-- Get customer order history
CALL sp_get_customer_orders(1);

-- Get top customers
CALL sp_top_customers(5);

-- Generate sales report
CALL sp_sales_report('2024-01-01', '2024-12-31');
```

---

## 📊 **Run Complex Analytics**

The file `06_complex_queries.sql` contains 12 advanced analytical queries. Run them individually:

### **Sales Trend Analysis**
```sql
-- Copy and run Query #1 from 06_complex_queries.sql
-- Shows monthly sales with running totals and growth %
```

### **Customer Segmentation (RFM)**
```sql
-- Copy and run Query #2 from 06_complex_queries.sql
-- Segments customers into Champions, Loyal, At Risk, etc.
```

### **Product Performance**
```sql
-- Copy and run Query #3 from 06_complex_queries.sql
-- Ranks products within each category
```

---

## 🛠️ **Common Issues & Solutions**

### **Issue 1: "Access denied for user"**
**Solution**: Make sure you're using the correct username and password
```bash
mysql -u your_username -p
```

### **Issue 2: "Unknown database"**
**Solution**: Create the database first
```sql
CREATE DATABASE online_retail_store;
```

### **Issue 3: "Table already exists"**
**Solution**: Drop and recreate
```sql
DROP DATABASE IF EXISTS online_retail_store;
CREATE DATABASE online_retail_store;
```

### **Issue 4: DELIMITER not working in MySQL Workbench**
**Solution**: Make sure to execute procedures and triggers as complete scripts, not line-by-line

---

## 📈 **What's Included**

✅ **9 Tables**: categories, suppliers, products, customers, employees, payment_methods, orders, order_items, inventory_logs  
✅ **300+ Sample Records**: Realistic data across all tables  
✅ **10 Views**: Pre-built analytics views  
✅ **10 Stored Procedures**: Business operation procedures  
✅ **12 Triggers**: Automated data integrity  
✅ **20+ Indexes**: Performance optimized  
✅ **12 Complex Queries**: Advanced analytics with CTEs and window functions  

---

## 🎓 **Next Steps**

1. ✅ **Explore the Data**
   - Run SELECT queries on different tables
   - Try the pre-built views
   - Test stored procedures

2. ✅ **Run Analytics**
   - Execute queries from `06_complex_queries.sql`
   - Modify them to see different insights
   - Learn how CTEs and window functions work

3. ✅ **Experiment**
   - Add your own products
   - Create test orders
   - Try the stored procedures
   - See triggers in action

4. ✅ **Learn**
   - Study the schema design
   - Understand the relationships
   - Learn optimization techniques
   - Practice writing queries

---

## 💡 **Sample Workflow**

### **Create a New Order**

```sql
-- Step 1: Create order
CALL sp_create_order(
    1,              -- customer_id
    3,              -- employee_id
    1,              -- payment_method_id (Credit Card)
    '123 Main St',  -- shipping_address
    'New York',     -- shipping_city
    '10001',        -- shipping_postal_code
    'USA'           -- shipping_country
);

-- Note the new_order_id returned (e.g., 33)

-- Step 2: Add items to order
CALL sp_add_order_item(33, 5, 2, 0);   -- order_id, product_id, quantity, discount
CALL sp_add_order_item(33, 15, 1, 10); -- 10% discount on second item

-- Step 3: Process the order (deducts from inventory)
CALL sp_process_order(33);

-- Step 4: Verify
SELECT * FROM vw_order_summary WHERE order_id = 33;
SELECT * FROM inventory_logs ORDER BY change_date DESC LIMIT 5;
```

---

## 📚 **File Reference**

| File | Purpose | When to Use |
|------|---------|-------------|
| `01_schema_creation.sql` | Creates all tables | First (required) |
| `02_sample_data_insertion.sql` | Loads sample data | Second (required) |
| `03_views.sql` | Creates analytics views | Third (required) |
| `04_stored_procedures.sql` | Creates procedures | Fourth (required) |
| `05_triggers.sql` | Creates triggers | Fifth (required) |
| `06_complex_queries.sql` | Example analytics | Run individually |
| `07_performance_optimization.sql` | Additional indexes | Sixth (optional but recommended) |

---

## ✅ **Success Checklist**

After setup, you should have:

- [ ] 9 tables created
- [ ] 300+ records inserted
- [ ] 10 views available
- [ ] 10 stored procedures ready
- [ ] 12 triggers active
- [ ] 20+ indexes for performance
- [ ] All test queries working

---

## 🎉 **You're Ready!**

Your SQL Capstone Project is now fully functional!

**Explore, learn, and showcase your SQL skills!** 🚀

For detailed documentation, see `README.md`

For specific queries, see `06_complex_queries.sql`

---

**Project Status**: ✅ Complete and Ready to Use

**Need Help?** Review the SQL files - they're well-commented!

