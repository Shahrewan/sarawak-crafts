<?php

require_once __DIR__ . '/../auth/auth.php';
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
$user_id = (int) $user['user_id'];
$preview = $_SESSION['checkout_preview'] ?? null;
if (($preview['user_id'] ?? null) !== $user_id
    || ($is_post && !hash_equals($preview['token'], auth_post_string('preview_token')))) {
    $_SESSION['cart_message'] = 'Review your checkout details before continuing to payment.';
    auth_redirect('modules/checkout/index.php');
}

$carrier = CHECKOUT_CARRIERS[$preview['carrier']] ?? null;
$payment = CHECKOUT_PAYMENTS[$preview['payment']] ?? null;
$pdo = auth_db();
$items = cart_member_items($pdo, $user_id);
if (!$items || !$carrier || !$payment || !hash_equals($preview['review'], checkout_review($items))) {
    $_SESSION['cart_message'] = 'Your cart or prices changed. Review the updated checkout before continuing.';
    auth_redirect('modules/checkout/index.php');
}

if ($is_post) {
    try {
        $order_id = checkout_place_order(
            $pdo, $user_id, $preview['delivery'], $preview['carrier'], $preview['payment'], $items, $preview['review']
        );
        unset($_SESSION['checkout_preview']);
        auth_redirect('modules/checkout/index.php?order=' . $order_id);
    } catch (DomainException $error) {
        $_SESSION['cart_message'] = $error->getMessage();
    } catch (PDOException $error) {
        error_log('Checkout payment failed: ' . $error->getCode());
        $_SESSION['cart_message'] = 'We could not complete your payment. Review your checkout and try again.';
    }
    auth_redirect('modules/checkout/index.php');
}

$subtotal = checkout_subtotal($items);
$page_title = 'Review payment';
$module_css = 'checkout.css';
header('Cache-Control: no-store');
require __DIR__ . '/../../includes/header.php';
?>

<main class="container checkout">
    <div class="checkout-heading">
        <a class="checkout-back" href="index.php"><i class="bi bi-arrow-left" aria-hidden="true"></i> Back to checkout</a>
        <h1 id="payment-title">Review payment</h1>
        <p>Confirm your total and place your order. No money will be charged.</p>
    </div>
    <section class="checkout-panel checkout-summary checkout-result position-static" aria-labelledby="payment-title">
        <dl class="checkout-totals mb-4">
                        <div>
                            <dt class="fw-normal">Payment method</dt>
                            <dd class="checkout-payment-method"><?= auth_escape($payment) ?></dd>
                        </div>
                        <div>
                            <dt class="fw-normal">Subtotal</dt>
                            <dd class="mb-0 text-nowrap">RM <?= checkout_amount($subtotal) ?></dd>
                        </div>
                        <div>
                            <dt class="fw-normal">Shipping <small class="text-muted">(<?= auth_escape($carrier['name']) ?>)</small></dt>
                            <dd class="mb-0 text-nowrap">RM <?= checkout_amount($carrier['fee']) ?></dd>
                        </div>
                        <div class="checkout-total">
                            <dt>Total payable</dt>
                            <dd>RM <?= checkout_amount($subtotal + $carrier['fee']) ?></dd>
                        </div>
        </dl>
        <form method="post" action="payment.php">
                        <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                        <input type="hidden" name="preview_token" value="<?= auth_escape($preview['token']) ?>">
                        <button type="submit" class="btn btn-brand checkout-action">Place order</button>
        </form>
    </section>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
