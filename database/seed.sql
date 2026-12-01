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