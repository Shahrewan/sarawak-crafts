<?php

require_once __DIR__ . '/../auth/auth.php';
require_once __DIR__ . '/../cart/items.php';

$user = auth_current_user();
if ($user === null) {
    auth_redirect('modules/auth/login.php?next=checkout');
}
if ($user['role'] !== 'member') {
    http_response_code(403);
    exit('Checkout is available to members only.');
}

$items = cart_member_items(auth_db(), (int) $user['user_id']);
$total = 0;
$quantities = [];
foreach ($items as $item) {
    $id = $item['product_id'];
    $quantities[$id] = ($quantities[$id] ?? 0) + (int) $item['quantity'];
    $total += (float) $item['price'] * (int) $item['quantity'];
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
    <?php if (!$items): ?>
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
        <a class="btn btn-brand" href="../cart/index.php">Back to cart</a>
    <?php endif; ?>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
