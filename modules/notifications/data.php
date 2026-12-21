<?php

// Map each event to the title, message and icon shown to the user.
const ORDER_NOTIFICATION_TYPES = [
    'Confirmed' => ['Order confirmed', 'Your order has been placed successfully.', 'bag-check'],
    'Processing' => ['Order is being prepared', 'We are getting your items ready for shipment.', 'box-seam'],
    'Shipped' => ['Order shipped', 'Your package is on its way.', 'truck'],
    'Completed' => ['Order completed', 'Your order has been marked as complete.', 'check-circle'],
    'Cancelled' => ['Order cancelled', 'Your order has been cancelled.', 'x-circle'],
    'Tracking' => ['Tracking number updated', 'Open your order to see the latest tracking number.', 'geo-alt'],
];

// Existing installations may not have applied migration 007 yet.
function notification_available(PDO $pdo): bool
{
    static $available = null;
    if ($available === null) {
        try {
            $pdo->query('SELECT notification_id FROM notifications LIMIT 0');
            $available = true;
        } catch (PDOException $error) {
            if (($error->errorInfo[1] ?? null) !== 1146) {
                throw $error;
            }
            $available = false;
        }
    }
    return $available;
}

// Save the order event for its recipient so it appears in their inbox.
function notification_record(PDO $pdo, int $user_id, int $order_id, string $event): void
{
    if (!notification_available($pdo)) {
        return;
    }
    $pdo->prepare('INSERT INTO notifications (user_id, order_id, event_type) VALUES (?, ?, ?)')
        ->execute([$user_id, $order_id, $event]);
}

// Count only this user's unread messages for the bell badge.
function notification_unread_count(PDO $pdo, int $user_id): int
{
    $query = $pdo->prepare('SELECT COUNT(*) FROM notifications WHERE user_id = ? AND read_at IS NULL');
    $query->execute([$user_id]);
    return (int) $query->fetchColumn();
}

// Fetch a limited set of messages for the preview or inbox.
function notification_list(PDO $pdo, int $user_id, bool $unread, int $limit, int $before = 0): array
{
    $sql = 'SELECT n.notification_id, n.event_type, n.created_at, n.read_at, o.order_number
            FROM notifications n JOIN orders o ON o.order_id = n.order_id
            WHERE n.user_id = ?';
    $parameters = [$user_id];
    if ($unread) {
        $sql .= ' AND n.read_at IS NULL';
    }
    if ($before > 0) {
        $sql .= ' AND n.notification_id < ?';
        $parameters[] = $before;
    }
    $query = $pdo->prepare($sql . ' ORDER BY n.notification_id DESC LIMIT ' . $limit);
    $query->execute($parameters);
    return $query->fetchAll();
}
