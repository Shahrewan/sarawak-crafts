<?php

// Set the page title and stylesheet before loading the shared header.
$page_title = "About Us";
$module_css = "about.css";

require_once __DIR__ . "/config/db.php";
require_once __DIR__ . "/includes/header.php";

?>
<main class="container about-page">
    <section id="story" class="about-story" aria-labelledby="about-title">
        <div class="about-brand">
            <img src="<?= htmlspecialchars($base_url) ?>assets/images/brand/logo-icon.png"
                 width="813" height="681" alt="">
            <h1 id="about-title">
                <span class="visually-hidden">About </span>
                <img src="<?= htmlspecialchars($base_url) ?>assets/images/brand/logo-withoutSlogan.png"
                     width="1142" height="149" alt="SarawakMart">
            </h1>
            <p>Local Products, Global Opportunities.</p>
        </div>
        <div class="about-purpose">
            <h2>Why we built SarawakMart</h2>
            <p>We want people to discover products from Sarawak wherever they live.
                Our goal is to make each step clear, from finding a local product to
                checking delivery costs and following an order.</p>
            <p>We built SarawakMart as a university group project to learn how an online
                shop works for both customers and the team managing stock and orders.</p>
        </div>
    </section>

    <section class="about-features" aria-labelledby="features-title">
        <div class="about-heading">
            <h2 id="features-title">What you can do here</h2>
            <a class="btn btn-brand" href="<?= htmlspecialchars($shop_url) ?>">Browse products</a>
        </div>
        <div class="row g-4">
            <div class="col-md-4">
                <h3><i class="bi bi-search" aria-hidden="true"></i>Explore freely</h3>
                <p>Search by name or browse categories without signing in.</p>
            </div>
            <div class="col-md-4">
                <h3><i class="bi bi-cart3" aria-hidden="true"></i>Review your total</h3>
                <p>Compare delivery fees and see your full total before placing an order.</p>
            </div>
            <div class="col-md-4">
                <h3><i class="bi bi-receipt" aria-hidden="true"></i>Follow your orders</h3>
                <p>Open My Orders to check progress, revisit past purchases or print a receipt.</p>
            </div>
        </div>
        <p class="about-note"><i class="bi bi-info-circle" aria-hidden="true"></i>
            Payments and deliveries are simulated for this university project.</p>
    </section>
</main>

<?php require_once __DIR__ . "/includes/footer.php"; ?>
