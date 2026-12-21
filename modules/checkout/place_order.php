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

// Format whole sen as a decimal amount, for example 2800 becomes 28.00.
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

// Build a fingerprint of the items and prices the shopper reviewed.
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

function checkout_place_order(PDO $pdo, int $user_id, array $delivery, string $carrier_key, string $payment_key, array $reviewed_items, string $review, string $outcome): int
{
    if (!in_array($outcome, ['pay', 'fail', 'later'], true)) {
        throw new DomainException('Choose a payment action.');
    }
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
    // Keep the order, payment and stock changes in one transaction.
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
        // Stop if the cart no longer matches the review page.
        if (!$items || !hash_equals($review, checkout_review($items))) {
            throw new DomainException('Your cart or prices changed. Review the updated checkout before placing your order.');
        }
        if ($total + $carrier['fee'] > 9999999999) {
            throw new DomainException('The order total exceeds the supported limit. Reduce your cart quantities.');
        }

        // Product and cart locks serialize independent session submissions.
        $existing = $pdo->prepare("SELECT o.order_id, p.transaction_ref FROM orders o
            JOIN payments p ON p.order_id = o.order_id WHERE o.user_id = ?
            AND o.order_status IN ('Pending Payment','Failed') AND p.transaction_ref LIKE 'OPEN-%'");
        $existing->execute([$user_id]);
        foreach ($existing->fetchAll() as $open) {
            if (hash_equals($open['transaction_ref'], deferred_reference((int) $open['order_id'], $items))) {
                throw new DomainException('This cart already has an unpaid order. Open My Orders to pay or cancel it.');
            }
        }
        $number = 'SC-' . strtoupper(bin2hex(random_bytes(12)));
        // Save a copy of the delivery details so later profile edits do not change this order.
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
        // Save unpaid attempts without taking units out of stock.
        if ($outcome !== 'pay') {
            // Bind a deferred attempt to the original cart rows without storing a second cart.
            $reference = deferred_reference($order_id, $items);
            $pdo->prepare('INSERT INTO payments (order_id, payment_method, payment_status, transaction_ref)
                VALUES (?, ?, ?, ?)')->execute([$order_id, $payment, $outcome === 'fail' ? 'Failed' : 'Pending', $reference]);
            if ($outcome === 'fail') {
                $pdo->prepare("UPDATE orders SET order_status = 'Failed' WHERE order_id = ?")->execute([$order_id]);
            }
            $pdo->commit();
            return $order_id;
        }
        // Deduct stock only after the simulated payment succeeds.
        $deduct = $pdo->prepare('UPDATE products SET stock_quantity = stock_quantity - ? WHERE product_id = ?');
        foreach ($product_ids as $id) {
            $deduct->execute([$quantities[$id], $id]);
        }
        $pdo->prepare("INSERT INTO payments (order_id, payment_method, payment_status, transaction_ref, paid_at)
            VALUES (?, ?, 'Paid', ?, CURRENT_TIMESTAMP)")
            ->execute([$order_id, $payment, 'DUMMY-' . $number]);
        $pdo->prepare("UPDATE orders SET order_status = 'Confirmed', inventory_state = 'deducted' WHERE order_id = ?")
            ->execute([$order_id]);
        // Save the confirmation for the buyer before clearing the cart and committing.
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

// Link an unpaid order to its cart so a repeat submission can be detected.
function deferred_reference(int $order_id, array $items): string
{
    return 'OPEN-' . $order_id . '-' . checkout_review($items);
}

function checkout_require_schema(PDO $pdo): void
{
    try {
        $pdo->query('SELECT inventory_state, shipping_recipient, shipping_phone, shipping_carrier FROM orders LIMIT 0');
    } catch (PDOException $error) {
        error_log('Checkout schema check failed (review migrations 005 and 006): ' . $error->getCode());
        http_response_code(503);
        auth_shop_error(503, 'Checkout is temporarily unavailable. Your cart is saved. Please contact the store.');
    }
}

function order_notify(PDO $pdo, int $id, string $event): void
{
    // Opt-in only. Never roll back an order because mail is unavailable.
    $from = getenv('SARAWAKMART_MAIL_FROM');
    if (!$from || !auth_valid_email($from)) {
        return;
    }
    try {
        $query = $pdo->prepare('SELECT u.email, o.order_number, o.total_amount FROM orders o
            JOIN users u ON u.user_id = o.user_id WHERE o.order_id = ?');
        $query->execute([$id]);
        $row = $query->fetch();
        if (!$row || !auth_valid_email($row['email']) || !@mail($row['email'], 'SarawakMart order update',
            $event . PHP_EOL . $row['order_number'] . PHP_EOL . 'Order total RM ' . $row['total_amount']
            . PHP_EOL . 'Sign in to My Orders for details.', 'From: ' . $from)) {
            error_log('Order notification unavailable for order ' . $id);
        }
    } catch (Throwable $error) {
        error_log('Order notification failed for order ' . $id);
    }
}
