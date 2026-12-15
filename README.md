# SarawakMart

SarawakMart is a university e-commerce project for Sarawak handicrafts. The storefront and Admin Portal run on PHP and MySQL/MariaDB with Bootstrap. Local Admin acceptance passed. Checkout, simulated payment and order history are pending manual verification. See [implementation and migration notes](PURCHASE.md) and [manual cases](MANUAL-QA.md).

## Run locally with XAMPP

1. Put the project in `htdocs/sarawak-crafts`. Start Apache and MySQL in the XAMPP Control Panel.
2. Open `http://localhost/phpmyadmin/` and import `database/schema.sql`. This creates the `sarawak_crafts` database. To populate the catalog, select that database and import `database/seed.sql` once.
3. Open `http://localhost/sarawak-crafts/` and use **Account → Register**. New accounts are saved in the local `sarawak_crafts.users` table, which you can browse in phpMyAdmin.

The defaults use MySQL on `127.0.0.1`, port `3306` or `3307`, with XAMPP's default `root` account. If your local MySQL credentials or port differ, copy `config/db.example.php` to `config/db.local.php` and fill in your local settings. Accounts registered on the hosted site are stored in its separate database.

For an existing installation, import `database/migrations/007_notifications.sql` into the existing database before deploying the notification code. Fresh installations get the table from `database/schema.sql`. Signed-in members and admins each see only their own order notifications in the storefront. Guests skip notification queries. Without migration 007 the inbox is disabled and order updates are not recorded as notifications. Only new updates after import appear in the inbox.
Use PHP 8.1 or newer with PDO MySQL, Fileinfo and Mbstring. Local checks used PHP 8.2.12. Image upload also needs a writable product image directory.

## Administrator guide

Sign in with an approved Admin account and choose **Admin Dashboard** from the storefront account menu. The direct local entry is [Admin Dashboard](http://localhost/sarawak-crafts/modules/admin_dashboard/index.php). Public registration creates Member accounts.

| Area | Common tasks |
| --- | --- |
| Dashboard | Filter orders by placement date and status, review completed revenue, stock alerts, recent orders and best sellers. |
| Products and Categories | Create a category, add a draft product, preview it, then publish. Update categories and remove unused ones. Orders and carts protect referenced products from permanent deletion. |
| Inventory | Use Set, Add or Reduce. Low stock means 1–5 units. Zero means out of stock. |
| Orders | Filter orders, open the detail, review stored amounts, update tracking or internal notes, and print. Advance only through available status actions. |
| Members | Search members, review their order history, and confirm suspension or reactivate. Orders remain available in the Admin Portal after suspension. |
| Media | Select a product, choose an image and preview it before saving. Use **Unused Images** for safe cleanup. |
| Reports | Choose Sales, Orders or Inventory, apply the relevant filter, then export CSV or print. |

## Assignment demonstration checklist

Use a disposable database with a name starting with `sarawak_qa_`. Edit the database name in a copy of `database/schema.sql` before importing it, optionally import `database/seed.sql` in that selected schema, and import [Phase 9 sample data](database/testing/phase09_sample_data.sql). Point the QA site's private database config to that copy. Use an authorized test Admin and register a separate test member for interactive sign-in. The sample account rows have unusable passwords.

To create a test Admin in your own disposable database, first register a new account. In phpMyAdmin select that database, find the newly registered row by its unique email, and change only that row's `role` to `admin`. Sign out and back in. Keep demo seeds and fixtures out of the hosted production database.

1. Show guest redirection, then sign in as Admin and open the mobile navigation.
2. Add a draft product with an image, preview it, publish it and find it on the storefront. Use a test product for destructive operations.
3. Show stock at 5 and 0 units. Add an in-stock published product to a member cart, then unpublish it and verify the cart shows the restriction.
4. Open `QA-RESTORE` and cancel it. Verify the Low Stock sample product receives two units once. Use `QA-UNKNOWN-STOCK` to demonstrate blocked cancellation.
5. Show Member suspension and reactivation, image download and protected deletion, and the Sales CSV and print views.
6. Filter Sales from 2026-02-28 to 2026-03-02 in the sample dataset. Expect RM 215.50 revenue from two completed orders. The paid but cancelled RM 900.00 order is excluded.

## Deploy to InfinityFree

- Production release is blocked until Checkout, payment, automatic stock deduction and a hosted smoke test pass. For an approved release, the workflow publishes the upstream `kwsiewung/sarawak-crafts` repository. It runs on pushes to upstream `main` and can also be started manually there. A merge or push to `main` can therefore publish automatically.
- In the upstream repository's GitHub Actions secrets, set `FTP_SERVER`, `FTP_USERNAME`, and `FTP_PASSWORD` to the values for the InfinityFree FTP account. If the upload reports `530 Login authentication failed`, verify those credentials in the InfinityFree control panel before rerunning the workflow.
- Publish into the site's document root. Keep `config/db.local.php` there with the values assigned by the host. Use [db.example.php](config/db.example.php) for the structure. The workflow excludes the private config and does not stage `config/dbcopy.php`. Keep private backups outside the web root. [InfinityFree MySQL configuration](https://forum.infinityfree.com/t/common-mysql-connection-errors/49338/1)
- For a fresh hosted database, create and select it in the hosting control panel. Import the table definitions from `database/schema.sql`, omitting its initial `CREATE DATABASE` and `USE` statements. Provision the hosted Admin separately using approved account data.
- For an existing database, back up the database and check `SHOW COLUMNS FROM orders` in phpMyAdmin. Confirm the status allows `Shipped` and the table has `tracking_number` and `admin_notes`. If only `inventory_state` is missing, apply [migration 005](database/migrations/005_order_inventory_state.sql) once to a backup copy before scheduling it for the target. The migration changes the table structure and may lock it during execution. Existing stock history remains unknown. Backfill only from authoritative deduction records. If rolling back the application, keep the added column and its restoration history.
- Back up `assets/uploads/products/` separately before release. The FTP workflow excludes all `uploads/`, so provision checked-in sample images separately on a fresh host. Copy only the missing repository-managed images. Keep deployed runtime files and the writable `assets/uploads/products/runtime/` directory intact. The application defaults to a 5 MiB image cap, also bounded by PHP settings. Confirm actual upload permissions and limits on the target. [InfinityFree file and upload limits](https://forum.infinityfree.com/t/file-size-and-upload-limits/49308)

After an approved deployment, smoke-test the homepage and one product image, guest redirection, Admin sign-in and all sidebar links. Check a filtered CSV export and one small upload and replacement in an isolated staging site. The hosted database, FTP credentials and upload behavior still require on-host verification.

## Current limitations

- Checkout requires the inventory and delivery fields in migrations 005 and 006. Admin cancellation restores stock only for orders with verified deducted inventory and an eligible payment state.
- Sales use completed orders and the date the order was placed. Category reports use current product assignments because historical category snapshots are unavailable.
- Local database rows and uploaded images are separate from their hosted counterparts.
