-- SPRINT 2: DATABASE SETUP & VERIFICATION
CREATE DATABASE IF NOT EXISTS food_delivery_db;
USE food_delivery_db;

-- 1. Customers (500 rows)
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    gender VARCHAR(20) NOT NULL,
    date_of_birth DATE,
    registration_date DATE,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    customer_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    preferred_payment_method VARCHAR(50) NOT NULL
);

-- 2. Restaurants (40 rows)
CREATE TABLE restaurants (
    restaurant_id VARCHAR(20) PRIMARY KEY,
    restaurant_name VARCHAR(100) NOT NULL,
    cuisine_type VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    rating DECIMAL(2,1),
    price_range VARCHAR(30) NOT NULL,
    opening_time TIME,
    closing_time TIME,
    restaurant_status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

-- 3. Menu Items (300 rows)
CREATE TABLE menu_items (
    menu_item_id VARCHAR(20) PRIMARY KEY,
    restaurant_id VARCHAR(20) NOT NULL,
    item_name VARCHAR(100) NOT NULL,
    cuisine_type VARCHAR(50) NOT NULL,
    item_category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    preparation_time INT,
    vegetarian VARCHAR(10) NOT NULL,
    availability VARCHAR(20) NOT NULL DEFAULT 'Yes',
    item_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_menu_items_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

-- 4. Orders (2000 rows, loaded from orders_01.csv)
CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    restaurant_id VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    order_time TIME NOT NULL,
    delivery_address VARCHAR(255) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_status VARCHAR(30) NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    delivery_status VARCHAR(30) NOT NULL,
    delivery_partner_name VARCHAR(100),
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_orders_restaurant
        FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

-- 5. Order Items (5000 rows)
CREATE TABLE order_items (
    order_item_id VARCHAR(20) PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    menu_item_id VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    item_status VARCHAR(30) NOT NULL,
    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_order_items_menu_item
        FOREIGN KEY (menu_item_id) REFERENCES menu_items(menu_item_id)
);

-- Row-count verification
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'restaurants', COUNT(*) FROM restaurants
UNION ALL
SELECT 'menu_items', COUNT(*) FROM menu_items
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;
