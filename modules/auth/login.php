<?php

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/guest_cart.php';

$is_post = auth_form_is_post();
require_once __DIR__ . '/../cart/add_item.php';

const LOGIN_ROUTES = [
    'checkout' => 'modules/checkout/index.php',
    'cart' => 'modules/cart/index.php',
    'orders' => 'modules/orders/index.php',
    'admin' => 'modules/admin_dashboard/index.php',
];
$user = auth_current_user();
$next = $_GET['next'] ?? null;
if (!$user && !$is_post && is_string($next) && isset(LOGIN_ROUTES[$next])) {
    $_SESSION['login_next'] = $next;
    unset($_SESSION['pending_add']);
}
$pending = $_SESSION['pending_add'] ?? null;
if ($pending && $pending['expires'] < time()) {
    unset($_SESSION['pending_add'], $_SESSION['login_next']);
    $pending = null;
}
if ($is_post && auth_post_string('action') === 'browse') {
    unset($_SESSION['pending_add'], $_SESSION['login_next']);
    auth_redirect('modules/catalog/index.php');
}

// Finish sign-in and handle any cart action saved before login.
function auth_finish_login(string $role): never
{
    $next = $_SESSION['login_next'] ?? '';
    $pending = $_SESSION['pending_add'] ?? null;
    unset($_SESSION['login_next'], $_SESSION['pending_add']);
    if ($next === 'add' && $pending && in_array($role, ['member', 'admin'], true)) {
        $id = $pending['product'];
        $_SESSION['cart_message'] = cart_add_item(auth_db(), $_SESSION['user_id'], $id, $pending['quantity']);
        auth_redirect('modules/catalog/product_detail.php?product_id=' . $id);
    }
    if ($next === 'admin' && $role !== 'admin') {
        $next = '';
    }
    auth_redirect(LOGIN_ROUTES[$next] ?? 'modules/auth/profile.php');
}

if ($user !== null) {
    auth_finish_login($user['role']);
}

$email = '';
$error = '';
if ($is_post) {
    $email = strtolower(trim(auth_post_string('email')));
    $submitted_password = auth_post_string('password');

    if (!auth_valid_email($email) || $submitted_password === '' || strlen($submitted_password) > 72
        || str_contains($submitted_password, chr(0))) {
        $error = 'Enter a valid email address and password.';
    } else {
        $pdo = auth_db();
        $statement = $pdo->prepare(
            "SELECT user_id, full_name, role, password_hash FROM users WHERE email = ? AND status = 'active'"
        );
        $statement->execute([$email]);
        $user = $statement->fetch();

        // Run bcrypt for unknown and suspended accounts too.
        $password_hash = $user['password_hash'] ?? '$2y$12$BeYaYQ4fvUmZTHb62qwhDOOUFW9igHg7u95CUXJtXzQo8q7twaj1O';
        // Compare the entered password with the stored hash.
        if (password_verify($submitted_password, $password_hash) && $user) {
            auth_regenerate_session();
            if (in_array($user['role'], ['member', 'admin'], true)) {
                try {
                    $adjusted = auth_merge_guest_cart($pdo, (int) $user['user_id'], $_SESSION['guest_cart'] ?? []);
                } catch (PDOException $error) {
                    error_log('Guest cart recovery failed: ' . $error->getCode());
                    $_SESSION['login_error'] = 'Unable to recover your cart. Please try signing in again.';
                    auth_redirect('modules/auth/login.php');
                }
                unset($_SESSION['guest_cart']);
                if ($adjusted) {
                    $_SESSION['cart_message'] = 'Some items could not be added in the requested quantities. Review your cart for current availability.';
                }
            }
            $_SESSION['password_stamp'] = hash('sha256', $password_hash);
            $_SESSION['user_id'] = (int) $user['user_id'];
            $_SESSION['full_name'] = $user['full_name'];
            $_SESSION['role'] = $user['role'];
            unset($_SESSION['csrf_token']);
            auth_csrf_token();
            auth_finish_login($user['role']);
        }
        $error = 'The email or password is incorrect.';
    }
    http_response_code(422);
}

$registered = !empty($_SESSION['registration_complete']);
$error = $_SESSION['login_error'] ?? $error;
unset($_SESSION['login_error']);
$account_deleted = !empty($_SESSION['account_deleted']);
unset($_SESSION['registration_complete'], $_SESSION['account_deleted']);
$page_title = 'Sign In';
require __DIR__ . '/../../includes/header.php';
?>

<main class="container my-4">
    <div class="card mx-auto" style="max-width: 32rem">
        <div class="card-body p-4">
            <h1 class="h3 mb-3">Sign In</h1>
            <?php if (!empty($_SESSION['checkout_pending'])): ?>
                <p>Sign in to continue to checkout.</p>
            <?php endif; ?>
            <?php if ($pending): ?>
                <p role="status">Sign in or create an account to add this item (quantity <?= (int) $pending['quantity'] ?>) to your cart.</p>
                <form method="post" action="login.php" class="mb-3">
                    <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                    <button class="btn btn-outline-dark" name="action" value="browse">Continue browsing</button>
                </form>
            <?php endif; ?>
            <?php if ($registered): ?>
                <div class="alert alert-success" role="status">Account created. Sign in to continue.</div>
            <?php endif; ?>
            <?php if ($account_deleted): ?>
                <div class="alert alert-success" role="status">Your account was deleted.</div>
            <?php endif; ?>
            <?php if ($error !== ''): ?>
                <div class="alert alert-danger" role="alert"><?= auth_escape($error) ?></div>
            <?php endif; ?>

            <form method="post" action="login.php">
                <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                <div class="mb-3">
                    <label class="form-label" for="email">Email address</label>
                    <input class="form-control" type="email" id="email" name="email" autocomplete="username"
                           value="<?= auth_escape($email) ?>" maxlength="100" required>
                </div>
                <div class="mb-3">
                    <label class="form-label" for="password">Password</label>
                    <input class="form-control" type="password" id="password" name="password"
                           autocomplete="current-password" maxlength="72" required>
                </div>
                <button class="btn btn-brand" type="submit">Sign In</button>
            </form>
            <div class="d-flex flex-wrap justify-content-between gap-2 mt-3">
                <a class="text-brand" href="security.php?mode=forgot">Forgot password?</a>
                <a href="register.php">Create an account</a>
            </div>
        </div>
    </div>
</main>

<?php require __DIR__ . '/../../includes/footer.php'; ?>
