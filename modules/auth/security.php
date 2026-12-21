<?php
require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/password_tools.php';

$post = auth_form_is_post();
header('Cache-Control: no-store, private');
header('Referrer-Policy: no-referrer');
// Choose the form for the requested account security task.
$mode = $_GET['mode'] ?? 'change';
$titles = [
    'change' => 'Change password',
    'forgot' => 'Reset password',
    'code' => 'Get a new recovery code',
    'saved' => 'Save your recovery code',
];
if (!is_string($mode) || !isset($titles[$mode])) {
    auth_redirect('modules/auth/login.php');
}
$user = auth_current_user();
$back = $user ? 'profile.php' : 'login.php';
$errors = [];
$email = trim(auth_post_string('email'));

if ($mode === 'saved') {
    if ($post || !isset($_SESSION['code_receipt'])) {
        auth_redirect('modules/auth/' . $back);
    }
    [$code, $message] = $_SESSION['code_receipt'];
    unset($_SESSION['code_receipt']);
} else {
    if (($mode === 'forgot' && $user !== null) || ($mode !== 'forgot' && $user === null)) {
        auth_redirect('modules/auth/' . $back);
    }
    if ($post && !auth_recovery_ready(auth_db())) {
        http_response_code(503);
        $errors[] = 'Password updates are temporarily unavailable. Please contact the site administrator.';
    } elseif ($post) {
        // Count only attempts from this session in the last five minutes.
        $attempts = array_filter($_SESSION['security_attempts'] ?? [], fn($t) => $t > time() - 300);
        $password = auth_post_string('password');
        if (count($attempts) >= 5) {
            $errors[] = 'Too many attempts. Wait five minutes before trying again.';
            http_response_code(429);
        } elseif ($mode !== 'code' && !auth_valid_new_password($password)) {
            $errors[] = PASSWORD_GUIDE;
        } elseif ($mode !== 'code' && $password !== auth_post_string('confirm_password')) {
            $errors[] = 'The passwords must match.';
        } else {
            $attempts[] = time();
            $_SESSION['security_attempts'] = $attempts;
            $validInput = $mode !== 'forgot' || (auth_valid_email($email) && strlen(auth_post_string('recovery_code')) <= 64);
            $code = $validInput ? auth_update_security(auth_db(), $mode, $user, $password) : null;
            if ($code !== null) {
                if ($mode === 'code') {
                    auth_show_code($code, 'Recovery code replaced.');
                }
                if ($mode === 'change') {
                    $_SESSION = [];
                }
                auth_show_code($code, 'Password updated. Sign in again with your new password.');
            }
            $errors[] = $mode === 'forgot' ? 'The email or recovery code is incorrect or no longer valid.'
                : 'The current password is incorrect.';
        }
        if (http_response_code() !== 429) {
            http_response_code(422);
        }
    }
}
$page_title = $titles[$mode];
require __DIR__ . '/../../includes/header.php';
?>
<main class="container my-5">
    <section class="mx-auto bg-white rounded-4 border p-4 p-md-5" style="max-width:34rem">
        <i class="bi bi-shield-lock text-brand fs-2" aria-hidden="true"></i>
        <h1 class="h3 fw-bold mt-2 mb-3"><?= auth_escape($page_title) ?></h1>
        <?php if ($mode === 'saved'): ?>
            <p role="status"><?= auth_escape($message) ?></p>
            <p class="p-3 rounded bg-light border font-monospace fw-bold text-brand text-break user-select-all"><?= auth_escape($code) ?></p>
            <p>Save this code in a password manager now. You can use it once with your email to reset your password.
                It will not be shown again. Any previous code has expired.</p>
            <a class="btn btn-brand w-100" href="<?= $back ?>"><?= $user ? 'Back to my profile' : 'Continue to sign in' ?></a>
        <?php else: ?>
            <?php require __DIR__ . '/form_errors.php'; ?>
            <form method="post" action="security.php?mode=<?= $mode ?>">
                <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                <?php if ($mode === 'forgot'): ?>
                    <p>Enter your saved recovery code. If you still know your password, sign in and get a code in My Profile.</p>
                    <label for="email" class="form-label">Email address</label>
                    <input class="form-control mb-3" id="email" name="email" type="email" maxlength="100" autocomplete="username" value="<?= auth_escape($email) ?>" required>
                    <label for="recovery_code" class="form-label">One-time recovery code</label>
                    <input class="form-control mb-3" id="recovery_code" name="recovery_code" type="password" maxlength="64" autocomplete="off" required>
                <?php else: ?>
                    <p><?= $mode === 'code' ? 'Your old code will stop working. Your password will stay the same.' : 'You will get a new recovery code and need to sign in again on all devices.' ?></p>
                    <label for="current_password" class="form-label">Current password</label>
                    <input class="form-control mb-3" id="current_password" name="current_password" type="password" maxlength="72" autocomplete="current-password" required>
                <?php endif; ?>
                <?php if ($mode !== 'code') require __DIR__ . '/new_password_fields.php'; ?>
                <button class="btn btn-brand w-100" type="submit"><?= auth_escape($page_title) ?></button>
            </form>
            <a class="d-inline-block mt-3 text-brand" href="<?= $back ?>"><?= $user ? 'Back to my profile' : 'Back to sign in' ?></a>
        <?php endif; ?>
    </section>
</main>
<?php require __DIR__ . '/../../includes/footer.php'; ?>
