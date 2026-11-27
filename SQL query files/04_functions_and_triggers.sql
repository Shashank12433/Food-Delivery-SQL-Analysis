-- ============================================================
-- SPRINT 4 EXTRAS: CUSTOM FUNCTIONS, AUDIT TABLE & TRIGGERS
-- ============================================================
USE food_delivery_db;

DELIMITER $$

-- 1. Net Order Amount after discount
DROP FUNCTION IF EXISTS fn_net_order_amount$$
CREATE FUNCTION fn_net_order_amount(
    p_total DECIMAL(10,2),
    p_discount DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN GREATEST(COALESCE(p_total, 0.00) - COALESCE(p_discount, 0.00), 0.00);
END$$

-- 2. Customer Recency in Days (using MAX(order_date) as "today")
DROP FUNCTION IF EXISTS fn_customer_recency_days$$
CREATE FUNCTION fn_customer_recency_days(
    p_customer_id VARCHAR(20)
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_latest_today DATE;
    DECLARE v_last_order DATE;

    SELECT MAX(order_date) INTO v_latest_today FROM orders;
    SELECT MAX(order_date) INTO v_last_order
    FROM orders
    WHERE customer_id = p_customer_id;

    IF v_last_order IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN DATEDIFF(v_latest_today, v_last_order);
END$$

-- 3. Customer Value Tier (based on Delivered orders)
DROP FUNCTION IF EXISTS fn_customer_tier$$
CREATE FUNCTION fn_customer_tier(
    p_customer_id VARCHAR(20)
)
RETURNS VARCHAR(20)
READS SQL DATA
BEGIN
    DECLARE v_order_count INT DEFAULT 0;
    DECLARE v_total_spend DECIMAL(10,2) DEFAULT 0.00;

    SELECT
        COUNT(*),
        COALESCE(SUM(total_amount), 0.00)
    INTO v_order_count, v_total_spend
    FROM orders
    WHERE customer_id = p_customer_id
      AND order_status = 'Delivered';

    IF v_order_count = 0 THEN
        RETURN 'No Delivered Orders';
    ELSEIF v_order_count >= 5 AND v_total_spend >= 5000 THEN
        RETURN 'VIP';
    ELSEIF v_order_count >= 3 THEN
        RETURN 'Regular';
    ELSE
        RETURN 'Occasional';
    END IF;
END$$

DELIMITER ;

-- Audit table for status change tracking
CREATE TABLE IF NOT EXISTS order_status_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    old_order_status VARCHAR(30),
    new_order_status VARCHAR(30),
    old_delivery_status VARCHAR(30),
    new_delivery_status VARCHAR(30),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

-- 1. Validate & auto-calculate subtotal on new order_items
DROP TRIGGER IF EXISTS trg_order_items_before_insert$$
CREATE TRIGGER trg_order_items_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    IF NEW.quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order item quantity must be greater than zero.';
    END IF;

    IF NEW.unit_price < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unit price cannot be negative.';
    END IF;

    SET NEW.subtotal = ROUND(NEW.quantity * NEW.unit_price, 2);
END$$

-- 2. Validate discount & total_amount on new orders
DROP TRIGGER IF EXISTS trg_orders_before_insert$$
CREATE TRIGGER trg_orders_before_insert
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    IF NEW.total_amount < 0 OR NEW.discount_amount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order total_amount and discount_amount must be non-negative.';
    END IF;

    IF NEW.discount_amount > NEW.total_amount THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Discount amount cannot exceed total order amount.';
    END IF;
END$$

-- 3. Audit log whenever an order's status or delivery_status changes
DROP TRIGGER IF EXISTS trg_orders_after_update_status$$
CREATE TRIGGER trg_orders_after_update_status
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.order_status <> NEW.order_status
       OR OLD.delivery_status <> NEW.delivery_status THEN
        INSERT INTO order_status_audit (
            order_id,
            old_order_status,
            new_order_status,
            old_delivery_status,
            new_delivery_status
        )
        VALUES (
            NEW.order_id,
            OLD.order_status,
            NEW.order_status,
            OLD.delivery_status,
            NEW.delivery_status
        );
    END IF;
END$$

DELIMITER ;
