<?php

$page_title = "Home";
$module_css = "catalog.css";
$module_js = "catalog.js";

require_once __DIR__ . "/../../config/db.php";
require_once __DIR__ . "/../../includes/header.php";

// Map Bootstrap icons to category names (fallback icon if a new category is added)
$category_icons = [
    "Pua Kumbu" => "bi-grid-3x3-gap",
    "Beadwork" => "bi-gem",
    "Wood Carvings" => "bi-tree",
    "Pottery" => "bi-cup-hot"
];

// Fetch categories from database
$cat_stmt = $pdo->prepare("
    SELECT category_id, category_name
    FROM categories
    ORDER BY category_name ASC
");
$cat_stmt->execute();
$categories = $cat_stmt->fetchAll(PDO::FETCH_ASSOC);

// Fetch products with their category name from database
$prod_stmt = $pdo->prepare("
    SELECT p.product_id, p.product_name, p.price, p.stock_quantity, p.image_path, p.is_available, c.category_name
    FROM products p
    JOIN categories c ON p.category_id = c.category_id
    ORDER BY p.created_at DESC
");
$prod_stmt->execute();
$products = $prod_stmt->fetchAll(PDO::FETCH_ASSOC);

?>

<main class="container catalog-home my-4">

    <!-- ==================== HERO SECTION ==================== -->

    <section class="catalog-hero">

        <div class="row align-items-center">

            <div class="col-lg-7">

                <p class="hero-label">
                    Discover the Heritage of Sarawak
                </p>

                <h1 class="hero-title">
                    Discover Sarawak.<br>
                    Celebrate Local.
                </h1>

                <p class="hero-description">
                    Explore unique handicrafts, traditional
                    artistry and locally inspired creations
                    from the Land of the Hornbills.
                </p>

                <a href="#featured-products"
                   class="btn btn-accent">

                    Explore Collection

                    <i class="bi bi-arrow-right ms-2"></i>

                </a>

            </div>

            <div class="col-lg-5">

                <div class="hero-visual">

                    <i class="bi bi-basket"></i>

                </div>

            </div>

        </div>

    </section>


    <!-- ==================== CATEGORIES ==================== -->

    <section id="categories" class="catalog-section">

        <div class="section-heading">

            <h2>Shop by Category</h2>

            <p>
                Explore the diversity of Sarawak craftsmanship.
            </p>

        </div>

        <div class="row g-3">

            <?php foreach ($categories as $category): ?>
                <?php
                    $icon = $category_icons[$category["category_name"]] ?? "bi-tag";
                ?>

                <div class="col-6 col-md-3">

                    <button type="button" class="category-card w-100" aria-pressed="false"
                        data-category="<?php echo htmlspecialchars($category["category_name"]); ?>">

                        <div class="category-icon">

                            <i class="bi <?php echo htmlspecialchars($icon); ?>"></i>

                        </div>

                        <h5>
                            <?php echo htmlspecialchars($category["category_name"]); ?>
                        </h5>

                    </button>

                </div>

            <?php endforeach; ?>

        </div>

    </section>


    <!-- ==================== FEATURED PRODUCTS ==================== -->

    <section id="featured-products" class="catalog-section">

        <div class="section-heading">

            <h2>Featured Products</h2>

            <p>
                Discover our collection of Sarawak-inspired crafts.
            </p>

        </div>

        <!-- Product Filter Toolbar -->
        <div class="catalog-toolbar">

            <p id="productCount"
               class="mb-0 text-muted"
               aria-live="polite">
                <?php echo count($products); ?> products found
            </p>

            <button type="button"
                    id="showAllProducts"
                    class="btn btn-outline-dark btn-sm">
                <i class="bi bi-arrow-clockwise me-1"></i>
                Show All Products
            </button>
        </div>
        

        <div class="row g-4">

            <?php foreach ($products as $product): ?>
                <?php
                    $is_out_of_stock = ($product["stock_quantity"] <= 0 || !$product["is_available"]);
                ?>

                <div class="col-6 col-lg-3 product-item"
                     data-name="<?php echo htmlspecialchars($product["product_name"]); ?>"
                     data-category="<?php echo htmlspecialchars($product["category_name"]); ?>">

                    <article class="product-card">

                        <!-- Product Image -->
                        <div class="product-image">
                            <?php if (!empty($product["image_path"])): ?>
                                <img src="<?php echo htmlspecialchars($product["image_path"]); ?>"
                                     alt="<?php echo htmlspecialchars($product["product_name"]); ?>"
                                     class="img-fluid w-100 h-100 object-fit-cover">
                            <?php else: ?>
                                <i class="bi bi-image"></i>
                            <?php endif; ?>
                        </div>

                        <div class="product-info">

                            <span class="product-category">
                                <?php echo htmlspecialchars($product["category_name"]); ?>
                            </span>

                            <h3 class="product-name">
                                <?php echo htmlspecialchars($product["product_name"]); ?>
                            </h3>

                            <p class="product-price">
                                RM <?php echo number_format((float)$product["price"], 2); ?>
                            </p>

                            <?php if ($is_out_of_stock): ?>
                                <span class="badge bg-secondary mb-2">Out of Stock</span>
                            <?php endif; ?>

                            <a href="modules/catalog/product_detail.php?product_id=<?php echo (int)$product["product_id"]; ?>"
                               class="btn btn-brand w-100">
                                View Product
                            </a>

                        </div>

                    </article>

                </div>

            <?php endforeach; ?>

        </div>

        <!-- No Products Found -->
        <div id="emptyState" class="catalog-empty mt-4 d-none">

            <i class="bi bi-search"></i>

            <h3>No products found</h3>

            <p>
                Try a different keyword or select another category.
            </p>

        </div>

    </section>


    <!-- ==================== ABOUT SECTION ==================== -->

    <section id="about" class="catalog-about">

        <p class="about-label">
            Our Story
        </p>

        <h2>
            Connecting Culture and Commerce
        </h2>

        <p class="about-description">
            SarawakMart is a proposed online marketplace
            dedicated to showcasing the richness of Sarawak's
            cultural heritage and locally produced goods.
            Our goal is to connect local craftsmanship with
            customers beyond geographical boundaries.
        </p>

        <p class="about-tagline">
            Local Products, Global Opportunities.
        </p>

    </section>

</main>

<?php

require_once __DIR__ . "/../../includes/footer.php";

?>