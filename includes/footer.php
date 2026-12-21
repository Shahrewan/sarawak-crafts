<?php
// Detect subfolder automatically if $base_url is missing or just "/"
// Build links that work from both the home page and nested modules.
$script_dir = str_replace("\\", "/", dirname($_SERVER["SCRIPT_NAME"] ?? "/"));
$project_prefix = preg_replace("#/(modules|admin|auth|cart|catalog|checkout|includes|config|database).*$#", "", $script_dir);
$project_prefix = ($project_prefix === "" || $project_prefix === "/") ? "/" : rtrim($project_prefix, "/") . "/";

if (!empty($base_url) && rtrim($base_url, "/") !== "") {
    $footer_base_url = rtrim($base_url, "/") . "/";
    if ($footer_base_url === "/" && $project_prefix !== "/") {
        $footer_base_url = $project_prefix;
    }
} else {
    $footer_base_url = $project_prefix;
}

$footer_home_url = $home_url ?? ($footer_base_url . "index.php");
$footer_shop_url = $shop_url ?? ($footer_base_url . "modules/catalog/index.php");
$footer_categories_url = $categories_url ?? ($footer_base_url . "modules/catalog/categories.php");
$footer_about_url = $about_url ?? ($footer_base_url . "about.php");
?>

<footer class="site-footer mt-auto py-4">
    <div class="container d-flex flex-wrap align-items-center justify-content-between gap-3">
        <span class="site-footer-brand">SarawakMart</span>
        <nav aria-label="Footer" class="d-flex flex-wrap gap-3 small">
            <a class="text-light" href="<?= htmlspecialchars($footer_home_url) ?>">Home</a>
            <a class="text-light" href="<?= htmlspecialchars($footer_categories_url) ?>">Categories</a>
            <a class="text-light" href="<?= htmlspecialchars($footer_shop_url) ?>">Shop All</a>
            <a class="text-light" href="<?= htmlspecialchars($footer_about_url) ?>">About Us</a>
            <a class="text-light" href="<?= htmlspecialchars($footer_base_url) ?>modules/auth/profile.php">My Account</a>
            <a class="text-light" href="<?= htmlspecialchars($footer_base_url) ?>modules/cart/index.php">Cart</a>
        </nav>
    </div>
</footer>

<!-- Bootstrap JavaScript -->
<script src="<?= htmlspecialchars($footer_base_url) ?>assets/vendor/bootstrap/dist/js/bootstrap.bundle.min.js"></script>

<?php if (!empty($module_js) && $module_js === 'dashboard.js'): ?>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.7/dist/chart.umd.min.js"></script>
<?php endif; ?>

<!-- Module Specific JavaScript -->
<?php if (!empty($module_js)): ?>
    <script src="<?= htmlspecialchars($footer_base_url) ?>assets/js/<?= htmlspecialchars($module_js) ?>"></script>
<?php endif; ?>

</body>
</html>
