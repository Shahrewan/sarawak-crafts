<?php

require_once __DIR__ . '/../auth/auth.php';
require_once __DIR__ . '/../auth/profile_validation.php';
require_once __DIR__ . '/../cart/items.php';
require_once __DIR__ . '/place_order.php';

$user = auth_current_user();
if ($user === null) {
    auth_redirect('modules/auth/login.php?next=checkout');
}
if ($user['role'] !== 'member') {
    http_response_code(403);
    exit('Checkout is available to members only.');
}

$is_post = auth_form_is_post();
$pdo = auth_db();
$user_id = (int) $user['user_id'];
$order = null;
if (!$is_post && isset($_GET['order'])) {
    $order_id = filter_var($_GET['order'], FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    $find_order = $pdo->prepare(
        'SELECT o.order_number, o.order_status, o.subtotal_amount, o.shipping_fee, o.total_amount,
                o.shipping_recipient, o.shipping_phone, o.shipping_address, o.shipping_carrier, p.payment_method
         FROM orders o LEFT JOIN payments p ON p.order_id = o.order_id
         WHERE o.order_id = ? AND o.user_id = ?'
    );
    $find_order->execute([$order_id ?: 0, $user_id]);
    $order = $find_order->fetch();
    if (!$order) {
        http_response_code(404);
        exit('Order not found.');
    }
}

$items = $order ? [] : cart_member_items($pdo, $user_id);
$review = checkout_review($items);
$fields = ['full_name', 'contact_number', 'address_line', 'postcode', 'city', 'state'];
$delivery = array_intersect_key($user, array_flip($fields));
$carrier_key = array_key_first(CHECKOUT_CARRIERS);
$payment_key = array_key_first(CHECKOUT_PAYMENTS);
$errors = [];

if ($is_post) {
    foreach ($fields as $field) {
        $delivery[$field] = trim(auth_post_string($field));
    }
    $carrier_key = auth_post_string('carrier');
    $payment_key = auth_post_string('payment');
    $errors = auth_validate_profile($delivery + ['email' => $user['email']]);
    if (!isset(CHECKOUT_CARRIERS[$carrier_key], CHECKOUT_PAYMENTS[$payment_key])) {
        $errors[] = 'Choose an available delivery carrier and payment method.';
    }
    if (!hash_equals($review, auth_post_string('review'))) {
        $errors[] = 'Your cart or prices changed. Review the updated checkout before placing your order.';
    }

    if (!$errors) {
        try {
            $order_id = checkout_place_order($pdo, $user_id, $delivery, $carrier_key, $payment_key, $items, $review);
            auth_redirect('modules/checkout/index.php?order=' . $order_id);
        } catch (DomainException $error) {
            $errors[] = $error->getMessage();
            $items = cart_member_items($pdo, $user_id);
            $review = checkout_review($items);
        } catch (PDOException $error) {
            error_log('Checkout failed: ' . $error->getCode());
            $errors[] = 'We could not place your order. Please try again.';
        }
    }
    http_response_code(422);
}

$subtotal = 0;
$quantities = [];
foreach ($items as $item) {
    $id = $item['product_id'];
    $quantities[$id] = ($quantities[$id] ?? 0) + (int) $item['quantity'];
    $subtotal += (int) str_replace('.', '', $item['price']) * (int) $item['quantity'];
}
$can_order = true;
foreach ($items as $item) {
    if (!(int) $item['is_available'] || (int) $item['quantity'] < 1
        || $quantities[$item['product_id']] > (int) $item['stock_quantity']) {
        $can_order = false;
    }
}
$shipping = CHECKOUT_CARRIERS[$carrier_key]['fee'] ?? 0;
$notice = $_SESSION['cart_message'] ?? '';
unset($_SESSION['cart_message']);
$page_title = 'Checkout';
require __DIR__ . '/../../includes/header.php';
?>

<main class="container my-5">
    <h1 class="mb-4">Checkout</h1>
    <?php if ($notice !== ''): ?>
        <p class="alert alert-info" role="status"><?= auth_escape($notice) ?></p>
    <?php endif; ?>
    <?php if ($errors): ?>
        <div class="alert alert-danger" role="alert">
            <ul class="mb-0">
                <?php foreach ($errors as $error): ?>
                    <li><?= auth_escape($error) ?></li>
                <?php endforeach; ?>
            </ul>
        </div>
    <?php endif; ?>

    <?php if ($order): ?>
        <section class="card">
            <div class="card-body p-4">
                <h2 class="h4">Order placed</h2>
                <dl>
                    <dt>Order number</dt>
                    <dd><?= auth_escape($order['order_number']) ?></dd>
                    <dt>Status</dt>
                    <dd><?= auth_escape($order['order_status']) ?></dd>
                    <dt>Deliver to</dt>
                    <dd>
                        <?= auth_escape($order['shipping_recipient'] ?? '') ?><br>
                        <?= auth_escape($order['shipping_phone'] ?? '') ?><br>
                        <?= nl2br(auth_escape($order['shipping_address'])) ?>
                    </dd>
                    <dt>Delivery carrier</dt>
                    <dd><?= auth_escape($order['shipping_carrier'] ?? 'Not recorded') ?></dd>
                    <dt>Payment method</dt>
                    <dd><?= auth_escape($order['payment_method'] ?? 'Not recorded') ?></dd>
                    <dt>Shipping fee</dt>
                    <dd>RM <?= number_format((float) $order['shipping_fee'], 2) ?></dd>
                    <dt>Order total</dt>
                    <dd>RM <?= number_format((float) $order['total_amount'], 2) ?></dd>
                </dl>
                <a class="btn btn-brand" href="../catalog/index.php">Continue shopping</a>
            </div>
        </section>
    <?php elseif (!$items): ?>
        <p>Your cart is empty.</p>
        <a class="btn btn-brand" href="../catalog/index.php">Browse products</a>
    <?php else: ?>
        <form method="post" action="index.php" id="checkout-form" class="row g-4">
            <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
            <input type="hidden" name="review" value="<?= auth_escape($review) ?>">

            <div class="col-lg-7 d-grid gap-3">
                <section class="card">
                    <div class="card-body p-4">
                        <h2 class="h5 mb-3">1. Shipping address</h2>
                        <?php
                        $address_fields = [
                            'full_name' => ['Recipient name', 'name', 3, 100],
                            'contact_number' => ['Malaysian mobile number', 'tel', 10, 15],
                            'address_line' => ['Street address', 'street-address', 10, 200],
                            'postcode' => ['Postcode', 'postal-code', 5, 5],
                            'city' => ['City', 'address-level2', 1, 50],
                        ];
                        ?>
                        <div class="row g-3">
                            <?php foreach ($address_fields as $field => [$label, $autocomplete, $min, $max]): ?>
                                <div class="<?= $field === 'address_line' ? 'col-12' : 'col-sm-6' ?>">
                                    <label for="<?= $field ?>" class="form-label"><?= $label ?></label>
                                    <input id="<?= $field ?>" name="<?= $field ?>" class="form-control"
                                           type="<?= $field === 'contact_number' ? 'tel' : 'text' ?>"
                                           autocomplete="shipping <?= $autocomplete ?>" minlength="<?= $min ?>" maxlength="<?= $max ?>"
                                           <?= $field === 'postcode' ? 'inputmode="numeric" pattern="[0-9]{5}"' : '' ?>
                                           value="<?= auth_escape($delivery[$field]) ?>" required>
                                </div>
                            <?php endforeach; ?>
                            <div class="col-sm-6">
                                <label for="state" class="form-label">State or federal territory</label>
                                <select class="form-select" id="state" name="state" autocomplete="shipping address-level1" required>
                                    <option value="">Select a state or territory</option>
                                    <?php foreach (AUTH_STATES as $state): ?>
                                        <option value="<?= auth_escape($state) ?>" <?= $delivery['state'] === $state ? 'selected' : '' ?>>
                                            <?= auth_escape($state) ?>
                                        </option>
                                    <?php endforeach; ?>
                                </select>
                            </div>
                        </div>
                    </div>
                </section>

                <fieldset class="card p-4">
                    <legend class="h5 float-none mb-3 w-auto">2. Delivery carrier</legend>
                    <p class="text-muted small mb-2">Delivery fees shown are for this demo store.</p>
                    <?php foreach (CHECKOUT_CARRIERS as $key => $carrier): ?>
                        <label class="border rounded p-3 d-flex gap-2 align-items-center mb-2">
                            <input class="form-check-input m-0" type="radio" name="carrier" value="<?= $key ?>"
                                   data-fee="<?= $carrier['fee'] ?>" <?= $carrier_key === $key ? 'checked' : '' ?> required>
                            <span><?= auth_escape($carrier['name']) ?></span>
                            <strong class="ms-auto">RM <?= checkout_amount($carrier['fee']) ?></strong>
                        </label>
                    <?php endforeach; ?>
                </fieldset>

                <fieldset class="card p-4">
                    <legend class="h5 float-none mb-3 w-auto">3. Payment method</legend>
                    <p class="text-muted small mb-2">Payments are simulated. No money will be charged.</p>
                    <?php foreach (CHECKOUT_PAYMENTS as $key => $payment): ?>
                        <label class="border rounded p-3 d-flex gap-2 align-items-center mb-2">
                            <input class="form-check-input m-0" type="radio" name="payment" value="<?= $key ?>"
                                   <?= $payment_key === $key ? 'checked' : '' ?> required>
                            <span><?= auth_escape($payment) ?></span>
                        </label>
                    <?php endforeach; ?>
                </fieldset>
            </div>

            <aside class="col-lg-5">
                <section class="card">
                    <div class="card-body p-4">
                        <h2 class="h5 mb-3">4. Review your order</h2>
                        <ul class="list-group list-group-flush mb-3">
                            <?php foreach ($items as $item): ?>
                                <li class="list-group-item px-0 d-flex gap-3 justify-content-between">
                                    <span>
                                        <?= auth_escape($item['product_name']) ?>
                                        <small class="d-block text-muted">Quantity <?= (int) $item['quantity'] ?></small>
                                        <?php if (!(int) $item['is_available'] || $quantities[$item['product_id']] > (int) $item['stock_quantity']): ?>
                                            <small class="d-block text-danger">Review availability in your cart.</small>
                                        <?php endif; ?>
                                    </span>
                                    <span class="text-nowrap">RM <?= number_format((float) $item['price'] * (int) $item['quantity'], 2) ?></span>
                                </li>
                            <?php endforeach; ?>
                        </ul>
                        <dl class="row" id="checkout-totals" data-subtotal="<?= $subtotal ?>" aria-live="polite">
                            <dt class="col-6 fw-normal">Subtotal</dt>
                            <dd class="col-6 text-end">RM <?= checkout_amount($subtotal) ?></dd>
                            <dt class="col-6 fw-normal">Shipping</dt>
                            <dd class="col-6 text-end" id="checkout-shipping">RM <?= checkout_amount($shipping) ?></dd>
                            <dt class="col-6">Total</dt>
                            <dd class="col-6 text-end fw-bold" id="checkout-total">RM <?= checkout_amount($subtotal + $shipping) ?></dd>
                        </dl>
                        <button type="submit" class="btn btn-brand w-100" <?= $can_order ? '' : 'disabled' ?>>Place order</button>
                        <a class="btn btn-link w-100 mt-2" href="../cart/index.php">Back to cart</a>
                    </div>
                </section>
            </aside>
        </form>
        <script>
            const checkoutForm = document.getElementById('checkout-form');
            const subtotal = Number(document.getElementById('checkout-totals').dataset.subtotal);
            const money = new Intl.NumberFormat('en-MY', {style: 'currency', currency: 'MYR'});
            checkoutForm.addEventListener('change', (event) => {
                if (event.target.name === 'carrier') {
                    const fee = Number(event.target.dataset.fee);
                    document.getElementById('checkout-shipping').textContent = money.format(fee / 100);
                    document.getElementById('checkout-total').textContent = money.format((subtotal + fee) / 100);
                }
            });
        </script>
    <?php endif; ?>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
