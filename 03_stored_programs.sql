USE cravekart_db;

DELIMITER //

CREATE PROCEDURE sp_cursor_loyalty_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cust_id VARCHAR(36);
    DECLARE v_name VARCHAR(120);
    DECLARE v_points INT;
    DECLARE v_status VARCHAR(50);

    DECLARE cur_customers CURSOR FOR
        SELECT customer_id, CONCAT(first_name, ' ', last_name), loyalty_points_balance
        FROM CUSTOMER
        ORDER BY loyalty_points_balance DESC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error occurred while generating loyalty report' AS error_message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_loyalty_report;
    CREATE TEMPORARY TABLE tmp_loyalty_report (
        customer_id VARCHAR(36),
        customer_name VARCHAR(120),
        points_balance INT,
        reward_status VARCHAR(50)
    );

    OPEN cur_customers;
    read_loop: LOOP
        FETCH cur_customers INTO v_cust_id, v_name, v_points;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF v_points >= 100 THEN
            SET v_status = 'Eligible for Free Pizza Reward';
        ELSE
            SET v_status = CONCAT(100 - v_points, ' pts needed');
        END IF;

        INSERT INTO tmp_loyalty_report VALUES (v_cust_id, v_name, v_points, v_status);
    END LOOP;
    CLOSE cur_customers;

    SELECT * FROM tmp_loyalty_report;
END //

CREATE PROCEDURE sp_cursor_category_revenue()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cat_id VARCHAR(36);
    DECLARE v_cat_name VARCHAR(50);
    DECLARE v_revenue DECIMAL(12,2);

    DECLARE cur_categories CURSOR FOR
        SELECT category_id, category_name
        FROM CATEGORY
        WHERE status = 'Active';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error occurred while calculating category revenue' AS error_message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_category_revenue;
    CREATE TEMPORARY TABLE tmp_category_revenue (
        category_id VARCHAR(36),
        category_name VARCHAR(50),
        total_revenue DECIMAL(12,2)
    );

    OPEN cur_categories;
    cat_loop: LOOP
        FETCH cur_categories INTO v_cat_id, v_cat_name;
        IF v_done = 1 THEN
            LEAVE cat_loop;
        END IF;

        SELECT COALESCE(SUM(oi.quantity * oi.unit_sale_price), 0.00)
        INTO v_revenue
        FROM ORDER_ITEM oi
        JOIN DISH d ON oi.dish_id = d.dish_id
        WHERE d.category_id = v_cat_id;

        INSERT INTO tmp_category_revenue VALUES (v_cat_id, v_cat_name, v_revenue);
    END LOOP;
    CLOSE cur_categories;

    SELECT * FROM tmp_category_revenue ORDER BY total_revenue DESC;
END //

CREATE PROCEDURE sp_place_order_summary(
    IN p_order_id VARCHAR(36),
    IN p_customer_id VARCHAR(36),
    IN p_address_id VARCHAR(36),
    IN p_coupon_code VARCHAR(20),
    IN p_subtotal DECIMAL(10,2),
    OUT p_final_total DECIMAL(10,2)
)
BEGIN
    DECLARE v_coupon_id VARCHAR(36) DEFAULT NULL;
    DECLARE v_disc_type VARCHAR(15) DEFAULT NULL;
    DECLARE v_disc_val DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_min_sub DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_discount DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_delivery_fee DECIMAL(10,2) DEFAULT 40.00;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_final_total = -1.00;
    END;

    START TRANSACTION;

    IF p_subtotal >= 500.00 THEN
        SET v_delivery_fee = 0.00;
    END IF;

    IF p_coupon_code IS NOT NULL AND p_coupon_code <> '' THEN
        SELECT coupon_id, discount_type, discount_value, min_subtotal_required
        INTO v_coupon_id, v_disc_type, v_disc_val, v_min_sub
        FROM COUPON
        WHERE coupon_code = p_coupon_code
          AND status = 'Active'
          AND NOW() BETWEEN valid_from AND valid_until
        LIMIT 1;

        IF v_coupon_id IS NOT NULL AND p_subtotal >= v_min_sub THEN
            IF v_disc_type = 'FLAT_AMOUNT' THEN
                SET v_discount = v_disc_val;
            ELSEIF v_disc_type = 'PERCENTAGE' THEN
                SET v_discount = ROUND(p_subtotal * (v_disc_val / 100), 2);
            ELSEIF v_disc_type = 'FREE_SHIPPING' THEN
                SET v_delivery_fee = 0.00;
                SET v_discount = 0.00;
            END IF;
        ELSE
            SET v_coupon_id = NULL;
        END IF;
    END IF;

    INSERT INTO ORDER_RECORD (
        order_id, customer_id, address_id, coupon_id,
        order_status, subtotal, delivery_fee, discount_amount, estimated_delivery_time
    ) VALUES (
        p_order_id, p_customer_id, p_address_id, v_coupon_id,
        'Placed', p_subtotal, v_delivery_fee, v_discount, '30-35 mins'
    );

    SELECT total_amount INTO p_final_total
    FROM ORDER_RECORD
    WHERE order_id = p_order_id;

    COMMIT;
END //

CREATE PROCEDURE sp_update_order_status(
    IN p_order_id VARCHAR(36),
    IN p_new_status VARCHAR(25),
    OUT p_result_msg VARCHAR(100)
)
BEGIN
    DECLARE v_current_status VARCHAR(25);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result_msg = 'Database error while updating order status';
    END;

    START TRANSACTION;

    SELECT order_status INTO v_current_status
    FROM ORDER_RECORD
    WHERE order_id = p_order_id;

    IF v_current_status IS NULL THEN
        SET p_result_msg = 'Order not found';
        ROLLBACK;
    ELSEIF v_current_status = 'Cancelled' AND p_new_status = 'Delivered' THEN
        SET p_result_msg = 'Rejected: Cancelled order cannot be marked Delivered';
        ROLLBACK;
    ELSE
        UPDATE ORDER_RECORD
        SET order_status = p_new_status
        WHERE order_id = p_order_id;
        SET p_result_msg = CONCAT('Order status updated to ', p_new_status);
        COMMIT;
    END IF;
END //

CREATE FUNCTION fn_calculate_delivery_fee(p_subtotal DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_subtotal IS NULL OR p_subtotal < 0 THEN
        RETURN 0.00;
    END IF;
    IF p_subtotal >= 500.00 THEN
        RETURN 0.00;
    END IF;
    RETURN 40.00;
END //

CREATE FUNCTION fn_calculate_cravepoints(p_total_amount DECIMAL(10,2))
RETURNS INT
DETERMINISTIC
BEGIN
    IF p_total_amount IS NULL OR p_total_amount < 100.00 THEN
        RETURN 0;
    END IF;
    RETURN FLOOR(p_total_amount / 100.00) * 5;
END //

CREATE TRIGGER trg_after_order_delivered_points
AFTER UPDATE ON ORDER_RECORD
FOR EACH ROW
BEGIN
    DECLARE v_points INT DEFAULT 0;
    DECLARE v_new_balance INT DEFAULT 0;

    IF OLD.order_status <> 'Delivered' AND NEW.order_status = 'Delivered' THEN
        SET v_points = FLOOR(NEW.total_amount / 100.00) * 5;
        IF v_points > 0 THEN
            UPDATE CUSTOMER
            SET loyalty_points_balance = loyalty_points_balance + v_points
            WHERE customer_id = NEW.customer_id;

            SELECT loyalty_points_balance INTO v_new_balance
            FROM CUSTOMER
            WHERE customer_id = NEW.customer_id;

            INSERT INTO LOYALTY_LEDGER (
                ledger_id, customer_id, order_id, points_transacted, transaction_type, balance_after
            ) VALUES (
                CONCAT('led-', LEFT(UUID(), 8)), NEW.customer_id, NEW.order_id, v_points, 'Accrual', v_new_balance
            );
        END IF;
    END IF;
END //

CREATE TRIGGER trg_prevent_cancelled_to_delivered
BEFORE UPDATE ON ORDER_RECORD
FOR EACH ROW
BEGIN
    IF OLD.order_status = 'Cancelled' AND NEW.order_status = 'Delivered' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cancelled orders cannot progress to Delivered status';
    END IF;
END //

DELIMITER ;
