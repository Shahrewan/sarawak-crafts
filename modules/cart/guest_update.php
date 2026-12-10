<?php

require_once __DIR__ . '/../auth/auth.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Allow: POST');
    http_response_code(405);
    exit;
}
if (auth_current_user() !== null) {
    auth_redirect('modules/cart/index.php');
}
auth_assert_csrf();

$id = filter_var($_POST['cart_item_id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
$action = auth_post_string('action');
$quantity = $id ? ($_SESSION['guest_cart'][$id] ?? 0) : 0;

if ($quantity < 1 || !in_array($action, ['increase', 'decrease', 'remove'], true)) {
    $_SESSION['cart_message'] = 'That cart item or action is no longer valid.';
} elseif ($action === 'remove' || ($action === 'decrease' && $quantity === 1)) {
    unset($_SESSION['guest_cart'][$id]);
} elseif ($action === 'decrease') {
    $_SESSION['guest_cart'][$id]--;
} else {
    $query = auth_db()->prepare('SELECT stock_quantity FROM products WHERE product_id = ? AND is_available = 1');
    $query->execute([$id]);
    if ((int) $query->fetchColumn() <= $quantity) {
        $_SESSION['cart_message'] = 'No more stock is available for this product.';
    } else {
        $_SESSION['guest_cart'][$id]++;
    }
}

auth_redirect('modules/cart/index.php');
