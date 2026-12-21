<?php

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/password_tools.php';

$is_post = auth_form_is_post();
if (auth_current_user() !== null) {
    auth_redirect('modules/auth/profile.php');
}

$values = [];
$errors = [];
// Validate the submitted details before creating an account.
if ($is_post) {
    $values = auth_profile_input();
    $errors = auth_validate_profile($values);
    $submitted_password = auth_post_string('password');

    if (!auth_valid_new_password($submitted_password)) {
        $errors[] = PASSWORD_GUIDE;
    }
    if ($submitted_password !== auth_post_string('confirm_password')) {
        $errors[] = 'The passwords must match.';
    }

    if (!$errors) {
        try {
            $db = auth_db();
            $params = $values + ['role' => 'member', 'password_hash' => password_hash($submitted_password, PASSWORD_BCRYPT)];
            if (auth_recovery_ready($db)) {
                $code = auth_new_code();
                $params['recovery_code_hash'] = auth_code_hash($code);
            }
            // Keys come only from the fixed profile field list and server-generated hashes.
            $fields = array_keys($params);
            $statement = $db->prepare('INSERT INTO users (' . implode(', ', $fields)
                . ') VALUES (:' . implode(', :', $fields) . ')');
            $statement->execute($params);
            $_SESSION['registration_complete'] = true;
            if (isset($code)) {
                auth_show_code($code, 'Account created.');
            }
            auth_redirect('modules/auth/login.php');
        } catch (PDOException $error) {
            if (!auth_is_duplicate($error)) {
                throw $error;
            }
            $errors[] = 'An account already uses that email address.';
        }
    }
    http_response_code(422);
}

$page_title = 'Create Account';
require __DIR__ . '/../../includes/header.php';
?>

<main class="container my-4">
    <div class="card mx-auto" style="max-width: 38rem">
        <div class="card-body p-4">
            <h1 class="h3 mb-3">Create Account</h1>
            <?php require __DIR__ . '/form_errors.php'; ?>
            <form id="registration-form" method="post" action="register.php">
                <input type="hidden" name="csrf_token" value="<?= auth_csrf_token() ?>">
                <?php require __DIR__ . '/profile_fields.php'; ?>
                <?php require __DIR__ . '/new_password_fields.php'; ?>
                <button class="btn btn-brand" type="submit">Create Account</button>
            </form>
            <p class="mt-3 mb-0"><a href="login.php">Sign in</a></p>
        </div>
    </div>
</main>
<?php require __DIR__ . '/../../includes/footer.php'; ?>
