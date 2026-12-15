ALTER TABLE orders
    ADD COLUMN shipping_recipient VARCHAR(100) NULL,
    ADD COLUMN shipping_phone VARCHAR(15) NULL,
    ADD COLUMN shipping_carrier VARCHAR(50) NULL;
