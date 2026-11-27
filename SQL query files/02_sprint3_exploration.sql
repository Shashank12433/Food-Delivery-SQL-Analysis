USE food_delivery_db;

-- SPRINT 3: BASIC ANALYSIS / DATA EXPLORATION (QUESTIONS 11-20)
-- 11. What is the total number of customers?
SELECT COUNT(customer_id) AS total_number_of_customers
FROM customers;

-- 12. What is the total number of restaurants?
SELECT COUNT(restaurant_id) AS total_number_of_restaurants
FROM restaurants;

-- 13. What are the different cuisine types available?
SELECT DISTINCT cuisine_type
FROM restaurants
ORDER BY cuisine_type;

-- 14. How many customers are currently active?
SELECT COUNT(customer_id) AS number_of_active_customers
FROM customers
WHERE customer_status = 'Active';

-- 15. What are the different payment methods available?
SELECT DISTINCT payment_method
FROM orders
ORDER BY payment_method;

-- 16. What is the total amount of delivered orders?
SELECT COALESCE(SUM(total_amount), 0) AS total_delivered_amount
FROM orders
WHERE order_status = 'Delivered';

-- 17. What are the different menu item categories available?
SELECT DISTINCT item_category
FROM menu_items
ORDER BY item_category;

-- 18. What is the total number of orders?
SELECT COUNT(order_id) AS total_number_of_orders
FROM orders;

-- 19. What are the different order statuses available?
SELECT DISTINCT order_status
FROM orders
ORDER BY order_status;

-- 20. What is the total discount amount?
SELECT COALESCE(SUM(discount_amount), 0) AS total_discount_amount
FROM orders;
