-- Local demo only. Select an EMPTY sarawak_crafts_test after importing schema.sql.
-- No destructive reset, no foreign key overrides. See MANUAL-QA.md for baselines.
-- Stop on any error and roll back. Do not import the legacy phase09 fixture.
SET NAMES utf8mb4;
START TRANSACTION;
SET @qa_load = 0;
SET @qa_load = IF(BINARY DATABASE() = BINARY 'sarawak_crafts'
    AND NOT EXISTS (SELECT 1 FROM users)
    AND NOT EXISTS (SELECT 1 FROM categories)
    AND NOT EXISTS (SELECT 1 FROM products)
    AND NOT EXISTS (SELECT 1 FROM carts)
    AND NOT EXISTS (SELECT 1 FROM cart_items)
    AND NOT EXISTS (SELECT 1 FROM orders)
    AND NOT EXISTS (SELECT 1 FROM order_items)
    AND NOT EXISTS (SELECT 1 FROM payments)
    AND NOT EXISTS (SELECT 1 FROM audit_logs)
    AND NOT EXISTS (SELECT 1 FROM notifications), 1, 0);
SELECT IF(@qa_load, 'Loading local fixtures', 'SKIPPED: select an empty sarawak_crafts_test') AS seed_status;
SET @qa_now = NOW();
SET @month_start = CAST(DATE_FORMAT(@qa_now, '%Y-%m-01') AS DATETIME);
SET @signup = DATE_SUB(@month_start, INTERVAL 7 MONTH);
SET @demo_hash = '$2y$10$l8zWm8pVshE7jwSAFgR7veiOC0jytH4z8hWKwHjMFBlWqHrjtZDma';

-- categories (4)
INSERT INTO categories (category_id, category_name, description)
SELECT * FROM (
    SELECT 1 AS category_id, 'Pua Kumbu' AS category_name, 'Traditional Iban woven textiles' AS description
    UNION ALL
    SELECT 2, 'Beadwork', 'Handmade Sarawak bead crafts'
    UNION ALL
    SELECT 3, 'Wood Carvings', 'Traditional carved craft products'
    UNION ALL
    SELECT 4, 'Pottery', 'Sarawak pottery and ceramic products'
) AS fixture WHERE @qa_load = 1;

-- users (15)
INSERT INTO users (user_id, full_name, email, contact_number, address_line, postcode, city, state, password_hash, role, status, created_at)
SELECT * FROM (
    SELECT 1 AS user_id, 'Amir Tan' AS full_name, 'admin01@example.test' AS email, '0100000001' AS contact_number, '1, Jalan Contoh' AS address_line, '98000' AS postcode, 'Miri' AS city, 'Sarawak' AS state, @demo_hash AS password_hash, 'admin' AS role, 'active' AS status, @signup AS created_at
    UNION ALL
    SELECT 2, 'Nora Lim', 'admin02@example.test', '0100000002', '2, Jalan Contoh', '96000', 'Sibu', 'Sarawak', @demo_hash, 'admin', 'active', @signup
    UNION ALL
    SELECT 3, 'Aaron Lee', 'member01@example.test', '0100000003', '3, Jalan Contoh', '96400', 'Mukah', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 4, 'Bina Ling', 'member02@example.test', '0100000004', '4, Jalan Contoh', '93000', 'Kuching', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 5, 'Chloe Lau', 'member03@example.test', '0100000005', '5, Jalan Contoh', '98000', 'Miri', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 6, 'Daniel Wong', 'member04@example.test', '0100000006', '6, Jalan Contoh', '96000', 'Sibu', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 7, 'Eva Ong', 'member05@example.test', '0100000007', '7, Jalan Contoh', '96400', 'Mukah', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 8, 'Farah Chan', 'member06@example.test', '0100000008', '8, Jalan Contoh', '93000', 'Kuching', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 9, 'Grace Liew', 'member07@example.test', '0100000009', '9, Jalan Contoh', '98000', 'Miri', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 10, 'Hana Sim', 'member08@example.test', '0100000010', '10, Jalan Contoh', '96000', 'Sibu', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 11, 'Ian Teo', 'member09@example.test', '0100000011', '11, Jalan Contoh', '96400', 'Mukah', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 12, 'Julia Goh', 'member10@example.test', '0100000012', '12, Jalan Contoh', '93000', 'Kuching', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 13, 'Kevin Low', 'member11@example.test', '0100000013', '13, Jalan Contoh', '98000', 'Miri', 'Sarawak', @demo_hash, 'member', 'active', @signup
    UNION ALL
    SELECT 14, 'Lily Ho', 'member12@example.test', '0100000014', '14, Jalan Contoh', '96000', 'Sibu', 'Sarawak', @demo_hash, 'member', 'suspended', @signup
    UNION ALL
    SELECT 15, 'Marcus Yu', 'member13@example.test', '0100000015', '15, Jalan Contoh', '96400', 'Mukah', 'Sarawak', @demo_hash, 'member', 'suspended', @signup
) AS fixture WHERE @qa_load = 1;

-- products (20)
INSERT INTO products (product_id, category_id, product_name, description, price, stock_quantity, image_path, is_available, created_at, updated_at)
SELECT * FROM (
    SELECT 1 AS product_id, 1 AS category_id, 'Pua Kumbu Heritage' AS product_name, 'A traditional Iban woven textile featuring heritage-inspired patterns, ideal for displaying as a decorative accent.' AS description, 199 AS price, 10 AS stock_quantity, 'uploads/products/pua1.png' AS image_path, 1 AS is_available, @signup AS created_at, @signup AS updated_at
    UNION ALL
    SELECT 2, 1, 'Pua Kumbu Sunrise Pattern', 'A handwoven textile featuring a sunrise-inspired motif that brings warmth and colour to interior spaces.', 210, 8, 'uploads/products/pua2.png', 1, @signup, @signup
    UNION ALL
    SELECT 3, 1, 'Pua Kumbu River Motif', 'A decorative Pua Kumbu textile featuring patterns inspired by the rivers and natural landscapes of Sarawak.', 205, 12, 'uploads/products/pua3.png', 0, @signup, @signup
    UNION ALL
    SELECT 4, 1, 'Pua Kumbu Traditional Red', 'A classic red Pua Kumbu textile with traditional geometric patterns, suitable for display or decorative styling.', 220, 5, 'uploads/products/pua4.png', 1, @signup, @signup
    UNION ALL
    SELECT 5, 1, 'Pua Kumbu Festival Edition', 'A festive Pua Kumbu textile featuring striking traditional patterns and rich colours for special occasions or display.', 250, 4, 'uploads/products/pua5.png', 1, @signup, @signup
    UNION ALL
    SELECT 6, 2, 'Traditional Beaded Necklace', 'A handmade beaded necklace featuring decorative patterns inspired by Sarawak craft traditions, ideal for accessorising.', 45, 20, 'uploads/products/bead1.png', 1, @signup, @signup
    UNION ALL
    SELECT 7, 2, 'Dayak Beaded Bracelet', 'A traditional Dayak-inspired beaded bracelet that adds a colourful cultural accent to everyday outfits.', 30, 25, 'uploads/products/bead2.png', 1, @signup, @signup
    UNION ALL
    SELECT 8, 2, 'Handmade Bead Earrings', 'A pair of handmade bead earrings featuring colourful decorative patterns, suitable for casual or festive outfits.', 25, 30, 'uploads/products/bead3.png', 1, @signup, @signup
    UNION ALL
    SELECT 9, 2, 'Sarawak Bead Keychain', 'A decorative beaded keychain inspired by Sarawak craft traditions, suitable for keys, bags or small gifts.', 15, 40, 'uploads/products/bead4.png', 1, @signup, @signup
    UNION ALL
    SELECT 10, 2, 'Traditional Bead Brooch', 'A traditional bead brooch with decorative detailing, ideal for adding a colourful accent to clothing or accessories.', 28, 18, 'uploads/products/bead5.png', 1, @signup, @signup
    UNION ALL
    SELECT 11, 3, 'Wooden Hornbill Sculpture', 'A decorative wooden sculpture depicting the hornbill, an iconic symbol of Sarawak, suitable for home display.', 120, 6, 'uploads/products/wood1.png', 1, @signup, @signup
    UNION ALL
    SELECT 12, 3, 'Traditional Wooden Shield', 'A decorative wooden shield featuring traditional-inspired carved patterns, ideal as a cultural display piece.', 180, 1, 'uploads/products/wood2.png', 1, @signup, @signup
    UNION ALL
    SELECT 13, 3, 'Engraved Bamboo Ornament', 'A handcrafted bamboo ornament with engraved decorative patterns, suitable for adding a natural accent to interiors.', 40, 15, 'uploads/products/wood3.png', 1, @signup, @signup
    UNION ALL
    SELECT 14, 3, 'Wood Carved Tribal Mask', 'A carved wooden mask featuring traditional-inspired decorative details, suitable for wall or shelf display.', 95, 0, 'uploads/products/wood4.png', 1, @signup, @signup
    UNION ALL
    SELECT 15, 3, 'Handcrafted Wooden Keyholder', 'A handcrafted wooden keyholder with decorative carved patterns and hooks for organising everyday keys.', 35, 20, 'uploads/products/wood5.png', 1, @signup, @signup
    UNION ALL
    SELECT 16, 4, 'Traditional Clay Pot', 'A handmade clay pot featuring traditional-inspired decorative details, suitable for display and home styling.', 55, 12, 'uploads/products/pot1.png', 1, @signup, @signup
    UNION ALL
    SELECT 17, 4, 'Decorative Pottery Vase', 'A decorative pottery vase featuring intricate patterns, ideal for adding a traditional accent to interior spaces.', 65, 9, 'uploads/products/pot2.png', 1, @signup, @signup
    UNION ALL
    SELECT 18, 4, 'Ceramic Serving Bowl', 'A ceramic serving bowl featuring traditional-inspired decorative patterns, combining a classic shape with an artistic finish.', 38, 3, 'uploads/products/pot3.png', 1, @signup, @signup
    UNION ALL
    SELECT 19, 4, 'Handcrafted Flower Pot', 'A handcrafted pottery flower pot with geometric decorative patterns, ideal for displaying plants and enhancing interior spaces.', 42, 0, 'uploads/products/pot4.png', 1, @signup, @signup
    UNION ALL
    SELECT 20, 4, 'Traditional Water Jug', 'A traditional-style ceramic water jug with a decorative finish, suitable for display as a pottery accent.', 75, 10, 'uploads/products/pot5.png', 0, @signup, @signup
) AS fixture WHERE @qa_load = 1;

-- carts (10)
INSERT INTO carts (cart_id, user_id)
SELECT * FROM (
    SELECT 1 AS cart_id, 1 AS user_id
    UNION ALL
    SELECT 2, 2
    UNION ALL
    SELECT 3, 3
    UNION ALL
    SELECT 4, 4
    UNION ALL
    SELECT 5, 5
    UNION ALL
    SELECT 6, 6
    UNION ALL
    SELECT 7, 7
    UNION ALL
    SELECT 8, 8
    UNION ALL
    SELECT 9, 9
    UNION ALL
    SELECT 10, 10
) AS fixture WHERE @qa_load = 1;

-- cart_items (25)
INSERT INTO cart_items (cart_item_id, cart_id, product_id, quantity)
SELECT * FROM (
    SELECT 1 AS cart_item_id, 1 AS cart_id, 1 AS product_id, 1 AS quantity
    UNION ALL
    SELECT 2, 1, 10, 1
    UNION ALL
    SELECT 3, 2, 7, 1
    UNION ALL
    SELECT 4, 2, 13, 1
    UNION ALL
    SELECT 5, 3, 6, 1
    UNION ALL
    SELECT 6, 3, 15, 1
    UNION ALL
    SELECT 7, 4, 1, 1
    UNION ALL
    SELECT 8, 4, 7, 2
    UNION ALL
    SELECT 9, 4, 9, 1
    UNION ALL
    SELECT 10, 4, 16, 1
    UNION ALL
    SELECT 11, 6, 10, 1
    UNION ALL
    SELECT 12, 6, 15, 1
    UNION ALL
    SELECT 13, 7, 6, 1
    UNION ALL
    SELECT 14, 7, 13, 1
    UNION ALL
    SELECT 15, 8, 4, 1
    UNION ALL
    SELECT 16, 8, 9, 1
    UNION ALL
    SELECT 17, 8, 17, 1
    UNION ALL
    SELECT 18, 9, 2, 1
    UNION ALL
    SELECT 19, 9, 11, 1
    UNION ALL
    SELECT 20, 9, 16, 1
    UNION ALL
    SELECT 21, 10, 3, 1
    UNION ALL
    SELECT 22, 10, 12, 2
    UNION ALL
    SELECT 23, 10, 14, 1
    UNION ALL
    SELECT 24, 10, 20, 1
    UNION ALL
    SELECT 25, 10, 19, 1
) AS fixture WHERE @qa_load = 1;

-- Six calendar months. Cap this month's timestamps at import time, including day one.
SET @m0 = DATE_SUB(@month_start, INTERVAL 0 MONTH);
SET @m1 = DATE_SUB(@month_start, INTERVAL 1 MONTH);
SET @m2 = DATE_SUB(@month_start, INTERVAL 2 MONTH);
SET @m3 = DATE_SUB(@month_start, INTERVAL 3 MONTH);
SET @m4 = DATE_SUB(@month_start, INTERVAL 4 MONTH);
SET @m5 = DATE_SUB(@month_start, INTERVAL 5 MONTH);
SET @d1 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m5, @m4) * 1/4), @m5);
SET @d2 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m5, @m4) * 2/4), @m5);
SET @d3 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m5, @m4) * 3/4), @m5);
SET @d4 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m4, @m3) * 1/5), @m4);
SET @d5 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m4, @m3) * 2/5), @m4);
SET @d6 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m4, @m3) * 3/5), @m4);
SET @d7 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m4, @m3) * 4/5), @m4);
SET @d8 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m3, @m2) * 1/6), @m3);
SET @d9 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m3, @m2) * 2/6), @m3);
SET @d10 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m3, @m2) * 3/6), @m3);
SET @d11 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m3, @m2) * 4/6), @m3);
SET @d12 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m3, @m2) * 5/6), @m3);
SET @d13 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m2, @m1) * 1/6), @m2);
SET @d14 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m2, @m1) * 2/6), @m2);
SET @d15 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m2, @m1) * 3/6), @m2);
SET @d16 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m2, @m1) * 4/6), @m2);
SET @d17 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m2, @m1) * 5/6), @m2);
SET @d18 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 1/8), @m1);
SET @d19 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 2/8), @m1);
SET @d20 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 3/8), @m1);
SET @d21 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 4/8), @m1);
SET @d22 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 5/8), @m1);
SET @d23 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 6/8), @m1);
SET @d24 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 7/8), @m1);
SET @d25 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 1/9), @m0);
SET @d26 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 2/9), @m0);
SET @d27 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 3/9), @m0);
SET @d28 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 4/9), @m0);
SET @d29 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 5/9), @m0);
SET @d30 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 6/9), @m0);
SET @d31 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 7/9), @m0);
SET @d32 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 8/9), @m0);
SET @d33 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 23/51), @m0);
SET @d34 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 40/51), @m0);
SET @d35 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 8/51), @m0);
SET @d36 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 25/51), @m0);
SET @d37 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 42/51), @m0);
SET @d38 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 10/51), @m0);
SET @d39 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 27/51), @m0);
SET @d40 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 44/51), @m0);
SET @d41 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 12/51), @m0);
SET @d42 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 29/51), @m0);
SET @d43 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 46/51), @m0);
SET @d44 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 14/51), @m0);
SET @d45 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 31/51), @m0);
SET @d46 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 48/51), @m0);
SET @d47 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 16/51), @m0);
SET @d48 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 33/51), @m0);
SET @d49 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 1/51), @m0);
SET @d50 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 18/51), @m0);
SET @d51 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 35/51), @m0);
SET @d52 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 3/51), @m0);
SET @d53 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 20/51), @m0);
SET @d54 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 37/51), @m0);
SET @d55 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 5/51), @m0);
SET @d56 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 22/51), @m0);
SET @d57 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 39/51), @m0);
SET @d58 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 7/51), @m0);
SET @d59 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 24/51), @m0);
SET @d60 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 41/51), @m0);
SET @d61 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 9/51), @m1);
SET @d62 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 26/51), @m1);
SET @d63 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 43/51), @m0);
SET @d64 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 11/51), @m0);
SET @d65 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 28/51), @m0);
SET @d66 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 45/51), @m0);
SET @d67 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 13/51), @m0);
SET @d68 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 30/51), @m0);
SET @d69 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 47/51), @m0);
SET @d70 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 15/51), @m0);
SET @d71 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 32/51), @m0);
SET @d72 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 49/51), @m0);
SET @d73 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 17/51), @m1);
SET @d74 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m1, @m0) * 34/51), @m1);
SET @d75 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 2/51), @m0);
SET @d76 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 19/51), @m0);
SET @d77 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 36/51), @m0);
SET @d78 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 4/51), @m0);
SET @d79 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 21/51), @m0);
SET @d80 = TIMESTAMPADD(SECOND, FLOOR(TIMESTAMPDIFF(SECOND, @m0, @qa_now) * 38/51), @m0);

-- orders (80)
INSERT INTO orders (order_id, order_number, user_id, subtotal_amount, shipping_fee, total_amount, order_status, shipping_address, shipping_recipient, shipping_phone, shipping_carrier, tracking_number, admin_notes, inventory_state, created_at, updated_at)
SELECT * FROM (
    SELECT 1 AS order_id, 'SM-QA-001' AS order_number, 3 AS user_id, 283 AS subtotal_amount, 8 AS shipping_fee, 291 AS total_amount, 'Completed' AS order_status, '3, Jalan Contoh, 96400 Mukah, Sarawak' AS shipping_address, 'Aaron Lee' AS shipping_recipient, '0100000003' AS shipping_phone, 'Pos Laju' AS shipping_carrier, 'TEST-MY-0001' AS tracking_number, NULL AS admin_notes, 'deducted' AS inventory_state, @d1 AS created_at, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d1)) AS updated_at
    UNION ALL
    SELECT 2, 'SM-QA-002', 8, 244, 10, 254, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0002', NULL, 'deducted', @d2, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d2))
    UNION ALL
    SELECT 3, 'SM-QA-003', 9, 269, 15, 284, 'Completed', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'DHL eCommerce', 'TEST-MY-0003', NULL, 'deducted', @d3, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d3))
    UNION ALL
    SELECT 4, 'SM-QA-004', 3, 93, 8, 101, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0004', NULL, 'deducted', @d4, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d4))
    UNION ALL
    SELECT 5, 'SM-QA-005', 8, 300, 10, 310, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0005', NULL, 'deducted', @d5, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d5))
    UNION ALL
    SELECT 6, 'SM-QA-006', 2, 176, 15, 191, 'Completed', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'DHL eCommerce', 'TEST-MY-0006', NULL, 'deducted', @d6, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d6))
    UNION ALL
    SELECT 7, 'SM-QA-007', 3, 78, 8, 86, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0007', NULL, 'deducted', @d7, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d7))
    UNION ALL
    SELECT 8, 'SM-QA-008', 8, 309, 10, 319, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0008', NULL, 'deducted', @d8, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d8))
    UNION ALL
    SELECT 9, 'SM-QA-009', 11, 129, 15, 144, 'Completed', '11, Jalan Contoh, 96400 Mukah, Sarawak', 'Ian Teo', '0100000011', 'DHL eCommerce', 'TEST-MY-0009', NULL, 'deducted', @d9, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d9))
    UNION ALL
    SELECT 10, 'SM-QA-010', 3, 355, 8, 363, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0010', NULL, 'deducted', @d10, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d10))
    UNION ALL
    SELECT 11, 'SM-QA-011', 8, 275, 10, 285, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0011', NULL, 'deducted', @d11, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d11))
    UNION ALL
    SELECT 12, 'SM-QA-012', 12, 220, 15, 235, 'Completed', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'DHL eCommerce', 'TEST-MY-0012', NULL, 'deducted', @d12, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d12))
    UNION ALL
    SELECT 13, 'SM-QA-013', 3, 100, 8, 108, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0013', NULL, 'deducted', @d13, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d13))
    UNION ALL
    SELECT 14, 'SM-QA-014', 8, 121, 10, 131, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0014', NULL, 'deducted', @d14, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d14))
    UNION ALL
    SELECT 15, 'SM-QA-015', 13, 255, 15, 270, 'Completed', '13, Jalan Contoh, 98000 Miri, Sarawak', 'Kevin Low', '0100000013', 'DHL eCommerce', 'TEST-MY-0015', NULL, 'deducted', @d15, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d15))
    UNION ALL
    SELECT 16, 'SM-QA-016', 3, 195, 8, 203, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0016', NULL, 'deducted', @d16, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d16))
    UNION ALL
    SELECT 17, 'SM-QA-017', 8, 83, 10, 93, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0017', NULL, 'deducted', @d17, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d17))
    UNION ALL
    SELECT 18, 'SM-QA-018', 4, 585, 15, 600, 'Completed', '4, Jalan Contoh, 93000 Kuching, Sarawak', 'Bina Ling', '0100000004', 'DHL eCommerce', 'TEST-MY-0018', NULL, 'deducted', @d18, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d18))
    UNION ALL
    SELECT 19, 'SM-QA-019', 3, 340, 8, 348, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0019', NULL, 'deducted', @d19, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d19))
    UNION ALL
    SELECT 20, 'SM-QA-020', 8, 480, 10, 490, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0020', NULL, 'deducted', @d20, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d20))
    UNION ALL
    SELECT 21, 'SM-QA-021', 9, 98, 15, 113, 'Completed', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'DHL eCommerce', 'TEST-MY-0021', NULL, 'deducted', @d21, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d21))
    UNION ALL
    SELECT 22, 'SM-QA-022', 3, 150, 8, 158, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0022', NULL, 'deducted', @d22, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d22))
    UNION ALL
    SELECT 23, 'SM-QA-023', 8, 248, 10, 258, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0023', NULL, 'deducted', @d23, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d23))
    UNION ALL
    SELECT 24, 'SM-QA-024', 1, 145, 15, 160, 'Completed', '1, Jalan Contoh, 98000 Miri, Sarawak', 'Amir Tan', '0100000001', 'DHL eCommerce', 'TEST-MY-0024', NULL, 'deducted', @d24, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d24))
    UNION ALL
    SELECT 25, 'SM-QA-025', 3, 121, 8, 129, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0025', NULL, 'deducted', @d25, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d25))
    UNION ALL
    SELECT 26, 'SM-QA-026', 8, 80, 10, 90, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0026', NULL, 'deducted', @d26, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d26))
    UNION ALL
    SELECT 27, 'SM-QA-027', 10, 245, 15, 260, 'Completed', '10, Jalan Contoh, 96000 Sibu, Sarawak', 'Hana Sim', '0100000010', 'DHL eCommerce', 'TEST-MY-0027', NULL, 'deducted', @d27, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d27))
    UNION ALL
    SELECT 28, 'SM-QA-028', 3, 324, 8, 332, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0028', NULL, 'deducted', @d28, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d28))
    UNION ALL
    SELECT 29, 'SM-QA-029', 8, 280, 10, 290, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0029', NULL, 'deducted', @d29, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d29))
    UNION ALL
    SELECT 30, 'SM-QA-030', 2, 85, 15, 100, 'Completed', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'DHL eCommerce', 'TEST-MY-0030', NULL, 'deducted', @d30, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d30))
    UNION ALL
    SELECT 31, 'SM-QA-031', 3, 210, 8, 218, 'Completed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0031', NULL, 'deducted', @d31, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d31))
    UNION ALL
    SELECT 32, 'SM-QA-032', 8, 235, 10, 245, 'Completed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', 'TEST-MY-0032', NULL, 'deducted', @d32, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d32))
    UNION ALL
    SELECT 33, 'SM-QA-033', 2, 229, 15, 244, 'Confirmed', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'DHL eCommerce', NULL, NULL, 'deducted', @d33, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d33))
    UNION ALL
    SELECT 34, 'SM-QA-034', 3, 185, 8, 193, 'Confirmed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', NULL, NULL, 'deducted', @d34, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d34))
    UNION ALL
    SELECT 35, 'SM-QA-035', 4, 290, 10, 300, 'Confirmed', '4, Jalan Contoh, 93000 Kuching, Sarawak', 'Bina Ling', '0100000004', 'J&T Express', NULL, NULL, 'deducted', @d35, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d35))
    UNION ALL
    SELECT 36, 'SM-QA-036', 6, 229, 15, 244, 'Confirmed', '6, Jalan Contoh, 96000 Sibu, Sarawak', 'Daniel Wong', '0100000006', 'DHL eCommerce', NULL, NULL, 'deducted', @d36, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d36))
    UNION ALL
    SELECT 37, 'SM-QA-037', 7, 175, 8, 183, 'Confirmed', '7, Jalan Contoh, 96400 Mukah, Sarawak', 'Eva Ong', '0100000007', 'Pos Laju', NULL, NULL, 'deducted', @d37, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d37))
    UNION ALL
    SELECT 38, 'SM-QA-038', 8, 85, 10, 95, 'Confirmed', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', NULL, NULL, 'deducted', @d38, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d38))
    UNION ALL
    SELECT 39, 'SM-QA-039', 9, 73, 15, 88, 'Confirmed', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'DHL eCommerce', NULL, NULL, 'deducted', @d39, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d39))
    UNION ALL
    SELECT 40, 'SM-QA-040', 10, 280, 8, 288, 'Confirmed', '10, Jalan Contoh, 96000 Sibu, Sarawak', 'Hana Sim', '0100000010', 'Pos Laju', NULL, NULL, 'deducted', @d40, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d40))
    UNION ALL
    SELECT 41, 'SM-QA-041', 11, 80, 10, 90, 'Confirmed', '11, Jalan Contoh, 96400 Mukah, Sarawak', 'Ian Teo', '0100000011', 'J&T Express', NULL, NULL, 'deducted', @d41, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d41))
    UNION ALL
    SELECT 42, 'SM-QA-042', 12, 45, 15, 60, 'Confirmed', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'DHL eCommerce', NULL, NULL, 'deducted', @d42, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d42))
    UNION ALL
    SELECT 43, 'SM-QA-043', 13, 65, 8, 73, 'Processing', '13, Jalan Contoh, 98000 Miri, Sarawak', 'Kevin Low', '0100000013', 'Pos Laju', NULL, NULL, 'deducted', @d43, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d43))
    UNION ALL
    SELECT 44, 'SM-QA-044', 3, 75, 10, 85, 'Processing', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'J&T Express', NULL, NULL, 'deducted', @d44, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d44))
    UNION ALL
    SELECT 45, 'SM-QA-045', 2, 135, 15, 150, 'Processing', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'DHL eCommerce', NULL, NULL, 'deducted', @d45, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d45))
    UNION ALL
    SELECT 46, 'SM-QA-046', 3, 244, 8, 252, 'Processing', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', NULL, NULL, 'deducted', @d46, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d46))
    UNION ALL
    SELECT 47, 'SM-QA-047', 4, 290, 10, 300, 'Processing', '4, Jalan Contoh, 93000 Kuching, Sarawak', 'Bina Ling', '0100000004', 'J&T Express', NULL, NULL, 'deducted', @d47, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d47))
    UNION ALL
    SELECT 48, 'SM-QA-048', 6, 240, 15, 255, 'Processing', '6, Jalan Contoh, 96000 Sibu, Sarawak', 'Daniel Wong', '0100000006', 'DHL eCommerce', NULL, NULL, 'deducted', @d48, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d48))
    UNION ALL
    SELECT 49, 'SM-QA-049', 7, 60, 8, 68, 'Processing', '7, Jalan Contoh, 96400 Mukah, Sarawak', 'Eva Ong', '0100000007', 'Pos Laju', NULL, NULL, 'deducted', @d49, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d49))
    UNION ALL
    SELECT 50, 'SM-QA-050', 8, 63, 10, 73, 'Processing', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', NULL, NULL, 'deducted', @d50, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d50))
    UNION ALL
    SELECT 51, 'SM-QA-051', 9, 305, 15, 320, 'Processing', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'DHL eCommerce', NULL, NULL, 'deducted', @d51, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d51))
    UNION ALL
    SELECT 52, 'SM-QA-052', 10, 75, 8, 83, 'Processing', '10, Jalan Contoh, 96000 Sibu, Sarawak', 'Hana Sim', '0100000010', 'Pos Laju', NULL, NULL, 'deducted', @d52, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d52))
    UNION ALL
    SELECT 53, 'SM-QA-053', 11, 63, 10, 73, 'Shipped', '11, Jalan Contoh, 96400 Mukah, Sarawak', 'Ian Teo', '0100000011', 'J&T Express', 'TEST-MY-0053', NULL, 'deducted', @d53, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d53))
    UNION ALL
    SELECT 54, 'SM-QA-054', 12, 158, 15, 173, 'Shipped', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'DHL eCommerce', 'TEST-MY-0054', NULL, 'deducted', @d54, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d54))
    UNION ALL
    SELECT 55, 'SM-QA-055', 13, 235, 8, 243, 'Shipped', '13, Jalan Contoh, 98000 Miri, Sarawak', 'Kevin Low', '0100000013', 'Pos Laju', 'TEST-MY-0055', NULL, 'deducted', @d55, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d55))
    UNION ALL
    SELECT 56, 'SM-QA-056', 3, 53, 10, 63, 'Shipped', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'J&T Express', 'TEST-MY-0056', NULL, 'deducted', @d56, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d56))
    UNION ALL
    SELECT 57, 'SM-QA-057', 2, 150, 15, 165, 'Shipped', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'DHL eCommerce', 'TEST-MY-0057', NULL, 'deducted', @d57, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d57))
    UNION ALL
    SELECT 58, 'SM-QA-058', 3, 145, 8, 153, 'Shipped', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', 'TEST-MY-0058', NULL, 'deducted', @d58, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d58))
    UNION ALL
    SELECT 59, 'SM-QA-059', 4, 80, 10, 90, 'Shipped', '4, Jalan Contoh, 93000 Kuching, Sarawak', 'Bina Ling', '0100000004', 'J&T Express', 'TEST-MY-0059', NULL, 'deducted', @d59, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d59))
    UNION ALL
    SELECT 60, 'SM-QA-060', 6, 224, 15, 239, 'Shipped', '6, Jalan Contoh, 96000 Sibu, Sarawak', 'Daniel Wong', '0100000006', 'DHL eCommerce', 'TEST-MY-0060', NULL, 'deducted', @d60, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d60))
    UNION ALL
    SELECT 61, 'SM-QA-061', 7, 285, 8, 293, 'Cancelled', '7, Jalan Contoh, 96400 Mukah, Sarawak', 'Eva Ong', '0100000007', 'Pos Laju', NULL, NULL, 'restored', @d61, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d61))
    UNION ALL
    SELECT 62, 'SM-QA-062', 8, 295, 10, 305, 'Cancelled', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'J&T Express', NULL, NULL, 'restored', @d62, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d62))
    UNION ALL
    SELECT 63, 'SM-QA-063', 9, 75, 15, 90, 'Cancelled', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d63, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d63))
    UNION ALL
    SELECT 64, 'SM-QA-064', 10, 255, 8, 263, 'Cancelled', '10, Jalan Contoh, 96000 Sibu, Sarawak', 'Hana Sim', '0100000010', 'Pos Laju', NULL, NULL, 'not_deducted', @d64, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d64))
    UNION ALL
    SELECT 65, 'SM-QA-065', 11, 370, 10, 380, 'Cancelled', '11, Jalan Contoh, 96400 Mukah, Sarawak', 'Ian Teo', '0100000011', 'J&T Express', NULL, NULL, 'not_deducted', @d65, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d65))
    UNION ALL
    SELECT 66, 'SM-QA-066', 12, 234, 15, 249, 'Cancelled', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d66, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d66))
    UNION ALL
    SELECT 67, 'SM-QA-067', 13, 85, 8, 93, 'Cancelled', '13, Jalan Contoh, 98000 Miri, Sarawak', 'Kevin Low', '0100000013', 'Pos Laju', NULL, NULL, 'not_deducted', @d67, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d67))
    UNION ALL
    SELECT 68, 'SM-QA-068', 3, 260, 10, 270, 'Cancelled', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'J&T Express', NULL, NULL, 'not_deducted', @d68, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d68))
    UNION ALL
    SELECT 69, 'SM-QA-069', 6, 63, 15, 78, 'Pending Payment', '6, Jalan Contoh, 96000 Sibu, Sarawak', 'Daniel Wong', '0100000006', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d69, @d69
    UNION ALL
    SELECT 70, 'SM-QA-070', 4, 135, 8, 143, 'Pending Payment', '4, Jalan Contoh, 93000 Kuching, Sarawak', 'Bina Ling', '0100000004', 'Pos Laju', NULL, NULL, 'not_deducted', @d70, @d70
    UNION ALL
    SELECT 71, 'SM-QA-071', 9, 244, 10, 254, 'Pending Payment', '9, Jalan Contoh, 98000 Miri, Sarawak', 'Grace Liew', '0100000009', 'J&T Express', NULL, NULL, 'not_deducted', @d71, @d71
    UNION ALL
    SELECT 72, 'SM-QA-072', 11, 319, 15, 334, 'Pending Payment', '11, Jalan Contoh, 96400 Mukah, Sarawak', 'Ian Teo', '0100000011', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d72, @d72
    UNION ALL
    SELECT 73, 'QA-RESTORE', 3, 395, 8, 403, 'Pending Payment', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'Pos Laju', NULL, NULL, 'deducted', @d73, @d73
    UNION ALL
    SELECT 74, 'QA-UNKNOWN-STOCK', 12, 235, 10, 245, 'Pending Payment', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'J&T Express', NULL, 'Check stock history', NULL, @d74, @d74
    UNION ALL
    SELECT 75, 'SM-QA-075', 8, 248, 15, 263, 'Pending Payment', '8, Jalan Contoh, 93000 Kuching, Sarawak', 'Farah Chan', '0100000008', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d75, @d75
    UNION ALL
    SELECT 76, 'SM-QA-076', 2, 214, 8, 222, 'Pending Payment', '2, Jalan Contoh, 96000 Sibu, Sarawak', 'Nora Lim', '0100000002', 'Pos Laju', NULL, NULL, 'not_deducted', @d76, @d76
    UNION ALL
    SELECT 77, 'SM-QA-077', 7, 85, 10, 95, 'Failed', '7, Jalan Contoh, 96400 Mukah, Sarawak', 'Eva Ong', '0100000007', 'J&T Express', NULL, NULL, 'not_deducted', @d77, @d77
    UNION ALL
    SELECT 78, 'SM-QA-078', 12, 90, 15, 105, 'Failed', '12, Jalan Contoh, 93000 Kuching, Sarawak', 'Julia Goh', '0100000012', 'DHL eCommerce', NULL, NULL, 'not_deducted', @d78, @d78
    UNION ALL
    SELECT 79, 'SM-QA-079', 13, 305, 8, 313, 'Failed', '13, Jalan Contoh, 98000 Miri, Sarawak', 'Kevin Low', '0100000013', 'Pos Laju', NULL, NULL, 'not_deducted', @d79, @d79
    UNION ALL
    SELECT 80, 'SM-QA-080', 3, 229, 10, 239, 'Failed', '3, Jalan Contoh, 96400 Mukah, Sarawak', 'Aaron Lee', '0100000003', 'J&T Express', NULL, NULL, 'not_deducted', @d80, @d80
) AS fixture WHERE @qa_load = 1;

-- order_items (160)
INSERT INTO order_items (order_item_id, order_id, product_id, unit_price, quantity, line_total)
SELECT * FROM (
    SELECT 1 AS order_item_id, 1 AS order_id, 5 AS product_id, 248 AS unit_price, 1 AS quantity, 248 AS line_total
    UNION ALL
    SELECT 2, 1, 15, 35, 1, 35
    UNION ALL
    SELECT 3, 2, 6, 45, 1, 45
    UNION ALL
    SELECT 4, 2, 1, 199, 1, 199
    UNION ALL
    SELECT 5, 3, 1, 199, 1, 199
    UNION ALL
    SELECT 6, 3, 15, 35, 2, 70
    UNION ALL
    SELECT 7, 4, 18, 38, 1, 38
    UNION ALL
    SELECT 8, 4, 16, 55, 1, 55
    UNION ALL
    SELECT 9, 5, 16, 55, 3, 165
    UNION ALL
    SELECT 10, 5, 6, 45, 3, 135
    UNION ALL
    SELECT 11, 6, 10, 28, 2, 56
    UNION ALL
    SELECT 12, 6, 13, 40, 3, 120
    UNION ALL
    SELECT 13, 7, 13, 40, 1, 40
    UNION ALL
    SELECT 14, 7, 18, 38, 1, 38
    UNION ALL
    SELECT 15, 8, 1, 199, 1, 199
    UNION ALL
    SELECT 16, 8, 16, 55, 2, 110
    UNION ALL
    SELECT 17, 9, 9, 15, 3, 45
    UNION ALL
    SELECT 18, 9, 10, 28, 3, 84
    UNION ALL
    SELECT 19, 10, 5, 250, 1, 250
    UNION ALL
    SELECT 20, 10, 15, 35, 3, 105
    UNION ALL
    SELECT 21, 11, 5, 250, 1, 250
    UNION ALL
    SELECT 22, 11, 8, 25, 1, 25
    UNION ALL
    SELECT 23, 12, 17, 65, 2, 130
    UNION ALL
    SELECT 24, 12, 7, 30, 3, 90
    UNION ALL
    SELECT 25, 13, 17, 65, 1, 65
    UNION ALL
    SELECT 26, 13, 15, 35, 1, 35
    UNION ALL
    SELECT 27, 14, 18, 38, 2, 76
    UNION ALL
    SELECT 28, 14, 6, 45, 1, 45
    UNION ALL
    SELECT 29, 15, 13, 40, 3, 120
    UNION ALL
    SELECT 30, 15, 6, 45, 3, 135
    UNION ALL
    SELECT 31, 16, 7, 30, 1, 30
    UNION ALL
    SELECT 32, 16, 16, 55, 3, 165
    UNION ALL
    SELECT 33, 17, 10, 28, 1, 28
    UNION ALL
    SELECT 34, 17, 16, 55, 1, 55
    UNION ALL
    SELECT 35, 18, 9, 15, 3, 45
    UNION ALL
    SELECT 36, 18, 12, 180, 3, 540
    UNION ALL
    SELECT 37, 19, 5, 250, 1, 250
    UNION ALL
    SELECT 38, 19, 6, 45, 2, 90
    UNION ALL
    SELECT 39, 20, 13, 40, 3, 120
    UNION ALL
    SELECT 40, 20, 12, 180, 2, 360
    UNION ALL
    SELECT 41, 21, 15, 35, 2, 70
    UNION ALL
    SELECT 42, 21, 10, 28, 1, 28
    UNION ALL
    SELECT 43, 22, 6, 45, 3, 135
    UNION ALL
    SELECT 44, 22, 9, 15, 1, 15
    UNION ALL
    SELECT 45, 23, 4, 220, 1, 220
    UNION ALL
    SELECT 46, 23, 10, 28, 1, 28
    UNION ALL
    SELECT 47, 24, 13, 40, 1, 40
    UNION ALL
    SELECT 48, 24, 15, 35, 3, 105
    UNION ALL
    SELECT 49, 25, 10, 28, 2, 56
    UNION ALL
    SELECT 50, 25, 17, 65, 1, 65
    UNION ALL
    SELECT 51, 26, 9, 15, 1, 15
    UNION ALL
    SELECT 52, 26, 17, 65, 1, 65
    UNION ALL
    SELECT 53, 27, 4, 220, 1, 220
    UNION ALL
    SELECT 54, 27, 8, 25, 1, 25
    UNION ALL
    SELECT 55, 28, 11, 120, 2, 240
    UNION ALL
    SELECT 56, 28, 10, 28, 3, 84
    UNION ALL
    SELECT 57, 29, 9, 15, 2, 30
    UNION ALL
    SELECT 58, 29, 5, 250, 1, 250
    UNION ALL
    SELECT 59, 30, 9, 15, 1, 15
    UNION ALL
    SELECT 60, 30, 15, 35, 2, 70
    UNION ALL
    SELECT 61, 31, 7, 30, 3, 90
    UNION ALL
    SELECT 62, 31, 13, 40, 3, 120
    UNION ALL
    SELECT 63, 32, 2, 210, 1, 210
    UNION ALL
    SELECT 64, 32, 8, 25, 1, 25
    UNION ALL
    SELECT 65, 33, 7, 30, 1, 30
    UNION ALL
    SELECT 66, 33, 1, 199, 1, 199
    UNION ALL
    SELECT 67, 34, 17, 65, 1, 65
    UNION ALL
    SELECT 68, 34, 11, 120, 1, 120
    UNION ALL
    SELECT 69, 35, 13, 40, 1, 40
    UNION ALL
    SELECT 70, 35, 5, 250, 1, 250
    UNION ALL
    SELECT 71, 36, 1, 199, 1, 199
    UNION ALL
    SELECT 72, 36, 7, 30, 1, 30
    UNION ALL
    SELECT 73, 37, 16, 55, 1, 55
    UNION ALL
    SELECT 74, 37, 11, 120, 1, 120
    UNION ALL
    SELECT 75, 38, 16, 55, 1, 55
    UNION ALL
    SELECT 76, 38, 7, 30, 1, 30
    UNION ALL
    SELECT 77, 39, 15, 35, 1, 35
    UNION ALL
    SELECT 78, 39, 18, 38, 1, 38
    UNION ALL
    SELECT 79, 40, 5, 250, 1, 250
    UNION ALL
    SELECT 80, 40, 7, 30, 1, 30
    UNION ALL
    SELECT 81, 41, 16, 55, 1, 55
    UNION ALL
    SELECT 82, 41, 8, 25, 1, 25
    UNION ALL
    SELECT 83, 42, 9, 15, 1, 15
    UNION ALL
    SELECT 84, 42, 7, 30, 1, 30
    UNION ALL
    SELECT 85, 43, 15, 35, 1, 35
    UNION ALL
    SELECT 86, 43, 7, 30, 1, 30
    UNION ALL
    SELECT 87, 44, 7, 30, 1, 30
    UNION ALL
    SELECT 88, 44, 6, 45, 1, 45
    UNION ALL
    SELECT 89, 45, 9, 15, 1, 15
    UNION ALL
    SELECT 90, 45, 11, 120, 1, 120
    UNION ALL
    SELECT 91, 46, 1, 199, 1, 199
    UNION ALL
    SELECT 92, 46, 6, 45, 1, 45
    UNION ALL
    SELECT 93, 47, 13, 40, 1, 40
    UNION ALL
    SELECT 94, 47, 5, 250, 1, 250
    UNION ALL
    SELECT 95, 48, 7, 30, 1, 30
    UNION ALL
    SELECT 96, 48, 2, 210, 1, 210
    UNION ALL
    SELECT 97, 49, 6, 45, 1, 45
    UNION ALL
    SELECT 98, 49, 9, 15, 1, 15
    UNION ALL
    SELECT 99, 50, 10, 28, 1, 28
    UNION ALL
    SELECT 100, 50, 15, 35, 1, 35
    UNION ALL
    SELECT 101, 51, 16, 55, 1, 55
    UNION ALL
    SELECT 102, 51, 5, 250, 1, 250
    UNION ALL
    SELECT 103, 52, 13, 40, 1, 40
    UNION ALL
    SELECT 104, 52, 15, 35, 1, 35
    UNION ALL
    SELECT 105, 53, 8, 25, 1, 25
    UNION ALL
    SELECT 106, 53, 18, 38, 1, 38
    UNION ALL
    SELECT 107, 54, 11, 120, 1, 120
    UNION ALL
    SELECT 108, 54, 18, 38, 1, 38
    UNION ALL
    SELECT 109, 55, 9, 15, 1, 15
    UNION ALL
    SELECT 110, 55, 4, 220, 1, 220
    UNION ALL
    SELECT 111, 56, 9, 15, 1, 15
    UNION ALL
    SELECT 112, 56, 18, 38, 1, 38
    UNION ALL
    SELECT 113, 57, 11, 120, 1, 120
    UNION ALL
    SELECT 114, 57, 7, 30, 1, 30
    UNION ALL
    SELECT 115, 58, 11, 120, 1, 120
    UNION ALL
    SELECT 116, 58, 8, 25, 1, 25
    UNION ALL
    SELECT 117, 59, 17, 65, 1, 65
    UNION ALL
    SELECT 118, 59, 9, 15, 1, 15
    UNION ALL
    SELECT 119, 60, 1, 199, 1, 199
    UNION ALL
    SELECT 120, 60, 8, 25, 1, 25
    UNION ALL
    SELECT 121, 61, 15, 35, 1, 35
    UNION ALL
    SELECT 122, 61, 5, 250, 1, 250
    UNION ALL
    SELECT 123, 62, 5, 250, 1, 250
    UNION ALL
    SELECT 124, 62, 6, 45, 1, 45
    UNION ALL
    SELECT 125, 63, 15, 35, 1, 35
    UNION ALL
    SELECT 126, 63, 13, 40, 1, 40
    UNION ALL
    SELECT 127, 64, 6, 45, 1, 45
    UNION ALL
    SELECT 128, 64, 2, 210, 1, 210
    UNION ALL
    SELECT 129, 65, 5, 250, 1, 250
    UNION ALL
    SELECT 130, 65, 11, 120, 1, 120
    UNION ALL
    SELECT 131, 66, 1, 199, 1, 199
    UNION ALL
    SELECT 132, 66, 15, 35, 1, 35
    UNION ALL
    SELECT 133, 67, 13, 40, 1, 40
    UNION ALL
    SELECT 134, 67, 6, 45, 1, 45
    UNION ALL
    SELECT 135, 68, 13, 40, 1, 40
    UNION ALL
    SELECT 136, 68, 4, 220, 1, 220
    UNION ALL
    SELECT 137, 69, 10, 28, 1, 28
    UNION ALL
    SELECT 138, 69, 15, 35, 1, 35
    UNION ALL
    SELECT 139, 70, 11, 120, 1, 120
    UNION ALL
    SELECT 140, 70, 9, 15, 1, 15
    UNION ALL
    SELECT 141, 71, 1, 199, 1, 199
    UNION ALL
    SELECT 142, 71, 6, 45, 1, 45
    UNION ALL
    SELECT 143, 72, 1, 199, 1, 199
    UNION ALL
    SELECT 144, 72, 11, 120, 1, 120
    UNION ALL
    SELECT 145, 73, 12, 180, 2, 360
    UNION ALL
    SELECT 146, 73, 15, 35, 1, 35
    UNION ALL
    SELECT 147, 74, 4, 220, 1, 220
    UNION ALL
    SELECT 148, 74, 9, 15, 1, 15
    UNION ALL
    SELECT 149, 75, 4, 220, 1, 220
    UNION ALL
    SELECT 150, 75, 10, 28, 1, 28
    UNION ALL
    SELECT 151, 76, 1, 199, 1, 199
    UNION ALL
    SELECT 152, 76, 9, 15, 1, 15
    UNION ALL
    SELECT 153, 77, 6, 45, 1, 45
    UNION ALL
    SELECT 154, 77, 13, 40, 1, 40
    UNION ALL
    SELECT 155, 78, 17, 65, 1, 65
    UNION ALL
    SELECT 156, 78, 8, 25, 1, 25
    UNION ALL
    SELECT 157, 79, 5, 250, 1, 250
    UNION ALL
    SELECT 158, 79, 16, 55, 1, 55
    UNION ALL
    SELECT 159, 80, 1, 199, 1, 199
    UNION ALL
    SELECT 160, 80, 7, 30, 1, 30
) AS fixture WHERE @qa_load = 1;

-- payments (80)
INSERT INTO payments (payment_id, order_id, payment_method, payment_status, transaction_ref, paid_at)
SELECT * FROM (
    SELECT 1 AS payment_id, 1 AS order_id, 'Credit or debit card (simulated)' AS payment_method, 'Paid' AS payment_status, 'QA-TXN-0001' AS transaction_ref, @d1 AS paid_at
    UNION ALL
    SELECT 2, 2, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0002', @d2
    UNION ALL
    SELECT 3, 3, 'Online banking (simulated)', 'Paid', 'QA-TXN-0003', @d3
    UNION ALL
    SELECT 4, 4, 'Online banking (simulated)', 'Paid', 'QA-TXN-0004', @d4
    UNION ALL
    SELECT 5, 5, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0005', @d5
    UNION ALL
    SELECT 6, 6, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0006', @d6
    UNION ALL
    SELECT 7, 7, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0007', @d7
    UNION ALL
    SELECT 8, 8, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0008', @d8
    UNION ALL
    SELECT 9, 9, 'Online banking (simulated)', 'Paid', 'QA-TXN-0009', @d9
    UNION ALL
    SELECT 10, 10, 'Online banking (simulated)', 'Paid', 'QA-TXN-0010', @d10
    UNION ALL
    SELECT 11, 11, 'Online banking (simulated)', 'Paid', 'QA-TXN-0011', @d11
    UNION ALL
    SELECT 12, 12, 'Online banking (simulated)', 'Paid', 'QA-TXN-0012', @d12
    UNION ALL
    SELECT 13, 13, 'Online banking (simulated)', 'Paid', 'QA-TXN-0013', @d13
    UNION ALL
    SELECT 14, 14, 'Online banking (simulated)', 'Paid', 'QA-TXN-0014', @d14
    UNION ALL
    SELECT 15, 15, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0015', @d15
    UNION ALL
    SELECT 16, 16, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0016', @d16
    UNION ALL
    SELECT 17, 17, 'Online banking (simulated)', 'Paid', 'QA-TXN-0017', @d17
    UNION ALL
    SELECT 18, 18, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0018', @d18
    UNION ALL
    SELECT 19, 19, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0019', @d19
    UNION ALL
    SELECT 20, 20, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0020', @d20
    UNION ALL
    SELECT 21, 21, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0021', @d21
    UNION ALL
    SELECT 22, 22, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0022', @d22
    UNION ALL
    SELECT 23, 23, 'Online banking (simulated)', 'Paid', 'QA-TXN-0023', @d23
    UNION ALL
    SELECT 24, 24, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0024', @d24
    UNION ALL
    SELECT 25, 25, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0025', @d25
    UNION ALL
    SELECT 26, 26, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0026', @d26
    UNION ALL
    SELECT 27, 27, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0027', @d27
    UNION ALL
    SELECT 28, 28, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0028', @d28
    UNION ALL
    SELECT 29, 29, 'Online banking (simulated)', 'Paid', 'QA-TXN-0029', @d29
    UNION ALL
    SELECT 30, 30, 'Online banking (simulated)', 'Paid', 'QA-TXN-0030', @d30
    UNION ALL
    SELECT 31, 31, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0031', @d31
    UNION ALL
    SELECT 32, 32, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0032', @d32
    UNION ALL
    SELECT 33, 33, 'Online banking (simulated)', 'Paid', 'QA-TXN-0033', @d33
    UNION ALL
    SELECT 34, 34, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0034', @d34
    UNION ALL
    SELECT 35, 35, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0035', @d35
    UNION ALL
    SELECT 36, 36, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0036', @d36
    UNION ALL
    SELECT 37, 37, 'Online banking (simulated)', 'Paid', 'QA-TXN-0037', @d37
    UNION ALL
    SELECT 38, 38, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0038', @d38
    UNION ALL
    SELECT 39, 39, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0039', @d39
    UNION ALL
    SELECT 40, 40, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0040', @d40
    UNION ALL
    SELECT 41, 41, 'Online banking (simulated)', 'Paid', 'QA-TXN-0041', @d41
    UNION ALL
    SELECT 42, 42, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0042', @d42
    UNION ALL
    SELECT 43, 43, 'Online banking (simulated)', 'Paid', 'QA-TXN-0043', @d43
    UNION ALL
    SELECT 44, 44, 'Online banking (simulated)', 'Paid', 'QA-TXN-0044', @d44
    UNION ALL
    SELECT 45, 45, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0045', @d45
    UNION ALL
    SELECT 46, 46, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0046', @d46
    UNION ALL
    SELECT 47, 47, 'Online banking (simulated)', 'Paid', 'QA-TXN-0047', @d47
    UNION ALL
    SELECT 48, 48, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0048', @d48
    UNION ALL
    SELECT 49, 49, 'Online banking (simulated)', 'Paid', 'QA-TXN-0049', @d49
    UNION ALL
    SELECT 50, 50, 'Online banking (simulated)', 'Paid', 'QA-TXN-0050', @d50
    UNION ALL
    SELECT 51, 51, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0051', @d51
    UNION ALL
    SELECT 52, 52, 'Online banking (simulated)', 'Paid', 'QA-TXN-0052', @d52
    UNION ALL
    SELECT 53, 53, 'Online banking (simulated)', 'Paid', 'QA-TXN-0053', @d53
    UNION ALL
    SELECT 54, 54, 'Online banking (simulated)', 'Paid', 'QA-TXN-0054', @d54
    UNION ALL
    SELECT 55, 55, 'E-wallet (simulated)', 'Paid', 'QA-TXN-0055', @d55
    UNION ALL
    SELECT 56, 56, 'Online banking (simulated)', 'Paid', 'QA-TXN-0056', @d56
    UNION ALL
    SELECT 57, 57, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0057', @d57
    UNION ALL
    SELECT 58, 58, 'Online banking (simulated)', 'Paid', 'QA-TXN-0058', @d58
    UNION ALL
    SELECT 59, 59, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0059', @d59
    UNION ALL
    SELECT 60, 60, 'Credit or debit card (simulated)', 'Paid', 'QA-TXN-0060', @d60
    UNION ALL
    SELECT 61, 61, 'Credit or debit card (simulated)', 'Refunded', 'QA-TXN-0061', @d61
    UNION ALL
    SELECT 62, 62, 'E-wallet (simulated)', 'Refunded', 'QA-TXN-0062', @d62
    UNION ALL
    SELECT 63, 63, 'Credit or debit card (simulated)', 'Failed', 'QA-TXN-0063', NULL
    UNION ALL
    SELECT 64, 64, 'Online banking (simulated)', 'Failed', 'QA-TXN-0064', NULL
    UNION ALL
    SELECT 65, 65, 'Online banking (simulated)', 'Failed', 'QA-TXN-0065', NULL
    UNION ALL
    SELECT 66, 66, 'Online banking (simulated)', 'Failed', 'QA-TXN-0066', NULL
    UNION ALL
    SELECT 67, 67, 'Credit or debit card (simulated)', 'Failed', 'QA-TXN-0067', NULL
    UNION ALL
    SELECT 68, 68, 'Online banking (simulated)', 'Failed', 'QA-TXN-0068', NULL
    UNION ALL
    SELECT 69, 69, 'Online banking (simulated)', 'Pending', 'OPEN-69-abdf27facb7bf1442f1e3230805b41d8f5809e85f7bcae540269f8c10d1d5aae', NULL
    UNION ALL
    SELECT 70, 70, 'Online banking (simulated)', 'Pending', 'QA-TXN-0070', NULL
    UNION ALL
    SELECT 71, 71, 'Online banking (simulated)', 'Pending', 'QA-TXN-0071', NULL
    UNION ALL
    SELECT 72, 72, 'Online banking (simulated)', 'Pending', 'QA-TXN-0072', NULL
    UNION ALL
    SELECT 73, 73, 'E-wallet (simulated)', 'Pending', 'QA-TXN-0073', NULL
    UNION ALL
    SELECT 74, 74, 'Credit or debit card (simulated)', 'Pending', 'QA-TXN-0074', NULL
    UNION ALL
    SELECT 75, 75, 'E-wallet (simulated)', 'Pending', 'QA-TXN-0075', NULL
    UNION ALL
    SELECT 76, 76, 'E-wallet (simulated)', 'Pending', 'QA-TXN-0076', NULL
    UNION ALL
    SELECT 77, 77, 'Online banking (simulated)', 'Failed', 'OPEN-77-6e04b71344f47c795869f063d79f4b8906d89f25d1537bde3c70c832f9856096', NULL
    UNION ALL
    SELECT 78, 78, 'E-wallet (simulated)', 'Failed', 'QA-TXN-0078', NULL
    UNION ALL
    SELECT 79, 79, 'Online banking (simulated)', 'Failed', 'QA-TXN-0079', NULL
    UNION ALL
    SELECT 80, 80, 'Credit or debit card (simulated)', 'Failed', 'QA-TXN-0080', NULL
) AS fixture WHERE @qa_load = 1;

-- notifications (148)
INSERT INTO notifications (notification_id, order_id, user_id, event_type, created_at, read_at)
SELECT * FROM (
    SELECT 1 AS notification_id, 1 AS order_id, 3 AS user_id, 'Processing' AS event_type, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d1)) AS created_at, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d1)) AS read_at
    UNION ALL
    SELECT 2, 1, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d1)), NULL
    UNION ALL
    SELECT 3, 1, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d1)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d1))
    UNION ALL
    SELECT 4, 2, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d2)), NULL
    UNION ALL
    SELECT 5, 2, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d2)), NULL
    UNION ALL
    SELECT 6, 2, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d2)), NULL
    UNION ALL
    SELECT 7, 3, 9, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d3)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d3))
    UNION ALL
    SELECT 8, 3, 9, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d3)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d3))
    UNION ALL
    SELECT 9, 3, 9, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d3)), NULL
    UNION ALL
    SELECT 10, 4, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d4)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d4))
    UNION ALL
    SELECT 11, 4, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d4)), NULL
    UNION ALL
    SELECT 12, 4, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d4)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d4))
    UNION ALL
    SELECT 13, 5, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d5)), NULL
    UNION ALL
    SELECT 14, 5, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d5)), NULL
    UNION ALL
    SELECT 15, 5, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d5)), NULL
    UNION ALL
    SELECT 16, 6, 2, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d6)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d6))
    UNION ALL
    SELECT 17, 6, 2, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d6)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d6))
    UNION ALL
    SELECT 18, 6, 2, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d6)), NULL
    UNION ALL
    SELECT 19, 7, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d7)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d7))
    UNION ALL
    SELECT 20, 7, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d7)), NULL
    UNION ALL
    SELECT 21, 7, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d7)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d7))
    UNION ALL
    SELECT 22, 8, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d8)), NULL
    UNION ALL
    SELECT 23, 8, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d8)), NULL
    UNION ALL
    SELECT 24, 8, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d8)), NULL
    UNION ALL
    SELECT 25, 9, 11, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d9)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d9))
    UNION ALL
    SELECT 26, 9, 11, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d9)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d9))
    UNION ALL
    SELECT 27, 9, 11, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d9)), NULL
    UNION ALL
    SELECT 28, 10, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d10)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d10))
    UNION ALL
    SELECT 29, 10, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d10)), NULL
    UNION ALL
    SELECT 30, 10, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d10)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d10))
    UNION ALL
    SELECT 31, 11, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d11)), NULL
    UNION ALL
    SELECT 32, 11, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d11)), NULL
    UNION ALL
    SELECT 33, 11, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d11)), NULL
    UNION ALL
    SELECT 34, 12, 12, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d12)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d12))
    UNION ALL
    SELECT 35, 12, 12, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d12)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d12))
    UNION ALL
    SELECT 36, 12, 12, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d12)), NULL
    UNION ALL
    SELECT 37, 13, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d13)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d13))
    UNION ALL
    SELECT 38, 13, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d13)), NULL
    UNION ALL
    SELECT 39, 13, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d13)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d13))
    UNION ALL
    SELECT 40, 14, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d14)), NULL
    UNION ALL
    SELECT 41, 14, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d14)), NULL
    UNION ALL
    SELECT 42, 14, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d14)), NULL
    UNION ALL
    SELECT 43, 15, 13, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d15)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d15))
    UNION ALL
    SELECT 44, 15, 13, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d15)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d15))
    UNION ALL
    SELECT 45, 15, 13, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d15)), NULL
    UNION ALL
    SELECT 46, 16, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d16)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d16))
    UNION ALL
    SELECT 47, 16, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d16)), NULL
    UNION ALL
    SELECT 48, 16, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d16)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d16))
    UNION ALL
    SELECT 49, 17, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d17)), NULL
    UNION ALL
    SELECT 50, 17, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d17)), NULL
    UNION ALL
    SELECT 51, 17, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d17)), NULL
    UNION ALL
    SELECT 52, 18, 4, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d18)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d18))
    UNION ALL
    SELECT 53, 18, 4, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d18)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d18))
    UNION ALL
    SELECT 54, 18, 4, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d18)), NULL
    UNION ALL
    SELECT 55, 61, 7, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d61)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d61))
    UNION ALL
    SELECT 56, 19, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d19)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d19))
    UNION ALL
    SELECT 57, 19, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d19)), NULL
    UNION ALL
    SELECT 58, 19, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d19)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d19))
    UNION ALL
    SELECT 59, 20, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d20)), NULL
    UNION ALL
    SELECT 60, 20, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d20)), NULL
    UNION ALL
    SELECT 61, 20, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d20)), NULL
    UNION ALL
    SELECT 62, 21, 9, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d21)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d21))
    UNION ALL
    SELECT 63, 21, 9, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d21)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d21))
    UNION ALL
    SELECT 64, 21, 9, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d21)), NULL
    UNION ALL
    SELECT 65, 62, 8, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d62)), NULL
    UNION ALL
    SELECT 66, 22, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d22)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d22))
    UNION ALL
    SELECT 67, 22, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d22)), NULL
    UNION ALL
    SELECT 68, 22, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d22)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d22))
    UNION ALL
    SELECT 69, 23, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d23)), NULL
    UNION ALL
    SELECT 70, 23, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d23)), NULL
    UNION ALL
    SELECT 71, 23, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d23)), NULL
    UNION ALL
    SELECT 72, 24, 1, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d24)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d24))
    UNION ALL
    SELECT 73, 24, 1, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d24)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d24))
    UNION ALL
    SELECT 74, 24, 1, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d24)), NULL
    UNION ALL
    SELECT 75, 49, 7, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d49)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d49))
    UNION ALL
    SELECT 76, 52, 10, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d52)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d52))
    UNION ALL
    SELECT 77, 55, 13, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d55)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d55))
    UNION ALL
    SELECT 78, 55, 13, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d55)), NULL
    UNION ALL
    SELECT 79, 55, 13, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d55)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d55))
    UNION ALL
    SELECT 80, 25, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d25)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d25))
    UNION ALL
    SELECT 81, 25, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d25)), NULL
    UNION ALL
    SELECT 82, 25, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d25)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d25))
    UNION ALL
    SELECT 83, 58, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d58)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d58))
    UNION ALL
    SELECT 84, 58, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d58)), NULL
    UNION ALL
    SELECT 85, 58, 3, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d58)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d58))
    UNION ALL
    SELECT 86, 35, 4, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d35)), NULL
    UNION ALL
    SELECT 87, 38, 8, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d38)), NULL
    UNION ALL
    SELECT 88, 64, 10, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d64)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d64))
    UNION ALL
    SELECT 89, 26, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d26)), NULL
    UNION ALL
    SELECT 90, 26, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d26)), NULL
    UNION ALL
    SELECT 91, 26, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d26)), NULL
    UNION ALL
    SELECT 92, 41, 11, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d41)), NULL
    UNION ALL
    SELECT 93, 67, 13, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d67)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d67))
    UNION ALL
    SELECT 94, 44, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d44)), NULL
    UNION ALL
    SELECT 95, 47, 4, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d47)), NULL
    UNION ALL
    SELECT 96, 27, 10, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d27)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d27))
    UNION ALL
    SELECT 97, 27, 10, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d27)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d27))
    UNION ALL
    SELECT 98, 27, 10, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d27)), NULL
    UNION ALL
    SELECT 99, 50, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d50)), NULL
    UNION ALL
    SELECT 100, 53, 11, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d53)), NULL
    UNION ALL
    SELECT 101, 53, 11, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d53)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d53))
    UNION ALL
    SELECT 102, 53, 11, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d53)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d53))
    UNION ALL
    SELECT 103, 56, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d56)), NULL
    UNION ALL
    SELECT 104, 56, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d56)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d56))
    UNION ALL
    SELECT 105, 56, 3, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d56)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d56))
    UNION ALL
    SELECT 106, 28, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d28)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d28))
    UNION ALL
    SELECT 107, 28, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d28)), NULL
    UNION ALL
    SELECT 108, 28, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d28)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d28))
    UNION ALL
    SELECT 109, 33, 2, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d33)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d33))
    UNION ALL
    SELECT 110, 59, 4, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d59)), NULL
    UNION ALL
    SELECT 111, 59, 4, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d59)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d59))
    UNION ALL
    SELECT 112, 59, 4, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d59)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d59))
    UNION ALL
    SELECT 113, 36, 6, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d36)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d36))
    UNION ALL
    SELECT 114, 39, 9, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d39)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d39))
    UNION ALL
    SELECT 115, 65, 11, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d65)), NULL
    UNION ALL
    SELECT 116, 29, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d29)), NULL
    UNION ALL
    SELECT 117, 29, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d29)), NULL
    UNION ALL
    SELECT 118, 29, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d29)), NULL
    UNION ALL
    SELECT 119, 42, 12, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d42)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d42))
    UNION ALL
    SELECT 120, 68, 3, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d68)), NULL
    UNION ALL
    SELECT 121, 45, 2, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d45)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d45))
    UNION ALL
    SELECT 122, 48, 6, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d48)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d48))
    UNION ALL
    SELECT 123, 30, 2, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d30)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d30))
    UNION ALL
    SELECT 124, 30, 2, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d30)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d30))
    UNION ALL
    SELECT 125, 30, 2, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d30)), NULL
    UNION ALL
    SELECT 126, 51, 9, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d51)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d51))
    UNION ALL
    SELECT 127, 54, 12, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d54)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d54))
    UNION ALL
    SELECT 128, 54, 12, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d54)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d54))
    UNION ALL
    SELECT 129, 54, 12, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d54)), NULL
    UNION ALL
    SELECT 130, 57, 2, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d57)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d57))
    UNION ALL
    SELECT 131, 57, 2, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d57)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d57))
    UNION ALL
    SELECT 132, 57, 2, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d57)), NULL
    UNION ALL
    SELECT 133, 31, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d31)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d31))
    UNION ALL
    SELECT 134, 31, 3, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d31)), NULL
    UNION ALL
    SELECT 135, 31, 3, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d31)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 190, @d31))
    UNION ALL
    SELECT 136, 34, 3, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d34)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d34))
    UNION ALL
    SELECT 137, 60, 6, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d60)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d60))
    UNION ALL
    SELECT 138, 60, 6, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d60)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 130, @d60))
    UNION ALL
    SELECT 139, 60, 6, 'Tracking', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d60)), NULL
    UNION ALL
    SELECT 140, 37, 7, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d37)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d37))
    UNION ALL
    SELECT 141, 63, 9, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d63)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d63))
    UNION ALL
    SELECT 142, 40, 10, 'Confirmed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d40)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d40))
    UNION ALL
    SELECT 143, 66, 12, 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d66)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d66))
    UNION ALL
    SELECT 144, 32, 8, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d32)), NULL
    UNION ALL
    SELECT 145, 32, 8, 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d32)), NULL
    UNION ALL
    SELECT 146, 32, 8, 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d32)), NULL
    UNION ALL
    SELECT 147, 43, 13, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d43)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d43))
    UNION ALL
    SELECT 148, 46, 3, 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d46)), LEAST(@qa_now, TIMESTAMPADD(MINUTE, 70, @d46))
) AS fixture WHERE @qa_load = 1;

-- audit_logs (134)
INSERT INTO audit_logs (admin_id, action_type, target_table, target_id, old_value, new_value, created_at)
SELECT * FROM (
    SELECT 2 AS admin_id, 'ORDER_STATUS_CHANGE' AS action_type, 'orders' AS target_table, 1 AS target_id, 'Confirmed' AS old_value, 'Processing' AS new_value, LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d1)) AS created_at
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 1, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d1))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 1, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d1))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 2, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d2))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 2, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d2))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 2, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d2))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 3, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d3))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 3, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d3))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 3, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d3))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 4, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d4))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 4, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d4))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 4, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d4))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 5, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d5))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 5, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d5))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 5, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d5))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 6, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d6))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 6, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d6))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 6, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d6))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 7, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d7))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 7, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d7))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 7, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d7))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 8, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d8))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 8, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d8))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 8, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d8))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 9, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d9))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 9, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d9))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 9, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d9))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 10, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d10))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 10, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d10))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 10, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d10))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 11, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d11))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 11, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d11))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 11, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d11))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 12, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d12))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 12, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d12))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 12, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d12))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 13, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d13))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 13, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d13))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 13, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d13))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 14, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d14))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 14, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d14))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 14, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d14))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 15, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d15))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 15, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d15))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 15, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d15))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 16, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d16))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 16, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d16))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 16, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d16))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 17, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d17))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 17, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d17))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 17, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d17))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 18, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d18))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 18, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d18))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 18, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d18))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 19, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d19))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 19, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d19))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 19, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d19))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 20, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d20))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 20, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d20))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 20, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d20))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 21, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d21))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 21, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d21))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 21, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d21))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 22, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d22))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 22, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d22))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 22, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d22))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 23, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d23))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 23, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d23))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 23, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d23))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 24, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d24))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 24, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d24))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 24, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d24))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 25, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d25))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 25, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d25))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 25, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d25))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 26, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d26))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 26, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d26))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 26, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d26))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 27, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d27))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 27, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d27))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 27, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d27))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 28, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d28))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 28, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d28))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 28, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d28))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 29, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d29))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 29, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d29))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 29, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d29))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 30, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d30))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 30, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d30))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 30, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d30))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 31, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d31))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 31, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d31))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 31, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d31))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 32, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d32))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 32, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d32))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 32, 'Shipped', 'Completed', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 180, @d32))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 43, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d43))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 44, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d44))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 45, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d45))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 46, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d46))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 47, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d47))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 48, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d48))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 49, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d49))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 50, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d50))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 51, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d51))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 52, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d52))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 53, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d53))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 53, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d53))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 54, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d54))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 54, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d54))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 55, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d55))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 55, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d55))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 56, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d56))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 56, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d56))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 57, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d57))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 57, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d57))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 58, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d58))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 58, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d58))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 59, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d59))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 59, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d59))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 60, 'Confirmed', 'Processing', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d60))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 60, 'Processing', 'Shipped', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 120, @d60))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 61, 'Confirmed', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d61))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 62, 'Confirmed', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d62))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 63, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d63))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 64, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d64))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 65, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d65))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 66, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d66))
    UNION ALL
    SELECT 2, 'ORDER_STATUS_CHANGE', 'orders', 67, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d67))
    UNION ALL
    SELECT 1, 'ORDER_STATUS_CHANGE', 'orders', 68, 'Pending Payment', 'Cancelled', LEAST(@qa_now, TIMESTAMPADD(MINUTE, 60, @d68))
    UNION ALL
    SELECT 1, 'PRODUCT_CREATE', 'products', 1, NULL, 'Pua Kumbu Heritage', @signup
    UNION ALL
    SELECT 1, 'PRODUCT_UPDATE', 'products', 3, 'Published', 'Unpublished', @m1
    UNION ALL
    SELECT 2, 'STOCK_CHANGE', 'products', 19, '5', '0', @m1
    UNION ALL
    SELECT 1, 'PRICE_CHANGE', 'products', 5, '248', '250', @m4
) AS fixture WHERE @qa_load = 1;

COMMIT;
SET @demo_hash = NULL;

-- Baseline checks. Revenue includes shipping, item sales exclude it.
SELECT COUNT(*) AS orders_loaded,
       SUM(CASE WHEN o.order_status = 'Completed' AND p.payment_status = 'Paid'
                THEN o.total_amount ELSE 0 END) AS completed_revenue
FROM orders o JOIN payments p ON p.order_id = o.order_id WHERE @qa_load = 1;
SELECT DATE_FORMAT(o.created_at, '%Y-%m') AS sales_month, COUNT(*) AS completed,
       SUM(o.total_amount) AS revenue
FROM orders o JOIN payments p ON p.order_id = o.order_id
WHERE @qa_load = 1 AND o.order_status = 'Completed' AND p.payment_status = 'Paid'
GROUP BY sales_month ORDER BY sales_month;
