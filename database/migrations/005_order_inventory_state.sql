-- Run on the selected SarawakMart database only after backing it up.
-- Preconditions: orders exists and inventory_state does not exist.
-- Test on a copy first. Existing orders retain NULL (unverified inventory).
-- Do not backfill without an authoritative deduction record.
-- Checkout must lock/update stock, create the order and its order
-- items, and set inventory_state to deducted in the same transaction.
-- If reverting the app, leave the column intact. Export state before any
-- database-level recovery so previously restored orders stay identifiable.
ALTER TABLE orders
    ADD COLUMN inventory_state ENUM('not_deducted', 'deducted', 'restored') NULL DEFAULT NULL;
