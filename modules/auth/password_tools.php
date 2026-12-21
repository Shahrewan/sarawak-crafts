<?php
require_once __DIR__ . '/profile_validation.php';

function auth_recovery_ready(PDO $db): bool
{
    try {
        $db->query('SELECT recovery_code_hash FROM users LIMIT 0');
        return true;
    } catch (PDOException $error) {
        if (($error->errorInfo[1] ?? null) !== 1054) {
            throw $error;
        }
        error_log('Password recovery requires migration 008.');
        return false;
    }
}

// Generate a recovery code for the account owner to keep.
function auth_new_code(): string
{
    return implode('-', str_split(strtoupper(bin2hex(random_bytes(16))), 4));
}

// Store a hash so the original recovery code is not saved as plain text.
function auth_code_hash(string $code): string
{
    return hash('sha256', strtoupper(str_replace(['-', ' '], '', trim($code))));
}

function auth_show_code(string $code, string $message): never
{
    auth_regenerate_session();
    unset($_SESSION['csrf_token'], $_SESSION['security_attempts']);
    $_SESSION['code_receipt'] = [$code, $message];
    auth_redirect('modules/auth/security.php?mode=saved');
}

// Match the credential again in the UPDATE so concurrent requests cannot reuse it.
function auth_update_security(PDO $db, string $mode, ?array $user, string $password): ?string
{
    $code = auth_new_code();
    $params = [auth_code_hash($code)];
    $set = 'recovery_code_hash = ?';
    if ($mode !== 'code') {
        $set .= ', password_hash = ?';
        $params[] = password_hash($password, PASSWORD_BCRYPT);
    }
    if ($mode === 'forgot') {
        $where = 'email = ? AND recovery_code_hash = ?';
        $params[] = strtolower(trim(auth_post_string('email')));
        $params[] = auth_code_hash(auth_post_string('recovery_code'));
    } else {
        $query = $db->prepare("SELECT password_hash FROM users WHERE user_id = ? AND status = 'active'");
        $query->execute([$user['user_id']]);
        $hash = $query->fetchColumn();
        $current = auth_post_string('current_password');
        if (!$hash || strlen($current) > 72 || str_contains($current, chr(0)) || !password_verify($current, $hash)) {
            return null;
        }
        $where = 'user_id = ? AND BINARY password_hash = ?';
        $params[] = $user['user_id'];
        $params[] = $hash;
    }
    $update = $db->prepare("UPDATE users SET $set WHERE status = 'active' AND $where");
    $update->execute($params);
    return $update->rowCount() === 1 ? $code : null;
}
