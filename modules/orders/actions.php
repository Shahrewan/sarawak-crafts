<?php

require_once __DIR__ . '/../checkout/place_order.php';
require_once __DIR__ . '/../admin_dashboard/includes/order_workflow.php';

// Check whether the customer can still pay for this order.
function customer_can_pay(array $order): bool
{
    return $order['inventory_state'] === 'not_deducted'
        && str_starts_with($order['transaction_ref'] ?? '', 'OPEN-')
        && in_array([$order['order_status'], $order['payment_status']], [
            ['Pending Payment', 'Pending'], ['Failed', 'Failed'],
        ], true);
}

function customer_can_cancel(array $order): bool
{
    return in_array($order['order_status'], ['Pending Payment', 'Confirmed', 'Failed'], true)
        && in_array($order['payment_status'], [null, 'Failed', 'Pending'], true)
        && in_array($order['inventory_state'], ['not_deducted', 'deducted'], true);
}

// Check ownership and order status before applying the requested change.
function customer_order_action(PDO $pdo, int $uid, int $id, string $action): void
{
    $pdo->beginTransaction();
    try {
        $query = $pdo->prepare('SELECT o.*, p.payment_status, p.transaction_ref, p.payment_method
            FROM orders o LEFT JOIN payments p ON p.order_id = o.order_id
            WHERE o.user_id = ? AND o.order_id = ? FOR UPDATE');
        $query->execute([$uid, $id]);
        $order = $query->fetch();
        if (!$order) {
            throw new DomainException('Order unavailable.');
        }
        if ($action === 'cancel' && customer_can_cancel($order)) {
            if ($order['inventory_state'] === 'deducted') {
                admin_restore_order_stock($pdo, null, $id);
                $pdo->prepare("UPDATE orders SET inventory_state = 'restored' WHERE order_id = ?")->execute([$id]);
            }
            $pdo->prepare("UPDATE orders SET order_status = 'Cancelled' WHERE order_id = ?")->execute([$id]);
            $pdo->prepare("UPDATE payments SET payment_status = 'Failed' WHERE order_id = ? AND payment_status = 'Pending'")
                ->execute([$id]);
            notification_record($pdo, $uid, $id, 'Cancelled');
            $event = 'Order cancelled';
        } elseif ($action === 'pay' && customer_can_pay($order)) {
            checkout_retry($pdo, $order);
            notification_record($pdo, $uid, $id, 'Confirmed');
            $event = 'Payment received and order confirmed';
        } else {
            throw new DomainException('This action is no longer available.');
        }
        $pdo->commit();
    } catch (Throwable $error) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $error;
    }
    order_notify($pdo, $id, $event);
}

// The caller holds the order and payment locks. Only the original rows may be purchased.
// Retry payment on the existing order without creating a second order.
function checkout_retry(PDO $pdo, array $order): void
{
    $id = (int) $order['order_id'];
    $lines = $pdo->prepare('SELECT * FROM order_items WHERE order_id = ? ORDER BY order_item_id FOR UPDATE');
    $lines->execute([$id]);
    $items = $lines->fetchAll();
    $ids = array_unique(array_column($items, 'product_id'));
    sort($ids, SORT_NUMERIC);
    $lookup = $pdo->prepare('SELECT price, stock_quantity, is_available FROM products WHERE product_id = ? FOR UPDATE');
    $products = [];
    foreach ($ids as $pid) {
        $lookup->execute([$pid]);
        $products[$pid] = $lookup->fetch();
    }
    $cart = $pdo->prepare('SELECT ci.cart_item_id, ci.product_id, ci.quantity FROM carts c
        JOIN cart_items ci ON ci.cart_id = c.cart_id WHERE c.user_id = ? ORDER BY ci.cart_item_id FOR UPDATE');
    $cart->execute([$order['user_id']]);
    $rows = [];
    foreach ($cart as $row) {
        if (isset($products[$row['product_id']])) {
            $row['price'] = $products[$row['product_id']]['price'] ?? '';
            $rows[] = $row;
        }
    }
    if (!$items || count($rows) !== count($items)
        || !hash_equals($order['transaction_ref'], deferred_reference($id, $rows))) {
        throw new DomainException('Your cart or prices changed. Cancel this order and review your cart again.');
    }
    $subtotal = 0;
    foreach ($items as $index => $line) {
        $pid = $line['product_id'];
        $qty = (int) $line['quantity'];
        $product = $products[$pid];
        $amount = (int) str_replace('.', '', $line['unit_price']) * $qty;
        if (!$product || !$product['is_available'] || $qty < 1 || $product['stock_quantity'] < $qty
            || $pid != $rows[$index]['product_id'] || $qty != $rows[$index]['quantity']
            || $product['price'] !== $line['unit_price'] || $amount <= 0 || checkout_amount($amount) !== $line['line_total']) {
            throw new DomainException('Stock or order details changed. Please review your cart.');
        }
        $products[$pid]['stock_quantity'] -= $qty;
        $subtotal += $amount;
    }
    $fees = array_column(CHECKOUT_CARRIERS, 'fee', 'name');
    $fee = $fees[$order['shipping_carrier']] ?? null;
    if ($fee === null || checkout_amount($fee) !== $order['shipping_fee']
        || checkout_amount($subtotal) !== $order['subtotal_amount']
        || checkout_amount($subtotal + $fee) !== $order['total_amount']
        || !in_array($order['payment_method'], CHECKOUT_PAYMENTS, true)) {
        throw new DomainException('Order totals could not be verified.');
    }
    $update = $pdo->prepare('UPDATE products SET stock_quantity = ? WHERE product_id = ?');
    foreach ($products as $pid => $product) {
        $update->execute([$product['stock_quantity'], $pid]);
    }
    $remove = $pdo->prepare('DELETE FROM cart_items WHERE cart_item_id = ?');
    foreach ($rows as $row) {
        $remove->execute([$row['cart_item_id']]);
    }
    $pdo->prepare("UPDATE payments SET payment_status = 'Paid', paid_at = CURRENT_TIMESTAMP,
        transaction_ref = ? WHERE order_id = ?")->execute(['DUMMY-' . $order['order_number'], $id]);
    $pdo->prepare("UPDATE orders SET order_status = 'Confirmed', inventory_state = 'deducted' WHERE order_id = ?")
        ->execute([$id]);
}
