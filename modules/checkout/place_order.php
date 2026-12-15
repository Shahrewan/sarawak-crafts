<?php

require_once __DIR__ . '/../notifications/data.php';

const CHECKOUT_CARRIERS = [
    'poslaju' => ['name' => 'Pos Laju', 'fee' => 800],
    'jnt' => ['name' => 'J&T Express', 'fee' => 1000],
    'dhl' => ['name' => 'DHL eCommerce', 'fee' => 1500],
];

const CHECKOUT_PAYMENTS = [
    'bank' => 'Online banking (simulated)',
    'card' => 'Credit or debit card (simulated)',
    'wallet' => 'E-wallet (simulated)',
];

function checkout_amount(int $cents): string
{
    return intdiv($cents, 100) . '.' . str_pad((string) ($cents % 100), 2, '0', STR_PAD_LEFT);
}

function checkout_subtotal(array $items): int
{
    $subtotal = 0;
    foreach ($items as $item) {
        $subtotal += (int) str_replace('.', '', $item['price']) * (int) $item['quantity'];
    }
    return $subtotal;
}

function checkout_review(array $items): string
{
    $lines = array_map(
        static fn(array $item): array => [
            (int) $item['cart_item_id'],
            (int) $item['product_id'],
            (int) $item['quantity'],
            (string) $item['price'],
        ],
        $items
    );
    return hash('sha256', serialize([$lines, CHECKOUT_CARRIERS, CHECKOUT_PAYMENTS]));
}

function checkout_place_order(PDO $pdo, int $user_id, array $delivery, string $carrier_key, string $payment_key, array $reviewed_items, string $review): int
{
    $carrier = CHECKOUT_CARRIERS[$carrier_key] ?? null;
    $payment = CHECKOUT_PAYMENTS[$payment_key] ?? null;
    if ($carrier === null || $payment === null) {
        throw new DomainException('Choose an available delivery carrier and payment method.');
    }
    if (!$reviewed_items) {
        throw new DomainException('Your cart is empty.');
    }

    $product_ids = array_unique(array_column($reviewed_items, 'product_id'));
    sort($product_ids, SORT_NUMERIC);
    $pdo->beginTransaction();
    try {
        // Match the product-before-cart locking order used by add and guest recovery.
        $find_product = $pdo->prepare(
            'SELECT price, stock_quantity, is_available FROM products WHERE product_id = ? FOR UPDATE'
        );
        $products = [];
        foreach ($product_ids as $id) {
            $find_product->execute([$id]);
            $products[$id] = $find_product->fetch();
        }

        $find_cart = $pdo->prepare('SELECT cart_id FROM carts WHERE user_id = ? FOR UPDATE');
        $find_cart->execute([$user_id]);
        $cart_id = $find_cart->fetchColumn();
        if (!$cart_id) {
            throw new DomainException('Your cart is empty.');
        }

        $find_items = $pdo->prepare(
            'SELECT cart_item_id, product_id, quantity FROM cart_items WHERE cart_id = ?
             ORDER BY cart_item_id FOR UPDATE'
        );
        $find_items->execute([$cart_id]);
        $items = $find_items->fetchAll();
        $total = 0;
        $quantities = [];
        foreach ($items as &$item) {
            $id = $item['product_id'];
            $product = $products[$id] ?? false;
            $quantity = (int) $item['quantity'];
            if (!$product || !(int) $product['is_available'] || $quantity < 1) {
                throw new DomainException('Some items can no longer be ordered. Review your cart.');
            }
            $quantities[$id] = ($quantities[$id] ?? 0) + $quantity;
            if ($quantities[$id] > (int) $product['stock_quantity']) {
                throw new DomainException('Available stock has changed. Review your cart quantities.');
            }
            $item['price'] = $product['price'];
            $price = (int) str_replace('.', '', $product['price']);
            if ($price <= 0) {
                throw new DomainException('An item has an invalid price. Review your cart.');
            }
            $item['line_total'] = $price * $quantity;
            $total += $item['line_total'];
        }
        unset($item);
        if (!$items || !hash_equals($review, checkout_review($items))) {
            throw new DomainException('Your cart or prices changed. Review the updated checkout before placing your order.');
        }
        if ($total + $carrier['fee'] > 9999999999) {
            throw new DomainException('The order total exceeds the supported limit. Reduce your cart quantities.');
        }

        $number = 'SC-' . strtoupper(bin2hex(random_bytes(12)));
        $address = implode("\n", [$delivery['address_line'], $delivery['postcode'] . ' ' . $delivery['city'], $delivery['state']]);
        $pdo->prepare("INSERT INTO orders
            (order_number, user_id, subtotal_amount, shipping_fee, total_amount, order_status,
             shipping_address, shipping_recipient, shipping_phone, shipping_carrier, inventory_state)
            VALUES (?, ?, ?, ?, ?, 'Pending Payment', ?, ?, ?, ?, 'not_deducted')")
            ->execute([
                $number, $user_id, checkout_amount($total), checkout_amount($carrier['fee']),
                checkout_amount($total + $carrier['fee']), $address, $delivery['full_name'],
                $delivery['contact_number'], $carrier['name'],
            ]);
        $order_id = (int) $pdo->lastInsertId();

        $insert_item = $pdo->prepare(
            'INSERT INTO order_items (order_id, product_id, unit_price, quantity, line_total) VALUES (?, ?, ?, ?, ?)'
        );
        foreach ($items as $item) {
            $insert_item->execute([
                $order_id, $item['product_id'], $item['price'], $item['quantity'], checkout_amount($item['line_total']),
            ]);
        }
        $deduct = $pdo->prepare('UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ?');
        foreach ($product_ids as $id) {
            $deduct->execute([$quantities[$id], $id]);
        }
        $pdo->prepare("INSERT INTO payments (order_id, payment_method, payment_status, transaction_ref, paid_at)
            VALUES (?, ?, 'Paid', ?, CURRENT_TIMESTAMP)")
            ->execute([$order_id, $payment, 'DUMMY-' . $number]);
        $pdo->prepare("UPDATE orders SET order_status = 'Confirmed', inventory_state = 'deducted' WHERE order_id = ?")
            ->execute([$order_id]);
        notification_record($pdo, $user_id, $order_id, 'Confirmed');
        $pdo->prepare('DELETE FROM cart_items WHERE cart_id = ?')->execute([$cart_id]);
        $pdo->commit();
        return $order_id;
    } catch (Throwable $error) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $error;
    }
}
