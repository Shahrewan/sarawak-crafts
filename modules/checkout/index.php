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
                o.shipping_recipient, o.shipping_phone, o.shipping_address, o.shipping_carrier,
                o.tracking_number, p.payment_method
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
$draft = $_SESSION['checkout_preview'] ?? null;
if (!$is_post && !$order && ($draft['user_id'] ?? null) === $user_id) {
    $delivery = $draft['delivery'];
    $carrier_key = $draft['carrier'];
    $payment_key = $draft['payment'];
}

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
        if (!$items) {
            $errors[] = 'Your cart is empty.';
        } else {
            $_SESSION['checkout_preview'] = [
                'user_id' => $user_id,
                'delivery' => $delivery,
                'carrier' => $carrier_key,
                'payment' => $payment_key,
                'review' => $review,
                'token' => bin2hex(random_bytes(32)),
            ];
            auth_redirect('modules/checkout/payment.php');
        }
    }
    http_response_code(422);
}

$subtotal = checkout_subtotal($items);
$quantities = [];
foreach ($items as $item) {
    $id = $item['product_id'];
    $quantities[$id] = ($quantities[$id] ?? 0) + (int) $item['quantity'];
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
$page_title = $order ? 'Order details' : 'Checkout';
$module_css = 'checkout.css';
require __DIR__ . '/../../includes/header.php';
?>

<main class="container checkout">
    <?php if (!$order): ?>
        <div class="checkout-heading">
            <?php if ($items): ?>
                <a class="checkout-back" href="../cart/index.php"><i class="bi bi-arrow-left" aria-hidden="true"></i> Back to cart</a>
            <?php endif; ?>
            <h1>Checkout</h1>
            <?php if ($items): ?>
                <p>Review your delivery details before continuing to payment.</p>
            <?php endif; ?>
        </div>
    <?php endif; ?>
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
        <?php $is_confirmed = $order['order_status'] === 'Confirmed'; ?>
        <div class="checkout-receipt">
            <header class="checkout-receipt-header">
                <div class="checkout-receipt-icon">
                    <i class="bi <?= $is_confirmed ? 'bi-check-lg' : 'bi-receipt' ?>" aria-hidden="true"></i>
                </div>
                <div class="checkout-receipt-heading">
                    <h1><?= $is_confirmed ? 'Your order is confirmed' : 'Order details' ?></h1>
                    <p><span>Order number</span> <strong><?= auth_escape($order['order_number']) ?></strong></p>
                </div>
                <?php if (!$is_confirmed): ?>
                    <p class="checkout-receipt-status">Status <strong><?= auth_escape($order['order_status']) ?></strong></p>
                <?php endif; ?>
            </header>

            <div class="checkout-receipt-details">
                <section class="checkout-panel" aria-labelledby="receipt-delivery">
                    <h2 class="checkout-section-title" id="receipt-delivery"><i class="bi bi-truck" aria-hidden="true"></i> Delivery details</h2>
                    <dl class="checkout-receipt-delivery">
                        <dt>Deliver to</dt>
                        <dd>
                            <?php if (!empty($order['shipping_recipient'])): ?>
                                <strong><?= auth_escape($order['shipping_recipient']) ?></strong><br>
                            <?php endif; ?>
                            <?= nl2br(auth_escape($order['shipping_address'] ?? '')) ?>
                            <?php if (!empty($order['shipping_phone'])): ?>
                                <br><?= auth_escape($order['shipping_phone']) ?>
                            <?php endif; ?>
                        </dd>
                        <dt>Delivery carrier</dt>
                        <dd><?= auth_escape($order['shipping_carrier'] ?? 'Not recorded') ?></dd>
                        <?php if ($order['tracking_number'] !== null && $order['tracking_number'] !== ''): ?>
                            <dt>Tracking number</dt>
                            <dd class="text-break"><?= auth_escape($order['tracking_number']) ?></dd>
                        <?php endif; ?>
                    </dl>
                </section>
                <section class="checkout-panel" aria-labelledby="receipt-summary">
                    <h2 class="checkout-section-title" id="receipt-summary"><i class="bi bi-receipt" aria-hidden="true"></i> Order summary</h2>
                    <dl class="checkout-totals mb-0">
                        <div>
                            <dt>Subtotal</dt>
                            <dd>RM <?= number_format((float) $order['subtotal_amount'], 2) ?></dd>
                        </div>
                        <div>
                            <dt>Shipping</dt>
                            <dd>RM <?= number_format((float) $order['shipping_fee'], 2) ?></dd>
                        </div>
                        <div>
                            <dt>Payment method</dt>
                            <dd class="checkout-payment-method"><?= auth_escape($order['payment_method'] ?? 'Not recorded') ?></dd>
                        </div>
                        <div class="checkout-total">
                            <dt>Order total</dt>
                            <dd>RM <?= number_format((float) $order['total_amount'], 2) ?></dd>
                        </div>
                    </dl>
                </section>
            </div>
            <a class="btn btn-brand checkout-receipt-action" href="../catalog/index.php">
                Continue shopping <i class="bi bi-arrow-right" aria-hidden="true"></i>
            </a>
        </div>
    <?php elseif (!$items): ?>
        <div class="checkout-panel checkout-result">
            <p>Your cart is empty.</p>
            <a class="btn btn-brand" href="../catalog/index.php">Browse products</a>
        </div>
    <?php else: ?>
        <form method="post" action="index.php" id="checkout-form" class="checkout-layout">
            <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
            <input type="hidden" name="review" value="<?= auth_escape($review) ?>">

            <div class="checkout-sections">
                <section class="checkout-panel">
                    <div class="d-flex align-items-start justify-content-between gap-3 mb-3">
                        <h2 class="checkout-section-title"><i class="bi bi-geo-alt" aria-hidden="true"></i> Shipping address</h2>
                        <button type="button" class="btn btn-sm checkout-edit" id="edit-shipping" hidden>
                            Edit address
                        </button>
                    </div>
                    <div id="shipping-preview" class="checkout-address" hidden>
                        <p class="fw-semibold mb-1" id="shipping-recipient"></p>
                        <p class="text-muted mb-1" id="shipping-phone"></p>
                        <p class="mb-0" id="shipping-address"></p>
                    </div>
                    <?php
                    $address_fields = [
                        'full_name' => ['Recipient name', 'name', 3, 100],
                        'contact_number' => ['Malaysian mobile number', 'tel', 10, 15],
                        'address_line' => ['Street address', 'street-address', 10, 200],
                        'postcode' => ['Postcode', 'postal-code', 5, 5],
                        'city' => ['City', 'address-level2', 1, 50],
                    ];
                    ?>
                    <div class="row g-3" id="shipping-fields">
                        <?php foreach ($address_fields as $field => [$label, $autocomplete, $min, $max]): ?>
                            <div class="<?= $field === 'address_line' ? 'col-12' : 'col-sm-6' ?>">
                                <label for="<?= $field ?>" class="form-label"><?= $label ?></label>
                                <input id="<?= $field ?>" name="<?= $field ?>" class="form-control"
                                       type="<?= $field === 'contact_number' ? 'tel' : 'text' ?>"
                                       autocomplete="shipping <?= $autocomplete ?>" minlength="<?= $min ?>" maxlength="<?= $max ?>"
                                       <?= $field === 'postcode' ? 'inputmode="numeric" pattern="[0-9]{5}"' : '' ?>
                                       value="<?= auth_escape($delivery[$field] ?? '') ?>" required>
                            </div>
                        <?php endforeach; ?>
                        <div class="col-sm-6">
                            <label for="state" class="form-label">State or federal territory</label>
                            <select class="form-select" id="state" name="state" autocomplete="shipping address-level1" required>
                                <option value="">Select a state or territory</option>
                                <?php foreach (AUTH_STATES as $state): ?>
                                    <option value="<?= auth_escape($state) ?>" <?= ($delivery['state'] ?? '') === $state ? 'selected' : '' ?>>
                                        <?= auth_escape($state) ?>
                                    </option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                    </div>
                </section>

                <div class="checkout-panel">
                    <fieldset>
                        <legend class="checkout-section-title"><i class="bi bi-truck" aria-hidden="true"></i> Delivery carrier</legend>
                        <div class="checkout-options">
                            <?php foreach (CHECKOUT_CARRIERS as $key => $carrier): ?>
                                <label class="checkout-option">
                                    <input class="form-check-input" type="radio" name="carrier" value="<?= $key ?>"
                                           data-fee="<?= $carrier['fee'] ?>" <?= $carrier_key === $key ? 'checked' : '' ?> required>
                                    <span><?= auth_escape($carrier['name']) ?></span>
                                    <strong>RM <?= checkout_amount($carrier['fee']) ?></strong>
                                </label>
                            <?php endforeach; ?>
                        </div>
                        <p class="text-muted small mt-2 mb-0">Delivery fees shown are for this demo store.</p>
                    </fieldset>
                </div>

                <div class="checkout-panel">
                    <fieldset>
                        <legend class="checkout-section-title"><i class="bi bi-credit-card" aria-hidden="true"></i> Payment method</legend>
                        <p class="text-muted small mb-3">Payments are simulated. No money will be charged.</p>
                        <div class="checkout-options">
                            <?php foreach (CHECKOUT_PAYMENTS as $key => $payment): ?>
                                <label class="checkout-option">
                                    <input class="form-check-input" type="radio" name="payment" value="<?= $key ?>"
                                           <?= $payment_key === $key ? 'checked' : '' ?> required>
                                    <span><?= auth_escape(str_replace(' (simulated)', '', $payment)) ?></span>
                                </label>
                            <?php endforeach; ?>
                        </div>
                    </fieldset>
                </div>
            </div>

            <aside class="checkout-panel checkout-summary" aria-labelledby="checkout-summary-title">
                <div class="checkout-summary-heading">
                    <h2 class="checkout-section-title" id="checkout-summary-title">Order summary</h2>
                    <a href="../cart/index.php">Edit cart</a>
                </div>
                <ul class="checkout-items">
                    <?php foreach ($items as $item): ?>
                        <li class="checkout-item">
                            <span class="checkout-thumbnail">
                                <?php if (!empty($item['image_path'])): ?>
                                    <img src="<?= auth_escape($base_url . 'assets/' . $item['image_path']) ?>" alt="" width="52" height="52">
                                <?php else: ?>
                                    <i class="bi bi-image" aria-hidden="true"></i>
                                <?php endif; ?>
                            </span>
                            <span class="checkout-item-name">
                                <?= auth_escape($item['product_name']) ?>
                                <small class="d-block text-muted">Quantity <?= (int) $item['quantity'] ?></small>
                                <?php if (!(int) $item['is_available'] || (int) $item['quantity'] < 1
                                    || $quantities[$item['product_id']] > (int) $item['stock_quantity']): ?>
                                    <small class="d-block text-danger">Review availability in your cart.</small>
                                <?php endif; ?>
                            </span>
                            <strong class="text-nowrap">RM <?= number_format((float) $item['price'] * (int) $item['quantity'], 2) ?></strong>
                        </li>
                    <?php endforeach; ?>
                </ul>
                <dl class="checkout-totals" id="checkout-totals" data-subtotal="<?= $subtotal ?>" aria-live="polite">
                    <div><dt>Subtotal</dt><dd>RM <?= checkout_amount($subtotal) ?></dd></div>
                    <div><dt>Shipping</dt><dd id="checkout-shipping">RM <?= checkout_amount($shipping) ?></dd></div>
                    <div class="checkout-total"><dt>Total</dt><dd id="checkout-total">RM <?= checkout_amount($subtotal + $shipping) ?></dd></div>
                </dl>
                <button type="submit" class="btn btn-brand checkout-action" <?= $can_order ? '' : 'disabled' ?>>
                    Continue to payment review <i class="bi bi-arrow-right" aria-hidden="true"></i>
                </button>
            </aside>
            <dialog id="shipping-dialog" class="rounded-3 border-0 shadow p-0"
                    style="width: min(42rem, calc(100% - 2rem)); max-height: calc(100% - 2rem)"
                    aria-labelledby="shipping-dialog-title">
                <div class="p-4">
                    <div class="d-flex align-items-center justify-content-between gap-3 mb-4">
                        <h2 class="h5 mb-0" id="shipping-dialog-title">Confirm delivery address</h2>
                        <button type="button" class="btn-close" id="close-shipping" aria-label="Close"></button>
                    </div>
                    <div id="shipping-editor"></div>
                    <div class="d-flex justify-content-end flex-wrap gap-2 mt-4">
                        <button type="button" class="btn btn-outline-secondary" id="cancel-shipping">Cancel</button>
                        <button type="button" class="btn btn-brand" id="confirm-shipping">Use this address</button>
                    </div>
                </div>
            </dialog>
        </form>
        <script>
            (() => {
                const form = document.getElementById('checkout-form');
                const totals = document.getElementById('checkout-totals');
                const subtotal = Number(totals.dataset.subtotal);
                const money = new Intl.NumberFormat('en-MY', {style: 'currency', currency: 'MYR'});

                const updateTotals = () => {
                    const carrier = form.querySelector('input[name="carrier"]:checked');
                    const fee = Number(carrier?.dataset.fee ?? 0);
                    document.getElementById('checkout-shipping').textContent = money.format(fee / 100);
                    document.getElementById('checkout-total').textContent = money.format((subtotal + fee) / 100);
                };
                form.querySelectorAll('input[name="carrier"]').forEach((carrier) => {
                    carrier.addEventListener('change', updateTotals);
                });
                updateTotals();

                const dialog = document.getElementById('shipping-dialog');
                if (typeof dialog.showModal !== 'function') {
                    return;
                }

                const fields = document.getElementById('shipping-fields');
                const edit = document.getElementById('edit-shipping');
                const controls = Array.from(fields.querySelectorAll('input, select'));
                if (controls.some((control) => !control.value.trim() || !control.validity.valid)) {
                    return;
                }

                const value = (name) => form.elements.namedItem(name).value.trim();
                const renderAddress = () => {
                    document.getElementById('shipping-recipient').textContent = value('full_name');
                    document.getElementById('shipping-phone').textContent = value('contact_number');
                    document.getElementById('shipping-address').textContent = [
                        value('address_line'), [value('postcode'), value('city')].filter(Boolean).join(' '), value('state')
                    ].filter(Boolean).join('\n');
                };

                let savedValues = [];
                const openAddress = () => {
                    if (!dialog.open) {
                        savedValues = controls.map((control) => control.value);
                        dialog.showModal();
                    }
                };
                const cancelAddress = () => {
                    controls.forEach((control, index) => { control.value = savedValues[index]; });
                    dialog.close();
                };

                document.getElementById('shipping-editor').append(fields);
                document.getElementById('shipping-preview').hidden = false;
                edit.hidden = false;
                renderAddress();

                edit.addEventListener('click', openAddress);
                document.getElementById('close-shipping').addEventListener('click', cancelAddress);
                document.getElementById('cancel-shipping').addEventListener('click', cancelAddress);
                dialog.addEventListener('cancel', (event) => {
                    event.preventDefault();
                    cancelAddress();
                });
                document.getElementById('confirm-shipping').addEventListener('click', () => {
                    const invalid = controls.find((control) => !control.validity.valid);
                    if (invalid) {
                        invalid.reportValidity();
                        return;
                    }
                    renderAddress();
                    dialog.close();
                });
                form.addEventListener('invalid', (event) => {
                    if (fields.contains(event.target)) {
                        openAddress();
                    }
                }, true);
                form.addEventListener('submit', (event) => {
                    if (dialog.open) {
                        event.preventDefault();
                        document.getElementById('confirm-shipping').click();
                    }
                });
            })();
        </script>
    <?php endif; ?>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
