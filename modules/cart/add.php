<?php

require_once __DIR__ . '/../auth/auth.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    header('Allow: POST');
    http_response_code(405);
    exit;
}

$user = auth_current_user();
auth_assert_csrf();

// Check the product ID and quantity before changing the cart.
$product_id = filter_var($_POST['product_id'] ?? null, FILTER_VALIDATE_INT, [
    'options' => ['min_range' => 1, 'max_range' => 2147483647],
]);
$quantity = filter_var($_POST['quantity'] ?? 1, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
if ($product_id === false || $quantity === false) {
    if (auth_json_request()) {
        auth_json_error(422, 'Choose a valid product and quantity.');
    }
    $_SESSION['cart_message'] = 'Choose a valid product and quantity.';
    auth_redirect('modules/cart/index.php');
}

$pdo = auth_db();
$detail = 'modules/catalog/product_detail.php?product_id=' . $product_id;

// Remember the requested item while the guest signs in.
if (!$user) {
    $_SESSION['pending_add'] = ['product' => $product_id, 'quantity' => $quantity, 'expires' => time() + 900];
    $_SESSION['login_next'] = 'add';
    if (auth_json_request()) {
        auth_json_error(401, 'Sign in to add this product.');
    }
    auth_redirect('modules/auth/login.php');
}

require_once __DIR__ . '/add_item.php';
$shopper = auth_require_role('member', 'admin');
$message = cart_add_item($pdo, (int) $shopper['user_id'], $product_id, $quantity);
if (auth_json_request()) {
    header('Content-Type: application/json');
    echo json_encode(['success' => $message === 'Item added successfully!', 'message' => $message]);
    exit;
}
$_SESSION['cart_message'] = $message;
auth_redirect($detail);
