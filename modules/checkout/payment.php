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
$page_title = 'Payment preview';
header('Cache-Control: no-store');
require __DIR__ . '/../../includes/header.php';
?>

<main class="container my-5">
    <div class="row justify-content-center">
        <section class="col-md-9 col-lg-7 col-xl-6" aria-labelledby="payment-title">
            <div class="card shadow-sm">
                <div class="card-body p-4 p-md-5">
                    <h1 id="payment-title" class="h3 fw-semibold mb-2">Payment preview</h1>
                    <p class="text-muted mb-4">Confirm your total before continuing with the simulated payment.</p>
                    <dl class="mb-4">
                        <div class="d-flex justify-content-between gap-3 border-bottom py-2">
                            <dt class="fw-normal">Payment method</dt>
                            <dd class="mb-0 fw-semibold text-end"><?= auth_escape($payment) ?></dd>
                        </div>
                        <div class="d-flex justify-content-between gap-3 border-bottom py-2">
                            <dt class="fw-normal">Subtotal</dt>
                            <dd class="mb-0 text-nowrap">RM <?= checkout_amount($subtotal) ?></dd>
                        </div>
                        <div class="d-flex justify-content-between gap-3 border-bottom py-2">
                            <dt class="fw-normal">Shipping <small class="text-muted">(<?= auth_escape($carrier['name']) ?>)</small></dt>
                            <dd class="mb-0 text-nowrap">RM <?= checkout_amount($carrier['fee']) ?></dd>
                        </div>
                        <div class="d-flex justify-content-between gap-3 pt-3">
                            <dt class="fw-semibold">Total payable</dt>
                            <dd class="h5 fw-bold mb-0 text-nowrap">RM <?= checkout_amount($subtotal + $carrier['fee']) ?></dd>
                        </div>
                    </dl>
                    <form method="post" action="payment.php">
                        <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                        <input type="hidden" name="preview_token" value="<?= auth_escape($preview['token']) ?>">
                        <button type="submit" class="btn btn-brand w-100">Pay now</button>
                    </form>
                    <a class="btn btn-link w-100 mt-2" href="index.php">Back to checkout</a>
                </div>
            </div>
        </section>
    </div>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
