<?php

// Read saved quantities together with current product details.
function cart_member_items(PDO $pdo, int $user_id): array
{
    $stmt = $pdo->prepare("
        SELECT
            cart_items.cart_item_id,
            products.product_id,
            products.product_name,
            products.image_path,
            products.price,
            products.stock_quantity,
            products.is_available,
            cart_items.quantity
        FROM cart_items
        JOIN carts
            ON cart_items.cart_id = carts.cart_id
        JOIN products
            ON cart_items.product_id = products.product_id
        WHERE carts.user_id = ?
        ORDER BY cart_items.cart_item_id
    ");

    $stmt->execute([$user_id]);

    return $stmt->fetchAll();
}

function cart_guest_items(PDO $pdo, array $cart): array
{
    if (!$cart) {
        return [];
    }

    $placeholders = implode(', ', array_fill(0, count($cart), '?'));
    $statement = $pdo->prepare(
        "SELECT product_id AS cart_item_id, product_id, product_name, image_path,
                price, stock_quantity, is_available
         FROM products WHERE product_id IN ($placeholders) ORDER BY product_id"
    );
    $statement->execute(array_keys($cart));
    $items = $statement->fetchAll();
    foreach ($items as &$item) {
        $item['quantity'] = $cart[$item['product_id']];
    }
    return $items;
}
