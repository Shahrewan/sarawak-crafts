<?php
// Skip the dropdown when notifications are disabled for this visitor.
if (empty($show_notifications)) {
    return;
}
?>
<div class="dropdown notification-dropdown">
    <button type="button" class="btn btn-outline-dark position-relative" id="notificationBell"
            data-bs-toggle="dropdown" aria-expanded="false"
            aria-label="Notifications<?= $notification_count ? ', ' . $notification_count . ' unread' : '' ?>">
        <i class="bi bi-bell" aria-hidden="true"></i>
        <?php if ($notification_count > 0): ?>
            <span class="notification-badge" aria-hidden="true"><?= $notification_count > 99 ? '99+' : $notification_count ?></span>
        <?php endif; ?>
    </button>
    <section class="dropdown-menu dropdown-menu-lg-end notification-menu p-0"
             aria-labelledby="notificationBell">
        <div class="notification-toolbar">
            <h2 class="h6 mb-0">Notifications</h2>
            <?php if ($notification_count > 0): ?>
                <span class="small text-muted"><?= $notification_count ?> unread</span>
            <?php endif; ?>
        </div>
        <?php $recent_notifications = notification_list(auth_db(), (int) $account_user['user_id'], false, 4); ?>
        <?php if ($recent_notifications): ?>
            <?php foreach ($recent_notifications as $notification): ?>
                <?php require __DIR__ . '/item.php'; ?>
            <?php endforeach; ?>
        <?php else: ?>
            <p class="notification-empty">Order updates will appear here.</p>
        <?php endif; ?>
        <a class="notification-footer" href="<?= auth_escape($notifications_url) ?>">View all notifications</a>
    </section>
</div>
