CREATE DATABASE IF NOT EXISTS cravekart_db;
USE cravekart_db;

CREATE TABLE CUSTOMER (
    customer_id VARCHAR(36) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE,
    registration_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    loyalty_points_balance INT NOT NULL DEFAULT 0,
    CONSTRAINT chk_cust_email CHECK (email LIKE '%_@__%.__%'),
    CONSTRAINT chk_cust_phone CHECK (phone REGEXP '^[0-9]{10,15}$'),
    CONSTRAINT chk_cust_status CHECK (status IN ('Active', 'Inactive', 'Suspended')),
    CONSTRAINT chk_cust_points CHECK (loyalty_points_balance >= 0)
);

CREATE TABLE CUSTOMER_ADDRESS (
    address_id VARCHAR(36) PRIMARY KEY,
    customer_id VARCHAR(36) NOT NULL,
    recipient_name VARCHAR(100) NOT NULL,
    recipient_phone VARCHAR(15) NOT NULL,
    flat_house_no VARCHAR(50) NOT NULL,
    street VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode VARCHAR(6) NOT NULL,
    delivery_notes TEXT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_addr_customer FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER(customer_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_addr_pin CHECK (pincode REGEXP '^[0-9]{6}$')
);

CREATE TABLE CATEGORY (
    category_id VARCHAR(36) PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT NULL,
    icon_symbol VARCHAR(10) NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_cat_status CHECK (status IN ('Active', 'Inactive'))
);

CREATE TABLE DISH (
    dish_id VARCHAR(36) PRIMARY KEY,
    category_id VARCHAR(36) NOT NULL,
    dish_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    is_veg BOOLEAN NOT NULL DEFAULT TRUE,
    spicy_level VARCHAR(10) NOT NULL DEFAULT 'Mild',
    prep_time_minutes INT NOT NULL,
    calories_kcal INT NULL,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    availability_status VARCHAR(20) NOT NULL DEFAULT 'Available',
    average_rating DECIMAL(3,2) NOT NULL DEFAULT 5.00,
    reviews_count INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_dish_category FOREIGN KEY (category_id)
        REFERENCES CATEGORY(category_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_dish_price CHECK (base_price > 0.00),
    CONSTRAINT chk_dish_spice CHECK (spicy_level IN ('Mild', 'Medium', 'Hot')),
    CONSTRAINT chk_dish_prep CHECK (prep_time_minutes > 0),
    CONSTRAINT chk_dish_cal CHECK (calories_kcal IS NULL OR calories_kcal >= 0),
    CONSTRAINT chk_dish_avail CHECK (availability_status IN ('Available', 'Unavailable')),
    CONSTRAINT chk_dish_rating CHECK (average_rating BETWEEN 1.00 AND 5.00),
    CONSTRAINT chk_dish_reviews CHECK (reviews_count >= 0)
);

CREATE TABLE DISH_INGREDIENT (
    dish_id VARCHAR(36) NOT NULL,
    ingredient_name VARCHAR(80) NOT NULL,
    PRIMARY KEY (dish_id, ingredient_name),
    CONSTRAINT fk_ing_dish FOREIGN KEY (dish_id)
        REFERENCES DISH(dish_id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE COUPON (
    coupon_id VARCHAR(36) PRIMARY KEY,
    coupon_code VARCHAR(20) NOT NULL UNIQUE,
    discount_type VARCHAR(15) NOT NULL,
    discount_value DECIMAL(10,2) NOT NULL,
    min_subtotal_required DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    valid_from DATETIME NOT NULL,
    valid_until DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_coup_type CHECK (discount_type IN ('FLAT_AMOUNT', 'PERCENTAGE', 'FREE_SHIPPING')),
    CONSTRAINT chk_coup_val CHECK (discount_value > 0),
    CONSTRAINT chk_coup_min CHECK (min_subtotal_required >= 0.00),
    CONSTRAINT chk_coup_dates CHECK (valid_until >= valid_from),
    CONSTRAINT chk_coup_status CHECK (status IN ('Active', 'Expired', 'Disabled'))
);

CREATE TABLE ORDER_RECORD (
    order_id VARCHAR(36) PRIMARY KEY,
    customer_id VARCHAR(36) NOT NULL,
    address_id VARCHAR(36) NOT NULL,
    coupon_id VARCHAR(36) NULL,
    order_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status VARCHAR(25) NOT NULL DEFAULT 'Placed',
    subtotal DECIMAL(10,2) NOT NULL,
    tax_amount DECIMAL(10,2) GENERATED ALWAYS AS (ROUND(subtotal * 0.05, 2)) VIRTUAL,
    delivery_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) GENERATED ALWAYS AS (subtotal + ROUND(subtotal * 0.05, 2) + delivery_fee - discount_amount) VIRTUAL,
    estimated_delivery_time VARCHAR(25) NULL,
    CONSTRAINT fk_ord_customer FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ord_address FOREIGN KEY (address_id)
        REFERENCES CUSTOMER_ADDRESS(address_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ord_coupon FOREIGN KEY (coupon_id)
        REFERENCES COUPON(coupon_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_ord_status CHECK (order_status IN ('Placed', 'Preparing', 'Out_for_Delivery', 'Delivered', 'Cancelled')),
    CONSTRAINT chk_ord_sub CHECK (subtotal >= 0.00),
    CONSTRAINT chk_ord_deliv CHECK (delivery_fee >= 0.00),
    CONSTRAINT chk_ord_disc CHECK (discount_amount >= 0.00)
);

CREATE TABLE ORDER_ITEM (
    order_id VARCHAR(36) NOT NULL,
    item_line_no INT NOT NULL,
    dish_id VARCHAR(36) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_sale_price DECIMAL(10,2) NOT NULL,
    item_total DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_sale_price) VIRTUAL,
    PRIMARY KEY (order_id, item_line_no),
    CONSTRAINT fk_item_order FOREIGN KEY (order_id)
        REFERENCES ORDER_RECORD(order_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_item_dish FOREIGN KEY (dish_id)
        REFERENCES DISH(dish_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_item_line CHECK (item_line_no > 0),
    CONSTRAINT chk_item_qty CHECK (quantity >= 1),
    CONSTRAINT chk_item_price CHECK (unit_sale_price > 0.00)
);

CREATE TABLE PAYMENT (
    payment_id VARCHAR(36) PRIMARY KEY,
    order_id VARCHAR(36) NOT NULL UNIQUE,
    payment_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(15) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    transaction_reference VARCHAR(100) NULL,
    upi_id VARCHAR(50) NULL,
    card_last4 VARCHAR(4) NULL,
    CONSTRAINT fk_pay_order FOREIGN KEY (order_id)
        REFERENCES ORDER_RECORD(order_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_pay_amt CHECK (amount >= 0.00),
    CONSTRAINT chk_pay_method CHECK (payment_method IN ('COD', 'UPI', 'CARD')),
    CONSTRAINT chk_pay_status CHECK (payment_status IN ('Pending', 'Successful', 'Failed', 'Refunded'))
);

CREATE TABLE DELIVERY_PARTNER (
    partner_id VARCHAR(36) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    vehicle_type VARCHAR(20) NOT NULL,
    vehicle_number VARCHAR(30) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'Available',
    rating DECIMAL(3,2) NOT NULL DEFAULT 5.00,
    CONSTRAINT chk_part_phone CHECK (phone REGEXP '^[0-9]{10,15}$'),
    CONSTRAINT chk_part_veh CHECK (vehicle_type IN ('Motorcycle', 'Scooter', 'Bicycle', 'EV')),
    CONSTRAINT chk_part_status CHECK (status IN ('Available', 'Busy', 'Inactive', 'Suspended')),
    CONSTRAINT chk_part_rating CHECK (rating BETWEEN 1.00 AND 5.00)
);

CREATE TABLE DELIVERY (
    delivery_id VARCHAR(36) PRIMARY KEY,
    order_id VARCHAR(36) NOT NULL UNIQUE,
    partner_id VARCHAR(36) NOT NULL,
    assigned_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    pickup_datetime DATETIME NULL,
    delivered_datetime DATETIME NULL,
    delivery_status VARCHAR(25) NOT NULL DEFAULT 'Assigned',
    CONSTRAINT fk_del_order FOREIGN KEY (order_id)
        REFERENCES ORDER_RECORD(order_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_del_partner FOREIGN KEY (partner_id)
        REFERENCES DELIVERY_PARTNER(partner_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_del_status CHECK (delivery_status IN ('Assigned', 'Picked_Up', 'Out_for_Delivery', 'Delivered', 'Failed'))
);

CREATE TABLE LOYALTY_LEDGER (
    ledger_id VARCHAR(36) PRIMARY KEY,
    customer_id VARCHAR(36) NOT NULL,
    order_id VARCHAR(36) NULL,
    points_transacted INT NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    transaction_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    balance_after INT NOT NULL,
    CONSTRAINT fk_led_customer FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER(customer_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_led_order FOREIGN KEY (order_id)
        REFERENCES ORDER_RECORD(order_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_led_pts CHECK (points_transacted != 0),
    CONSTRAINT chk_led_type CHECK (transaction_type IN ('Accrual', 'Redemption', 'Expiry', 'Adjustment')),
    CONSTRAINT chk_led_bal CHECK (balance_after >= 0)
);

CREATE TABLE SUPPORT_TICKET (
    ticket_id VARCHAR(36) PRIMARY KEY,
    customer_id VARCHAR(36) NOT NULL,
    order_id VARCHAR(36) NULL,
    subject_category VARCHAR(30) NOT NULL,
    message TEXT NOT NULL,
    submission_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    CONSTRAINT fk_tkt_customer FOREIGN KEY (customer_id)
        REFERENCES CUSTOMER(customer_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_tkt_order FOREIGN KEY (order_id)
        REFERENCES ORDER_RECORD(order_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_tkt_subj CHECK (subject_category IN ('General Inquiry', 'Order Feedback', 'Catering & Events', 'Dietary Questions')),
    CONSTRAINT chk_tkt_status CHECK (status IN ('Open', 'In_Progress', 'Resolved', 'Closed'))
);
