INSERT INTO categories
(category_name, description)
VALUES
('Pua Kumbu', 'Traditional Iban woven textiles'),
('Beadwork', 'Handmade Sarawak bead crafts'),
('Wood Carvings', 'Traditional carved craft products'),
('Pottery', 'Sarawak pottery and ceramic products');

INSERT INTO users
(
full_name,
email,
contact_number,
address_line,
postcode,
city,
state,
password_hash,
role
)
VALUES
(
'System Admin',
'admin@sarawakcrafts.com',
'0123456789',
'Admin Office',
'93000',
'Kuching',
'Sarawak',
'$2y$10$examplehashedpassword',
'admin'
);

INSERT INTO users
(
full_name,
email,
contact_number,
address_line,
postcode,
city,
state,
password_hash,
role
)
VALUES
(
'Test Member',
'member@gmail.com',
'0131111111',
'Member Address',
'97000',
'Bintulu',
'Sarawak',
'$2y$10$examplehashedpassword',
'member'
);

INSERT INTO products (category_id, product_name, description, price, stock_quantity, image_path, is_available)
VALUES
((SELECT category_id FROM categories WHERE category_name = 'Pua Kumbu'), 'Traditional Pua Kumbu', 'Handwoven Iban ceremonial textile with intricate natural-dye motifs.', 120.00, 15, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pua Kumbu'), 'Pua Kumbu Table Runner', 'Woven Sarawak textile table runner crafted by local artisans in Kapit.', 85.00, 10, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pua Kumbu'), 'Mini Pua Kumbu Wall Hanging', 'Compact framed Pua Kumbu piece ideal for home or office decor.', 65.00, 8, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pua Kumbu'), 'Pua Kumbu Cushion Cover', 'Durable cotton cushion cover featuring authentic Iban geometric patterns.', 55.00, 20, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pua Kumbu'), 'Pua Kumbu Tote Bag', 'Everyday canvas tote accented with handwoven Sarawak textile panels.', 70.00, 0, '', 1),

((SELECT category_id FROM categories WHERE category_name = 'Beadwork'), 'Handmade Beaded Necklace', 'Vibrant Orang Ulu style glass bead necklace handcrafted in Kuching.', 45.00, 25, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Beadwork'), 'Bidayuh Beaded Bracelet', 'Intricate woven seed-bead wristwear in traditional red, black, and yellow.', 28.00, 30, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Beadwork'), 'Sarawak Beaded Earrings', 'Lightweight drop earrings featuring delicate tribal bead patterns.', 32.00, 18, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Beadwork'), 'Beaded Keychain Charm', 'Hand-stitched beadwork keychain inspired by Sarawak rainforest motifs.', 18.00, 40, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Beadwork'), 'Ceremonial Beaded Headband', 'Traditional handcrafted beaded headband for cultural events.', 95.00, 6, '', 1),

((SELECT category_id FROM categories WHERE category_name = 'Wood Carvings'), 'Hornbill Wood Carving', 'Hand-carved Rhinoceros Hornbill sculpture made from Sarawak hardwood.', 85.00, 12, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Wood Carvings'), 'Tribal Mask Wall Decor', 'Traditional carved wooden mask representing Sarawak heritage artistry.', 150.00, 5, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Wood Carvings'), 'Carved Belian Wood Coaster Set', 'Set of four engraved ironwood coasters with native floral motifs.', 48.00, 22, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Wood Carvings'), 'Miniature Sape Display', 'Decorative hand-carved miniature Sarawak Sape lute with stand.', 110.00, 9, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Wood Carvings'), 'Engraved Wooden Jewelry Box', 'Handcrafted trinket box with carved Sarawak tribal patterns.', 75.00, 14, '', 1),

((SELECT category_id FROM categories WHERE category_name = 'Pottery'), 'Traditional Ceramic Vase', 'Hand-molded Sarawak clay vase with classic ethnic engravings.', 65.00, 16, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pottery'), 'Sarawak Motif Coffee Mug', 'Glazed stoneware mug etched with traditional Borneo geometric designs.', 35.00, 28, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pottery'), 'Handcrafted Clay Teapot', 'Artisanal ceramic teapot finished with natural earth-tone glaze.', 92.00, 7, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pottery'), 'Decorative Ethnic Plate', 'Display-ready ceramic plate painted with Sarawak cultural motifs.', 58.00, 11, '', 1),
((SELECT category_id FROM categories WHERE category_name = 'Pottery'), 'Terracotta Incense Holder', 'Minimalist hand-shaped clay incense burner crafted in Kuching.', 24.00, 35, '', 1);