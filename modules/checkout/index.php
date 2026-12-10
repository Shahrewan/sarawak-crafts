<?php

require_once __DIR__ . '/../auth/auth.php';
require_once __DIR__ . '/../cart/items.php';
require_once __DIR__ . '/../auth/profile_validation.php';
require_once __DIR__ . '/place_order.php';

$user = auth_current_user();
if ($user === null) {
    auth_redirect('modules/auth/login.php?next=checkout');
}
if ($user['role'] !== 'member') {
    http_response_code(403);
    exit('Checkout is available to members only.');
}

$pdo = auth_db();
$user_id = (int) $user['user_id'];
$is_post = auth_form_is_post();
$order = null;
if (!$is_post && isset($_GET['order'])) {
    $order_id = filter_var($_GET['order'], FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    $find_order = $pdo->prepare(
        'SELECT order_number, order_status, total_amount FROM orders WHERE order_id = ? AND user_id = ?'
    );
    $find_order->execute([$order_id ?: 0, $user_id]);
    $order = $find_order->fetch();
    if (!$order) {
        http_response_code(404);
        exit('Order not found.');
    }
}

$items = $order ? [] : cart_member_items($pdo, $user_id);
$address = implode("\n", [$user['address_line'], $user['postcode'] . ' ' . $user['city'], $user['state']]);
$valid_address = preg_match('/^.{10,200}$/usD', trim($user['address_line']))
    && preg_match('/^[0-9]{5}$/D', $user['postcode'])
    && trim($user['city']) !== ''
    && in_array($user['state'], AUTH_STATES, true);
$review = checkout_review($items, $address);
if ($is_post) {
    try {
        if (!$valid_address) {
            throw new DomainException('Update your delivery address before placing an order.');
        }
        if (!hash_equals($review, auth_post_string('review'))) {
            throw new DomainException('Your cart, prices or delivery address changed. Review the updated checkout before placing your order.');
        }
        $order_id = checkout_place_order($pdo, $user_id, $address, $items, $review);
        auth_redirect('modules/checkout/index.php?order=' . $order_id);
    } catch (DomainException $error) {
        $_SESSION['cart_message'] = $error->getMessage();
    } catch (PDOException $error) {
        error_log('Checkout failed: ' . $error->getCode());
        $_SESSION['cart_message'] = 'We could not place your order. Please try again.';
    }
    auth_redirect('modules/checkout/index.php');
}

$total = 0;
$quantities = [];
foreach ($items as $item) {
    $id = $item['product_id'];
    $quantities[$id] = ($quantities[$id] ?? 0) + (int) $item['quantity'];
    $total += (float) $item['price'] * (int) $item['quantity'];
}
$can_order = (bool) $valid_address;
foreach ($items as $item) {
    if (!(int) $item['is_available'] || (int) $item['quantity'] < 1
        || $quantities[$item['product_id']] > (int) $item['stock_quantity']) {
        $can_order = false;
    }
}

$notice = $_SESSION['cart_message'] ?? '';
unset($_SESSION['cart_message']);
$page_title = 'Checkout';
require __DIR__ . '/../../includes/header.php';
?>

<main class="container my-5">
    <h1>Checkout</h1>
    <?php if ($notice !== ''): ?>
        <p class="alert alert-info" role="status"><?= auth_escape($notice) ?></p>
    <?php endif; ?>
    <?php if ($order): ?>
        <h2 class="h4">Order placed</h2>
        <dl>
            <dt>Order number</dt>
            <dd><?= auth_escape($order['order_number']) ?></dd>
            <dt>Status</dt>
            <dd><?= auth_escape($order['order_status']) ?></dd>
            <dt>Order total</dt>
            <dd>RM <?= number_format((float) $order['total_amount'], 2) ?></dd>
        </dl>
        <a class="btn btn-brand" href="../catalog/index.php">Continue shopping</a>
    <?php elseif (!$items): ?>
        <p>Your cart is empty.</p>
        <a class="btn btn-brand" href="../catalog/index.php">Browse products</a>
    <?php else: ?>
        <h2 class="h4">Order summary</h2>
        <div class="table-responsive">
            <table class="table align-middle">
                <thead>
                    <tr>
                        <th scope="col">Product</th>
                        <th scope="col">Unit price</th>
                        <th scope="col">Quantity</th>
                        <th scope="col">Subtotal</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($items as $item): ?>
                        <tr>
                            <th scope="row">
                                <?= auth_escape($item['product_name']) ?>
                                <?php if (!(int) $item['is_available'] || $quantities[$item['product_id']] > (int) $item['stock_quantity']): ?>
                                    <small class="d-block text-danger">Review availability in your cart.</small>
                                <?php endif; ?>
                            </th>
                            <td>RM <?= number_format((float) $item['price'], 2) ?></td>
                            <td><?= (int) $item['quantity'] ?></td>
                            <td>RM <?= number_format((float) $item['price'] * (int) $item['quantity'], 2) ?></td>
                        </tr>
                    <?php endforeach; ?>
                </tbody>
                <tfoot>
                    <tr><th colspan="3" scope="row">Estimated total</th><td>RM <?= number_format($total, 2) ?></td></tr>
                </tfoot>
            </table>
        </div>
        <h2 class="h4">Delivery address</h2>
        <?php if ($valid_address): ?>
            <p><?= nl2br(auth_escape($address)) ?></p>
        <?php else: ?>
            <p class="text-danger"><a href="../auth/profile.php">Update your delivery address</a> to place an order.</p>
        <?php endif; ?>
        <p>Payment method: Dummy payment. No real charge will be made.</p>
        <form method="post" action="index.php" class="d-flex gap-2 flex-wrap">
            <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
            <input type="hidden" name="review" value="<?= auth_escape($review) ?>">
            <button type="submit" class="btn btn-brand" <?= $can_order ? '' : 'disabled' ?>>Place order</button>
            <a class="btn btn-outline-secondary" href="../cart/index.php">Back to cart</a>
        </form>
    <?php endif; ?>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
