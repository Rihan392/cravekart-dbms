USE cravekart_db;

INSERT INTO CUSTOMER (customer_id, first_name, last_name, email, phone, status, loyalty_points_balance) VALUES
('cust-101', 'Rihan', 'Choudhary', 'rihan.c@example.com', '9876543210', 'Active', 45),
('cust-102', 'Maya', 'Sharma', 'maya.sharma@example.com', '9820198201', 'Active', 110);

INSERT INTO CUSTOMER_ADDRESS (address_id, customer_id, recipient_name, recipient_phone, flat_house_no, street, city, state, pincode, delivery_notes, is_default) VALUES
('addr-201', 'cust-101', 'Rihan Choudhary', '9876543210', 'Room 412, Hostel B', 'Chitkara University Road', 'Rajpura', 'Punjab', '140401', 'Call upon arrival at main gate', TRUE),
('addr-202', 'cust-102', 'Maya Sharma', '9820198201', 'Flat 402, Sunshine Apts', 'Orchard Lane, Bandra', 'Mumbai', 'Maharashtra', '400051', 'Ring bell twice', TRUE);

INSERT INTO CATEGORY (category_id, category_name, description, icon_symbol, status) VALUES
('cat-01', 'Burgers', 'Handcrafted gourmet smash burgers on toasted brioche buns', '🍔', 'Active'),
('cat-02', 'Pizzas', '48-hour cold-fermented sourdough stone-baked pizzas', '🍕', 'Active'),
('cat-03', 'Desserts', 'Artisanal Belgian chocolate cakes and Italian tiramisu', '🍰', 'Active');

INSERT INTO DISH (dish_id, category_id, dish_name, description, base_price, is_veg, spicy_level, prep_time_minutes, calories_kcal, is_featured, availability_status, average_rating, reviews_count) VALUES
('ck-101', 'cat-01', 'Smoky Truffle BBQ Burger', 'Double grilled smash patties with aged cheddar and black truffle glaze', 349.00, FALSE, 'Medium', 18, 680, TRUE, 'Available', 4.90, 342),
('ck-102', 'cat-02', 'Artisan Margherita Di Bufala', 'San Marzano tomato reduction, buffalo mozzarella, and fresh basil', 429.00, TRUE, 'Mild', 22, 740, TRUE, 'Available', 4.80, 289),
('ck-113', 'cat-03', 'Molten Belgian Chocolate Lava Cake', 'Warm 70% dark Belgian chocolate cake with flowing molten center', 249.00, TRUE, 'Mild', 12, 480, TRUE, 'Available', 4.90, 420);

INSERT INTO DISH_INGREDIENT (dish_id, ingredient_name) VALUES
('ck-101', 'Smash Beef Patty'),
('ck-101', 'Aged Cheddar'),
('ck-101', 'Truffle BBQ Sauce'),
('ck-102', 'Sourdough Crust'),
('ck-102', 'Buffalo Mozzarella'),
('ck-102', 'Fresh Basil'),
('ck-113', 'Belgian Dark Chocolate'),
('ck-113', 'Vanilla Bean Gelato');

INSERT INTO COUPON (coupon_id, coupon_code, discount_type, discount_value, min_subtotal_required, valid_from, valid_until, status) VALUES
('coup-01', 'CRAVE100', 'FLAT_AMOUNT', 100.00, 399.00, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'Active'),
('coup-02', 'FREESHIP', 'FREE_SHIPPING', 40.00, 199.00, '2026-01-01 00:00:00', '2026-12-31 23:59:59', 'Active');

INSERT INTO ORDER_RECORD (order_id, customer_id, address_id, coupon_id, order_status, subtotal, delivery_fee, discount_amount, estimated_delivery_time) VALUES
('CK-901001', 'cust-101', 'addr-201', 'coup-01', 'Delivered', 778.00, 0.00, 100.00, '30-35 mins'),
('CK-901002', 'cust-102', 'addr-202', NULL, 'Out_for_Delivery', 349.00, 40.00, 0.00, '25-30 mins');

INSERT INTO ORDER_ITEM (order_id, item_line_no, dish_id, quantity, unit_sale_price) VALUES
('CK-901001', 1, 'ck-101', 1, 349.00),
('CK-901001', 2, 'ck-102', 1, 429.00),
('CK-901002', 1, 'ck-101', 1, 349.00);

INSERT INTO PAYMENT (payment_id, order_id, amount, payment_method, payment_status, transaction_reference, upi_id) VALUES
('pay-501', 'CK-901001', 716.90, 'UPI', 'Successful', 'UPI-TXN-8849201', 'rihan@okaxis'),
('pay-502', 'CK-901002', 406.45, 'COD', 'Pending', 'COD-REF-99102', NULL);

INSERT INTO DELIVERY_PARTNER (partner_id, name, phone, vehicle_type, vehicle_number, status, rating) VALUES
('drv-301', 'Vikram Singh', '9811122233', 'Motorcycle', 'PB-11-CR-4521', 'Available', 4.92),
('drv-302', 'Arjun Verma', '9822233344', 'EV', 'MH-02-EV-8812', 'Busy', 4.85);

INSERT INTO DELIVERY (delivery_id, order_id, partner_id, assigned_datetime, pickup_datetime, delivered_datetime, delivery_status) VALUES
('del-701', 'CK-901001', 'drv-301', '2026-10-20 19:05:00', '2026-10-20 19:22:00', '2026-10-20 19:38:00', 'Delivered'),
('del-702', 'CK-901002', 'drv-302', '2026-10-20 20:10:00', '2026-10-20 20:26:00', NULL, 'Out_for_Delivery');

INSERT INTO LOYALTY_LEDGER (ledger_id, customer_id, order_id, points_transacted, transaction_type, balance_after) VALUES
('led-801', 'cust-101', 'CK-901001', 35, 'Accrual', 45),
('led-802', 'cust-102', NULL, 110, 'Accrual', 110);

INSERT INTO SUPPORT_TICKET (ticket_id, customer_id, order_id, subject_category, message, status) VALUES
('tkt-601', 'cust-101', 'CK-901001', 'Order Feedback', 'The Smoky Truffle Burger arrived piping hot. Great packaging!', 'Resolved');
