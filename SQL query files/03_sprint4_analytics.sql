USE food_delivery_db;

-- SPRINT 4: OBJECTIVE-BASED ANALYSIS (4.1 - 4.5)
-- 4.1 Understand Customer Profile and Segmentation
-- Q4.1.1: How do order count, total spend, and average order value compare across customer_status (Active vs. Inactive)?
SELECT
    c.customer_status,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(o.order_id) AS total_orders,
    ROUND(COUNT(o.order_id) / NULLIF(COUNT(DISTINCT c.customer_id), 0), 2) AS avg_orders_per_customer,
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_spend,
    ROUND(COALESCE(AVG(o.total_amount), 0), 2) AS avg_order_value
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_status
ORDER BY total_spend DESC;

-- Q4.1.2: Which cities generate the highest customer base and order revenue, and how does tenure look relative to MAX(order_date)?
WITH ref_date AS (
    SELECT MAX(order_date) AS today_date FROM orders
)
SELECT
    c.city,
    c.state,
    COUNT(DISTINCT c.customer_id) AS customers_count,
    COUNT(o.order_id) AS orders_count,
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_order_value,
    ROUND(AVG(DATEDIFF(r.today_date, c.registration_date)), 1) AS avg_days_registered_vs_max_order
FROM customers c
CROSS JOIN ref_date r
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.city, c.state
ORDER BY total_order_value DESC
LIMIT 10;

-- Q4.1.3: How do customers rank by spend within their preferred_payment_method, and how many are repeat buyers (> 1 order)?
WITH cust_metrics AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.preferred_payment_method,
        c.customer_status,
        COUNT(o.order_id) AS order_count,
        ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_spent
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.preferred_payment_method, c.customer_status
)
SELECT
    customer_id,
    customer_name,
    preferred_payment_method,
    customer_status,
    order_count,
    total_spent,
    DENSE_RANK() OVER (PARTITION BY preferred_payment_method ORDER BY total_spent DESC) AS spend_rank_in_method
FROM cust_metrics
WHERE order_count > 1
ORDER BY preferred_payment_method, spend_rank_in_method;



-- 4.2 Understand Restaurant and Menu Activity
-- Q4.2.1: How do restaurant count, average rating, order count, and revenue compare across cuisine_type?
SELECT
    r.cuisine_type,
    COUNT(DISTINCT r.restaurant_id) AS restaurant_count,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    COUNT(o.order_id) AS total_orders,
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_revenue
FROM restaurants r
LEFT JOIN orders o
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.cuisine_type
ORDER BY total_revenue DESC;

-- Q4.2.2: How does menu item count, average price, and average prep time vary across item_category and vegetarian status?
SELECT
    item_category,
    vegetarian,
    COUNT(*) AS menu_item_count,
    SUM(CASE WHEN item_status = 'Active' AND availability = 'Yes' THEN 1 ELSE 0 END) AS active_available_items,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(preparation_time), 1) AS avg_prep_time_mins
FROM menu_items
GROUP BY item_category, vegetarian
ORDER BY item_category, vegetarian;

-- Q4.2.3: How do active vs. inactive restaurants compare in menu size and order volume?
SELECT
    r.restaurant_status,
    COUNT(DISTINCT r.restaurant_id) AS restaurants_count,
    COUNT(DISTINCT m.menu_item_id) AS menu_items_count,
    COUNT(DISTINCT o.order_id) AS orders_count,
    ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_order_amount
FROM restaurants r
LEFT JOIN menu_items m
    ON r.restaurant_id = m.restaurant_id
LEFT JOIN orders o
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_status;



-- 4.3 Analyze Order Patterns
-- Q4.3.1: How do order count, gross total_amount, discount_amount, and net amount after discount behave by order_status?
SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(SUM(total_amount), 2) AS gross_total_amount,
    ROUND(SUM(discount_amount), 2) AS total_discount,
    ROUND(SUM(total_amount - discount_amount), 2) AS amount_after_discount
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- Q4.3.2: How do monthly order volume and revenue evolve over time relative to MAX(order_date)?
WITH max_d AS (
    SELECT MAX(order_date) AS latest_order_date FROM orders
)
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    ROUND(SUM(o.total_amount), 2) AS total_amount,
    ROUND(SUM(o.discount_amount), 2) AS total_discount,
    DATEDIFF(m.latest_order_date, LAST_DAY(o.order_date)) AS days_from_month_end_to_latest_order
FROM orders o
CROSS JOIN max_d m
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m'), LAST_DAY(o.order_date), m.latest_order_date
ORDER BY order_month;

-- Q4.3.3: How do order_items subtotals compare to orders total_amount for delivered orders?
WITH order_item_rollup AS (
    SELECT
        order_id,
        SUM(quantity) AS total_units,
        ROUND(SUM(subtotal), 2) AS items_subtotal_sum
    FROM order_items
    GROUP BY order_id
)
SELECT
    COUNT(*) AS matched_delivered_orders,
    ROUND(AVG(o.total_amount), 2) AS avg_order_total,
    ROUND(AVG(r.items_subtotal_sum), 2) AS avg_items_subtotal,
    ROUND(AVG(o.total_amount - r.items_subtotal_sum), 2) AS avg_diff_total_minus_items
FROM orders o
JOIN order_item_rollup r
    ON o.order_id = r.order_id
WHERE o.order_status = 'Delivered';



-- 4.4 Evaluate Payment and Delivery Performance
-- Q4.4.1: Which payment methods have the highest success, failure, and pending rates?
SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN payment_status = 'Success' THEN 1 ELSE 0 END) AS success_count,
    SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN payment_status = 'Pending' THEN 1 ELSE 0 END) AS pending_count,
    ROUND(100.0 * SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END) / COUNT(*), 2) AS failure_rate_pct,
    ROUND(SUM(total_amount), 2) AS total_transaction_value
FROM orders
GROUP BY payment_method
ORDER BY failure_rate_pct DESC, total_transactions DESC;

-- Q4.4.2: How do delivery statuses and cancelled orders distribute across delivery partners?
SELECT
    COALESCE(delivery_partner_name, 'Unassigned') AS delivery_partner,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_count,
    SUM(CASE WHEN delivery_status = 'Out for Delivery' THEN 1 ELSE 0 END) AS out_for_delivery_count,
    SUM(CASE WHEN delivery_status = 'Pending' THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN order_status = 'Cancelled' OR delivery_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_count
FROM orders
GROUP BY COALESCE(delivery_partner_name, 'Unassigned')
ORDER BY total_orders DESC;

-- Q4.4.3: How do order volume and cancellation rates vary by time-of-day window?
SELECT
    CASE
        WHEN HOUR(order_time) BETWEEN 6 AND 11 THEN 'Morning (06-11)'
        WHEN HOUR(order_time) BETWEEN 12 AND 16 THEN 'Afternoon (12-16)'
        WHEN HOUR(order_time) BETWEEN 17 AND 22 THEN 'Evening/Dinner (17-22)'
        ELSE 'Late Night/Early AM (23-05)'
    END AS time_window,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(AVG(total_amount), 2) AS avg_order_value
FROM orders
GROUP BY time_window
ORDER BY total_orders DESC;



-- 4.5 Understand Menu Item Usage and Product Engagement
-- Q4.5.1: Which menu item categories and vegetarian flags generate the highest quantity sold and item subtotal revenue?
SELECT
    m.item_category,
    m.vegetarian,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_item_revenue,
    ROUND(AVG(m.preparation_time), 1) AS avg_prep_time_mins
FROM order_items oi
JOIN menu_items m
    ON oi.menu_item_id = m.menu_item_id
GROUP BY m.item_category, m.vegetarian
ORDER BY total_item_revenue DESC;

-- Q4.5.2: Who are the top 10 highest-demand menu items by quantity sold, and which restaurants offer them?
SELECT
    m.menu_item_id,
    m.item_name,
    m.item_category,
    r.restaurant_name,
    r.city,
    m.item_status,
    m.availability,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(SUM(oi.subtotal), 2) AS total_item_revenue
FROM order_items oi
JOIN menu_items m
    ON oi.menu_item_id = m.menu_item_id
JOIN restaurants r
    ON m.restaurant_id = r.restaurant_id
GROUP BY
    m.menu_item_id, m.item_name, m.item_category,
    r.restaurant_name, r.city, m.item_status, m.availability
ORDER BY total_quantity_sold DESC, total_item_revenue DESC
LIMIT 10;

-- Q4.5.3: How do active vs. inactive menu items compare in total quantity sold and revenue?
SELECT
    m.item_status,
    COUNT(DISTINCT m.menu_item_id) AS distinct_menu_items,
    COALESCE(SUM(oi.quantity), 0) AS total_quantity_sold,
    ROUND(COALESCE(SUM(oi.subtotal), 0), 2) AS total_item_revenue
FROM menu_items m
LEFT JOIN order_items oi
    ON m.menu_item_id = oi.menu_item_id
GROUP BY m.item_status
ORDER BY total_item_revenue DESC;
