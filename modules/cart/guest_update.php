<?php
require_once __DIR__ . '/../auth/auth.php';
// Legacy forms can no longer change session carts.
auth_shopper('cart');
auth_redirect('modules/cart/index.php');
