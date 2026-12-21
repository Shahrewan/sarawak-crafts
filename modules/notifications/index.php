<?php

require_once __DIR__ . '/../auth/auth.php';
require_once __DIR__ . '/data.php';

// Allow signed-in members and admins to open their own inbox.
$user = auth_require_role('member', 'admin');
header('Cache-Control: no-store');
$is_post = auth_form_is_post();
$pdo = auth_db();
if (!notification_available($pdo)) {
    auth_shop_error(503, 'Notifications are temporarily unavailable. You can still check My Orders.');
}
$user_id = (int) $user['user_id'];
$path = 'modules/notifications/index.php';
$unread = ($_GET['filter'] ?? '') === 'unread';
$before = filter_var($_GET['before'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]) ?: 0;

// Handle read requests using the signed-in user's ID.
if ($is_post) {
    if (auth_post_string('action') === 'read_all') {
        $pdo->prepare('UPDATE notifications SET read_at = CURRENT_TIMESTAMP WHERE user_id = ? AND read_at IS NULL')
            ->execute([$user_id]);
        auth_redirect($path . ($unread ? '?filter=unread' : ''));
    }

    $id = filter_var(auth_post_string('open'), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
    $query = $pdo->prepare('SELECT order_id FROM notifications WHERE notification_id = ? AND user_id = ?');
    $query->execute([$id ?: 0, $user_id]);
    $order_id = $query->fetchColumn();
    if ($order_id === false) {
        http_response_code(404);
        exit('Notification not found.');
    }

    $pdo->prepare('UPDATE notifications SET read_at = CURRENT_TIMESTAMP
                   WHERE notification_id = ? AND user_id = ? AND read_at IS NULL')
        ->execute([$id, $user_id]);
    auth_redirect('modules/checkout/index.php?order=' . $order_id);
}

$notifications = notification_list($pdo, $user_id, $unread, 21, $before);
$has_more = count($notifications) > 20;
if ($has_more) {
    array_pop($notifications);
}
$page_title = 'Notifications';
require __DIR__ . '/../../includes/header.php';
?>
<main class="container notification-inbox py-4 py-md-5">
    <h1 class="mb-3">Notifications</h1>
    <div class="notification-inbox-card">
        <div class="notification-toolbar">
            <nav class="nav nav-pills" aria-label="Filter notifications">
                <a class="nav-link<?= $unread ? '' : ' active' ?>" <?= $unread ? '' : 'aria-current="page"' ?>
                   href="<?= auth_escape($notifications_url) ?>">All</a>
                <a class="nav-link<?= $unread ? ' active' : '' ?>" <?= $unread ? 'aria-current="page"' : '' ?>
                   href="<?= auth_escape($notifications_url) ?>?filter=unread">Unread (<?= $notification_count ?>)</a>
            </nav>
            <?php if ($notification_count > 0): ?>
                <form method="post" action="<?= auth_escape($notifications_url . ($unread ? '?filter=unread' : '')) ?>">
                    <input type="hidden" name="csrf_token" value="<?= auth_escape(auth_csrf_token()) ?>">
                    <button class="btn btn-sm btn-outline-dark" type="submit" name="action" value="read_all">
                        <i class="bi bi-check2-all" aria-hidden="true"></i> Mark all as read
                    </button>
                </form>
            <?php endif; ?>
        </div>
        <?php if (!$notifications): ?>
            <p class="notification-empty">
                <i class="bi bi-bell-slash" aria-hidden="true"></i>
                <?= $unread ? 'You have no unread notifications.' : ($before ? 'No older notifications.' : 'Order updates will appear here.') ?>
            </p>
        <?php else: ?>
            <?php $notification_show_body = true; ?>
            <?php foreach ($notifications as $notification): ?>
                <?php require __DIR__ . '/item.php'; ?>
            <?php endforeach; ?>
        <?php endif; ?>
        <?php if ($before || $has_more): ?>
            <div class="notification-toolbar">
                <?php if ($before): ?>
                    <a href="<?= auth_escape($notifications_url . ($unread ? '?filter=unread' : '')) ?>">Latest notifications</a>
                <?php endif; ?>
                <?php if ($has_more): ?>
                    <a class="ms-auto" href="<?= auth_escape($notifications_url . '?' . http_build_query([
                        'filter' => $unread ? 'unread' : 'all',
                        'before' => end($notifications)['notification_id'],
                    ])) ?>">Older notifications <i class="bi bi-arrow-right" aria-hidden="true"></i></a>
                <?php endif; ?>
            </div>
        <?php endif; ?>
    </div>
</main>
<?php require __DIR__ . '/../../includes/footer.php'; ?>
