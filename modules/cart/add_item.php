<?php

function cart_add_item(PDO $pdo, int $user_id, int $product_id, int $quantity): string
{
    if ($quantity < 1 || $product_id < 1) {
        return 'Choose a valid product and quantity.';
    }
    try {
        // Save the cart and its item changes as one transaction.
        $pdo->beginTransaction();
        $query = $pdo->prepare('SELECT price, stock_quantity, is_available FROM products WHERE product_id = ? FOR UPDATE');
        $query->execute([$product_id]);
        $product = $query->fetch();
        if (!$product || (float) $product['price'] <= 0 || !(int) $product['is_available']) {
            $pdo->rollBack();
            return 'This product is no longer available.';
        }

        $pdo->prepare('INSERT INTO carts (user_id) VALUES (?) ON DUPLICATE KEY UPDATE cart_id = LAST_INSERT_ID(cart_id)')
            ->execute([$user_id]);
        $cart_id = (int) $pdo->lastInsertId();
        $query = $pdo->prepare('SELECT cart_item_id, quantity FROM cart_items WHERE cart_id = ? AND product_id = ? ORDER BY cart_item_id FOR UPDATE');
        $query->execute([$cart_id, $product_id]);
        $items = $query->fetchAll();
        // Include units already in the cart when checking available stock.
        $in_cart = array_sum(array_column($items, 'quantity'));
        if ($quantity > (int) $product['stock_quantity'] - $in_cart) {
            $pdo->rollBack();
            return 'Cannot add more than available stock.';
        }

        if ($items) {
            $pdo->prepare('UPDATE cart_items SET quantity = quantity + ? WHERE cart_item_id = ?')
                ->execute([$quantity, $items[0]['cart_item_id']]);
        } else {
            $pdo->prepare('INSERT INTO cart_items (cart_id, product_id, quantity) VALUES (?, ?, ?)')
                ->execute([$cart_id, $product_id, $quantity]);
        }
        $pdo->commit();
        return 'Item added successfully!';
    } catch (PDOException $error) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        error_log('Cart add failed: ' . $error->getCode());
        return 'Unable to add the item. Please try again.';
    }
}
