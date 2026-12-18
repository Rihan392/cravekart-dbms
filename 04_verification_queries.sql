USE cravekart_db;

SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = 'cravekart_db';
SHOW FUNCTION STATUS WHERE Db = 'cravekart_db';
SHOW TRIGGERS;

SELECT 
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    d.dish_name,
    oi.quantity,
    oi.unit_sale_price,
    oi.item_total,
    o.subtotal,
    o.tax_amount,
    o.delivery_fee,
    o.discount_amount,
    o.total_amount,
    p.payment_method,
    p.payment_status
FROM ORDER_RECORD o
INNER JOIN CUSTOMER c ON o.customer_id = c.customer_id
INNER JOIN ORDER_ITEM oi ON o.order_id = oi.order_id
INNER JOIN DISH d ON oi.dish_id = d.dish_id
INNER JOIN PAYMENT p ON o.order_id = p.order_id
WHERE o.order_id = 'CK-901001';

SELECT 
    del.delivery_id,
    o.order_id,
    dp.name AS driver_name,
    dp.vehicle_number,
    ca.recipient_name,
    CONCAT(ca.flat_house_no, ', ', ca.street, ', ', ca.city, ' - ', ca.pincode) AS delivery_address,
    del.delivery_status,
    del.pickup_datetime
FROM DELIVERY del
INNER JOIN ORDER_RECORD o ON del.order_id = o.order_id
INNER JOIN CUSTOMER_ADDRESS ca ON o.address_id = ca.address_id
INNER JOIN DELIVERY_PARTNER dp ON del.partner_id = dp.partner_id;

SELECT 
    o.order_id,
    oi.item_line_no,
    c.email,
    ca.city,
    cat.category_name,
    d.dish_name,
    di.ingredient_name,
    oi.quantity,
    o.total_amount
FROM ORDER_RECORD o
JOIN CUSTOMER c ON o.customer_id = c.customer_id
JOIN CUSTOMER_ADDRESS ca ON o.address_id = ca.address_id
JOIN ORDER_ITEM oi ON o.order_id = oi.order_id
JOIN DISH d ON oi.dish_id = d.dish_id
JOIN CATEGORY cat ON d.category_id = cat.category_id
JOIN DISH_INGREDIENT di ON d.dish_id = di.dish_id
ORDER BY o.order_id, oi.item_line_no;

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.loyalty_points_balance,
    fn_calculate_delivery_fee(450.00) AS fee_under_500,
    fn_calculate_delivery_fee(650.00) AS fee_over_500,
    fn_calculate_cravepoints(716.90) AS points_for_716
FROM CUSTOMER c;

CALL sp_cursor_loyalty_report();
CALL sp_cursor_category_revenue();

CALL sp_place_order_summary('CK-901099', 'cust-101', 'addr-201', 'CRAVE100', 600.00, @final_total);
SELECT @final_total AS placed_order_total;

CALL sp_update_order_status('CK-901099', 'Delivered', @status_msg);
SELECT @status_msg AS update_result;
