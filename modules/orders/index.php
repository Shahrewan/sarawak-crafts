<?php
require_once __DIR__ . '/../auth/auth.php';
require_once __DIR__ . '/actions.php';

$user = auth_shopper('orders');
$uid = (int) $user['user_id'];
$pdo = auth_db();
header('Cache-Control: no-store');
$id = filter_var($_GET['id'] ?? 0, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$receipt = isset($_GET['receipt']);
if ((isset($_GET['id']) || $receipt) && !$id) {
    http_response_code(404);
    auth_shop_error(404, 'Order unavailable.');
}
if (auth_form_is_post()) {
    checkout_require_schema($pdo);
    $action = auth_post_string('action');
    try {
        customer_order_action($pdo, $uid, (int) $id, $action);
        auth_redirect('modules/orders/index.php?id=' . $id . ($action === 'pay' ? '&confirmed=1' : ''));
    } catch (DomainException $error) {
        $_SESSION['order_error'] = $error->getMessage();
    } catch (Throwable $error) {
        error_log('Order action failed: ' . $error->getCode());
        $_SESSION['order_error'] = 'Request could not be verified. Check the order status before trying again.';
    }
    auth_redirect('modules/orders/index.php?id=' . (int) $id);
}

$filter = in_array($_GET['status'] ?? '', ADMIN_ORDER_STATUSES, true) ? $_GET['status'] : '';
$counts = array_fill_keys(ADMIN_ORDER_STATUSES, 0);
$limit = 10;
try {
    // Count this user's orders by status to calculate the number of pages.
    $count = $pdo->prepare('SELECT order_status, COUNT(*) FROM orders WHERE user_id = ? GROUP BY order_status');
    $count->execute([$uid]);
    $counts = array_replace($counts, $count->fetchAll(PDO::FETCH_KEY_PAIR));
    $total = $filter ? $counts[$filter] : array_sum($counts);
    $pages = max(1, (int) ceil($total / $limit));
    $page = min($pages, max(1, (int) ($_GET['page'] ?? 1)));
    $offset = ($page - 1) * $limit;
    $condition = $id ? ' AND o.order_id = ?' : ($filter ? ' AND o.order_status = ?' : '');
    // Limit the results to the signed-in buyer even when an order ID is supplied.
    $query = $pdo->prepare("SELECT o.*, p.payment_status, p.payment_method, p.paid_at, p.transaction_ref
        FROM orders o LEFT JOIN payments p ON p.order_id = o.order_id WHERE o.user_id = ? $condition
        ORDER BY o.created_at DESC, o.order_id DESC LIMIT $limit OFFSET $offset");
    $query->execute($condition ? [$uid, $id ?: $filter] : [$uid]);
    $orders = $query->fetchAll();
    if ($id && (!$orders || ($receipt && $orders[0]['payment_status'] !== 'Paid'))) {
        http_response_code(404);
        auth_shop_error(404, 'Order or receipt unavailable.');
    }
    $items = $pdo->prepare('SELECT oi.*, p.product_name, p.image_path FROM order_items oi
        JOIN products p ON p.product_id = oi.product_id JOIN orders o ON o.order_id = oi.order_id
        WHERE o.user_id = ? AND o.order_id = ? ORDER BY oi.order_item_id');
    foreach ($orders as $key => $row) {
        $items->execute([$uid, $row['order_id']]);
        $orders[$key]['items'] = $items->fetchAll();
        $orders[$key]['inventory_state'] ??= null;
    }
} catch (PDOException $error) {
    error_log('Order lookup failed: ' . $error->getCode());
    http_response_code(503);
    auth_shop_error(503, 'Orders are temporarily unavailable. Please try again later.');
}

$confirmed = $id && !$receipt && isset($_GET['confirmed']) && $orders[0]['order_status'] === 'Confirmed'
    && $orders[0]['payment_status'] === 'Paid';
$page_title = $receipt ? 'SarawakMart receipt' : ($confirmed ? 'Order successfully placed' : ($id ? 'Order details' : 'My Orders'));
$module_css = 'orders.css';
$steps = ['Pending Payment' => 'Awaiting payment', 'Confirmed' => 'Order confirmed',
    'Processing' => 'Preparing your order', 'Shipped' => 'Shipped', 'Completed' => 'Order completed'];
$escape = static fn($value) => auth_escape((string) $value);
require __DIR__ . '/../../includes/header.php';
?>
<main class="container orders py-5">
    <a class="d-print-none" href="<?= $id ? 'index.php' : '../catalog/index.php' ?>"><?= $id ? 'View My Orders' : 'Continue shopping' ?></a>
    <h1 class="mt-3 mb-4 fw-bold"><?php if ($confirmed): ?><i class="bi bi-check-circle text-success"></i> <?php endif; ?><?= $escape($page_title) ?></h1>
    <?php if (!empty($_SESSION['order_error'])): ?>
        <p role="alert" class="alert alert-warning"><?= $escape($_SESSION['order_error']) ?></p>
        <?php unset($_SESSION['order_error']); ?>
    <?php endif; ?>
    <?php if (!$id): ?>
        <nav class="d-flex flex-wrap gap-2 mb-4" aria-label="Purchase history">
            <?php foreach (['' => array_sum($counts)] + $counts as $status => $number): ?>
                <a class="btn <?= $filter === $status ? 'btn-brand' : 'btn-outline-dark' ?>"
                   <?= $filter === $status ? 'aria-current="page"' : '' ?> href="?status=<?= rawurlencode($status) ?>">
                    <?= $escape($status === 'Pending Payment' ? 'To pay' : ($status ?: 'All orders')) ?> (<?= (int) $number ?>)
                </a>
            <?php endforeach; ?>
        </nav>
        <?php if (!$orders): ?>
            <p><?= !$filter ? 'Your purchase history is empty.' : ($filter === 'Pending Payment' ? 'No payments due.' : 'No orders match this status.') ?></p>
            <a class="btn btn-brand" href="../catalog/index.php">Browse products</a>
        <?php endif; ?>
    <?php endif; ?>
    <?php foreach ($orders as $order):
        $oid = (int) $order['order_id'];
        $status = $order['order_status'];
        $paid = $order['payment_status'] === 'Paid';
        $current = array_search($status, array_keys($steps), true);
    ?>
        <article class="bg-white border rounded-3 p-3 p-md-4 mb-4">
            <div class="d-flex flex-wrap justify-content-between gap-2">
                <h2 class="h5 fw-bold"><?= $escape($order['order_number']) ?></h2>
                <strong class="badge bg-brand align-self-start fs-6"><?= $escape($status) ?></strong>
            </div>
            <p><?= $escape($order['created_at']) ?> · Payment <?= $escape($order['payment_status'] ?? 'not recorded') ?></p>
            <?php if ($id && !$receipt): ?>
                <?php if ($current === false): ?>
                    <p class="alert alert-warning"><?= $status === 'Failed' ? 'Payment failed. Your cart was kept.' : 'Order cancelled.' ?></p>
                <?php else: ?>
                    <ol class="order-progress" aria-label="Order progress">
                        <?php foreach (array_values($steps) as $i => $label): ?>
                            <li class="<?= $i < $current ? 'done' : '' ?>" <?= $i === $current ? 'aria-current="step"' : '' ?>>
                                <?= $i < $current ? '✓ ' : '' ?><?= $escape($label) ?>
                            </li>
                        <?php endforeach; ?>
                    </ol>
                <?php endif; ?>
            <?php endif; ?>
            <?php if ($id): ?>
                <div class="row my-4">
                    <div class="col-md-6">
                        <h3 class="h6 fw-bold">Delivery</h3>
                        <address><?= $escape($order['shipping_recipient'] ?? $user['full_name']) ?> · <?= $escape($order['shipping_phone'] ?? '') ?><br>
                            <?= nl2br($escape($order['shipping_address'])) ?><br>
                            <?= $escape($order['shipping_carrier'] ?? '') ?> <?= $escape($order['tracking_number'] ?? '') ?></address>
                    </div>
                    <div class="col-md-6">
                        <h3 class="h6 fw-bold">Payment</h3>
                        <?= $escape($user['email']) ?><br><?= $escape($order['payment_method'] ?? 'Not recorded') ?><br>
                        Reference <?= $escape($order['transaction_ref'] ?? 'Not recorded') ?>
                        <?php if ($paid): ?><br>Paid on <?= $escape($order['paid_at'] ?? 'Date unavailable') ?><?php endif; ?>
                    </div>
                </div>
            <?php endif; ?>
            <?php foreach ($order['items'] as $line): ?>
                <div class="d-flex align-items-center gap-3 border-top py-3">
                    <?php if ($line['image_path']): ?><img class="rounded d-print-none" width="56" height="56" src="<?= $escape($base_url . 'assets/' . $line['image_path']) ?>" alt=""><?php endif; ?>
                    <div class="flex-grow-1"><?= $escape($line['product_name']) ?><br>
                        <small><?= (int) $line['quantity'] ?> × RM <?= $escape($line['unit_price']) ?></small></div>
                    <span>RM <?= $escape($line['line_total']) ?></span>
                </div>
            <?php endforeach; ?>
            <div class="text-end border-top pt-3">
                <?php if ($id): ?>Subtotal RM <?= $escape($order['subtotal_amount']) ?><br>Shipping RM <?= $escape($order['shipping_fee']) ?><br><?php endif; ?>
                <strong class="fs-5"><?= $paid ? 'Total paid' : 'Order total' ?> RM <?= $escape($order['total_amount']) ?></strong>
            </div>
            <div class="d-print-none mt-3 d-flex gap-2 flex-wrap justify-content-end">
                <?php if (!$id || $receipt): ?><a class="btn btn-outline-dark" href="?id=<?= $oid ?>">View order details</a><?php endif; ?>
                <?php if ($receipt): ?>
                    <button class="btn btn-brand" onclick="window.print()">Print receipt / Save as PDF</button>
                <?php elseif ($paid): ?>
                    <a class="btn btn-brand" href="?id=<?= $oid ?>&amp;receipt=1">View receipt</a>
                <?php else: ?>
                    <?php if (customer_can_cancel($order) || customer_can_pay($order)): ?>
                        <form method="post" action="?id=<?= $oid ?>" class="d-flex gap-2 flex-wrap">
                            <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                            <?php if (customer_can_cancel($order)): ?>
                                <details>
                                    <summary class="btn btn-outline-danger">Cancel order</summary>
                                    <p class="my-2">This cannot be undone.</p>
                                    <button class="btn btn-danger" name="action" value="cancel">Confirm cancellation</button>
                                </details>
                            <?php endif; ?>
                            <?php if (customer_can_pay($order)): ?>
                                <button class="btn btn-brand" name="action" value="pay"><?= $status === 'Failed' ? 'Retry payment' : 'Pay now' ?> (simulated)</button>
                            <?php endif; ?>
                        </form>
                    <?php endif; ?>
                <?php endif; ?>
            </div>
        </article>
    <?php endforeach; ?>
    <?php if ($id): ?>
        <a class="d-print-none" href="../catalog/index.php">Continue shopping</a>
    <?php else: ?>
        <?php if ($page > 1): ?><a class="btn btn-outline-dark" href="?status=<?= rawurlencode($filter) ?>&amp;page=<?= $page - 1 ?>">Previous</a><?php endif; ?>
        <?php if ($page < $pages): ?><a class="btn btn-outline-dark" href="?status=<?= rawurlencode($filter) ?>&amp;page=<?= $page + 1 ?>">Next</a><?php endif; ?>
    <?php endif; ?>
</main>
<?php require __DIR__ . '/../../includes/footer.php'; ?>
