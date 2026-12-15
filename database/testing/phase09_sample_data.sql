-- LEGACY: old regression examples only. Never combine with seed.sql.
-- The historical revenue examples predate the Paid requirement. See MANUAL-QA.md.
-- Import once into an isolated schema named sarawak_qa_<suffix> after schema.sql.
-- All addresses, names and payment references are fictitious. The accounts
-- below have disabled password hashes; register a separate account to test login.
-- The fixture does not touch any rows outside its own new records.
START TRANSACTION;
SET @qa_load = IF(DATABASE() REGEXP '^sarawak_qa_[a-z0-9_]+$'
    AND NOT EXISTS (SELECT 1 FROM categories WHERE category_name = 'QA Regression Category'), 1, 0);

INSERT INTO categories (category_name, description)
SELECT 'QA Regression Category', 'Disposable test fixture' WHERE @qa_load = 1;
SET @qa_category = (SELECT category_id FROM categories WHERE category_name = 'QA Regression Category');

INSERT INTO users (full_name, email, contact_number, address_line, postcode, city, state, password_hash, role, status)
SELECT fixture.name, fixture.email, '0123456789', 'QA Fixture Jalan 12', '93000', 'Kuching', 'Sarawak',
    'fixture-login-disabled', 'member', fixture.status
FROM (
    SELECT 'QA Regression Member' AS name, 'qa-regression-active@example.test' AS email, 'active' AS status
    UNION ALL SELECT 'QA Suspended Member', 'qa-regression-suspended@example.test', 'suspended'
) AS fixture WHERE @qa_load = 1;
SET @qa_member = (SELECT user_id FROM users WHERE email = 'qa-regression-active@example.test');

INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_path, is_available)
SELECT @qa_category, fixture.name, 'Disposable test fixture', 99.00, fixture.stock, fixture.image, fixture.published
FROM (
    SELECT '=QA Basket' AS name, 0 AS stock, 'uploads/products/pua1.png' AS image, 1 AS published
    UNION ALL SELECT 'QA Low Stock', 5, 'uploads/products/pua2.png', 1
    UNION ALL SELECT 'QA In Stock', 6, 'uploads/products/pua3.png', 1
    UNION ALL SELECT 'QA Unpublished', 4, '', 0
) AS fixture WHERE @qa_load = 1;

INSERT INTO orders (order_number, user_id, subtotal_amount, shipping_fee, total_amount, order_status, shipping_address, inventory_state, created_at)
SELECT fixture.number, @qa_member, fixture.subtotal, fixture.shipping, fixture.subtotal + fixture.shipping,
    fixture.status, 'QA Fixture Jalan 12, Kuching', fixture.inventory, fixture.placed
FROM (
    SELECT 'QA-DONE-FEB' AS number, 120.00 AS subtotal, 10.00 AS shipping, 'Completed' AS status,
        'deducted' AS inventory, '2026-02-28 23:59:59' AS placed
    UNION ALL SELECT 'QA-DONE-MAR', 80.50, 5.00, 'Completed', 'deducted', '2026-03-01 08:00:00'
    UNION ALL SELECT 'QA-PAID-CANCELLED', 900.00, 0, 'Cancelled', 'restored', '2026-03-02 09:00:00'
    UNION ALL SELECT 'QA-RESTORE', 20.00, 0, 'Processing', 'deducted', '2026-03-02 10:00:00'
    UNION ALL SELECT 'QA-NO-DEDUCTION', 15.00, 0, 'Pending Payment', 'not_deducted', '2026-03-02 11:00:00'
    UNION ALL SELECT 'QA-UNKNOWN-STOCK', 15.00, 0, 'Processing', NULL, '2026-03-02 12:00:00'
    UNION ALL SELECT 'QA-SHIPPED', 25.00, 0, 'Shipped', 'deducted', '2026-03-02 13:00:00'
) AS fixture WHERE @qa_load = 1;

INSERT INTO order_items (order_id, product_id, unit_price, quantity, line_total)
SELECT o.order_id, p.product_id, fixture.unit_price, fixture.quantity, fixture.unit_price * fixture.quantity
FROM (
    SELECT 'QA-DONE-FEB' AS number, '=QA Basket' AS product, 60.00 AS unit_price, 2 AS quantity
    UNION ALL SELECT 'QA-DONE-MAR', 'QA In Stock', 40.25, 2
    UNION ALL SELECT 'QA-PAID-CANCELLED', '=QA Basket', 900.00, 1
    UNION ALL SELECT 'QA-RESTORE', 'QA Low Stock', 10.00, 2
    UNION ALL SELECT 'QA-NO-DEDUCTION', 'QA Low Stock', 15.00, 1
    UNION ALL SELECT 'QA-UNKNOWN-STOCK', 'QA In Stock', 15.00, 1
    UNION ALL SELECT 'QA-SHIPPED', 'QA In Stock', 25.00, 1
) AS fixture JOIN orders o ON o.order_number = fixture.number
JOIN products p ON p.category_id = @qa_category AND p.product_name = fixture.product
WHERE @qa_load = 1;

INSERT INTO payments (order_id, payment_method, payment_status, transaction_ref, paid_at)
SELECT order_id, 'QA fixture payment', 'Paid', CONCAT('TX-', order_number), '2026-04-01 12:00:00'
FROM orders WHERE @qa_load = 1 AND order_number IN ('QA-DONE-MAR', 'QA-PAID-CANCELLED');
COMMIT;
SELECT IF(@qa_load = 1, 'Sample data loaded', 'Skipped: requires a fresh sarawak_qa_ schema without this fixture') AS result;
