<?php

require_once '../../config/db.php';

$cart_item_id = $_POST['cart_item_id'];

$stmt = $pdo->prepare("
    DELETE FROM cart_items
    WHERE cart_item_id = ?
");

$stmt->execute([$cart_item_id]);

header("Location: index.php");
exit();