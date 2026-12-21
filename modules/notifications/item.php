<?php
// Check the display context before rendering one message.
if (empty($show_notifications) || !isset($notification)) {
    return;
}
[$notification_title, $notification_body, $notification_icon] = ORDER_NOTIFICATION_TYPES[$notification['event_type']];
?>
<form method="post" action="<?= auth_escape($notifications_url) ?>">
    <input type="hidden" name="csrf_token" value="<?= auth_escape(auth_csrf_token()) ?>">
    <button type="submit" name="open" value="<?= (int) $notification['notification_id'] ?>"
            class="notification-item<?= $notification['read_at'] === null ? ' notification-item-unread' : '' ?>">
        <span class="notification-icon" aria-hidden="true"><i class="bi bi-<?= $notification_icon ?>"></i></span>
        <span class="notification-content">
            <strong><?= auth_escape($notification_title) ?></strong>
            <?php if ($notification['read_at'] === null): ?>
                <span class="notification-dot" aria-hidden="true"></span><span class="visually-hidden">Unread</span>
            <?php endif; ?>
            <span class="notification-order">Order <?= auth_escape($notification['order_number']) ?></span>
            <?php if (!empty($notification_show_body)): ?>
                <span><?= auth_escape($notification_body) ?></span>
            <?php endif; ?>
            <time datetime="<?= auth_escape(str_replace(' ', 'T', $notification['created_at'])) ?>">
                <?= auth_escape(date('j M Y, g:i a', strtotime($notification['created_at']))) ?>
            </time>
        </span>
    </button>
</form>
