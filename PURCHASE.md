# SarawakMart purchasing handover

## A–D. Static audit, access policy and implementation

Branch AdminDashboard. Inspection only. No PHP execution, browser, lint, migration, email, Git synchronization or deployment. Prior README acceptance statements predate this change.

| Area | Before | After | Status |
|---|---|---|---|
| Home, catalog, categories, sorting, search, detail, informational pages | Public | Public browsing retained | Existing — Preserved |
| Registration, password hashing, active account check, profile, logout | Present | Same session and existing registration-to-login flow | Existing — Preserved |
| Guest cart | Session mutations allowed | Protected cart and expiring add intent | Updated — Not Tested |
| Login destinations | Member checkout or profile | Allowlisted add, cart, checkout, orders, admin dashboard, default profile | Updated — Not Tested |
| Member and admin shopping | Admin explicitly blocked in checkout and payment | Active member/admin guard on shopping, admin management guard unchanged | Updated — Not Tested |
| Cart quantity, removal, header | Existing AJAX and inventory checks | Shared addition, JSON errors and count integration | Updated — Not Tested |
| Delivery and review | Existing checkout despite older SPEC | Editable delivery snapshot, email and unit price, server totals, schema check | Updated — Not Tested |
| Payment and stock | Success only | Simulated success, failure, pay later and retry under locks | Updated — Not Tested |
| Confirmation, purchase history, status counts, tracking and receipts | Partial summary, no personal history | Owner-scoped list, detail, timeline and paid print view | Implemented — Not Tested |
| Cancellation | Admin only | Customer eligibility and shared locked stock restoration | Updated — Not Tested |
| Admin orders and audit | Search, dates, status, metadata, audit present | Payment filter, recipient, reference and guarded advancement, existing admin status audit | Updated — Not Tested |
| Dashboard and reports | Completed status only | Paid completed sales and additional status counts | Updated — Not Tested |
| Storefront UX | Shared Bootstrap theme | Responsive order layout, focus, print and contextual notices | Updated — Not Tested |
| Notification delivery | No configured transport identified | Optional post-commit PHP mail | Requires Manual Configuration |
| Order schema on older databases | Four missing columns in prior CLI inspection | Check actual web database before import | Requires Database Migration if absent |
| Real refunds and payments | Unsupported | Outside simulated scope | Blocked |

The two causes are distinct. modules/checkout/index.php and payment.php rejected every role except member. Login also limited checkout continuation to member. A shopper who reached review and returned with the generic payment warning instead entered the PDO exception branch. Earlier Apache logs recorded SQLSTATE 42S22 (unknown column). A CLI connection lacked four columns required by INSERT. config/db.php chooses local defaults based on HTTP_HOST, so the exact browser database needs separate confirmation. Checkout now checks the required columns before accepting orders. Missing schema produces a service notice and server log, not an automatic schema update.

One pending add per session, latest selection wins. Only product ID and quantity from a CSRF-protected request are stored for 15 minutes. The return path is built from the integer ID. Continue browsing clears the intent. Registration keeps it through login. Successful login renews the session, merges legacy guest data, consumes the intent and rechecks price, publication and aggregate stock under lock. Visiting another protected destination supersedes this intent. Admin remains admin. Management and personal orders have different guards. No arbitrary return URL is accepted. Admin deep links resume at dashboard, personal deep links at history.

## E. File map

New files include this report, MANUAL-QA.md, modules/cart/add_item.php (shared locked addition), modules/orders/actions.php (payment and cancellation), modules/orders/index.php (history, details, confirmation and receipt), assets/css/modules/orders.css (layout and print). No deletions.

Modified files by purpose

- modules/auth/auth.php and login.php handle session, JSON, intent and role checks. includes/header.php adds My Orders and authenticated counts.
- modules/cart/{add,guest_update,index,remove,update}.php, modules/catalog/product_detail.php and assets/js/cart.js integrate authentication, notices and AJAX. Legacy guest helpers remain for recovery.
- modules/checkout/{index,payment,place_order}.php implement review, schema check, payment outcomes, stock and notification. Old order URLs redirect to personal details.
- modules/admin_dashboard/orders/{index,detail}.php and includes/{order_workflow,analytics}.php under that dashboard handle filters, payment checks, cancellation and sales. modules/admin_dashboard/{index,data}.php and assets/js/dashboard.js change together for metrics.
- README.md and SPEC.md point to the updated workflow. Existing DB config, schema, seed, migrations and vendor assets unchanged.

Keep cart, login and checkout changes together. Dashboard JS and data keys must ship together. Coordinate with the team before changing shared data or publishing. Dependencies remain PHP 8.1+, PDO MySQL, InnoDB, Mbstring and the bundled Bootstrap assets.

## F. Database preparation

1. Identify the database selected by the website using config/db.php and private local settings without sharing credentials. Check host, port and database name. For XAMPP phpMyAdmin start Apache and MySQL first if needed. Do not assume the CLI and HTTP connections match.
2. In phpMyAdmin select that database. Export a complete SQL backup with structure and data, store privately and verify restoration in a separate disposable copy. Obtain team approval for any shared database.
3. In Structure → orders inspect inventory_state, shipping_recipient, shipping_phone and shipping_carrier. Check orders.order_status includes Shipped and Failed, payments.payment_status includes Pending, Paid and Failed, and payments.order_id and transaction_ref are unique. Compare database/schema.sql. Stop and review any incompatible enum or constraint with the team.
4. On the copy first, use Import → Choose file → SQL → Import for database/migrations/005_order_inventory_state.sql only if inventory_state is absent. Adds nullable not_deducted/deducted/restored enum. Leave historical NULL unverified. Never infer historical deductions.
5. Import database/migrations/006_checkout_delivery.sql only if all three shipping columns are absent. Adds nullable recipient, phone and carrier. For partial installations, review a separate ALTER containing only missing definitions with the team. Skip existing fields. These scripts are not idempotent. DDL can implicitly commit and lock orders. Verify structure and row counts before repeating on the intended backed-up local DB.
6. New schema already includes all four columns. Never reimport seed or full schema over existing data. No additional migration or payment constraint change required. InfinityFree requires the same check separately on its assigned database using hosting phpMyAdmin after approval. No deployment performed.

## G. Verification

See [T01–T78](MANUAL-QA.md). All results are Not Tested and Pending Manual Testing. Static source review is not acceptance.

## H. Operational limits and decisions

- Simulated only. Place order charges nothing. Failed or deferred checkout persists a single payment and reserves no stock. Retry updates the same payment reference and timestamp. Prior failed attempts are not separate payment rows. Retry requires the original cart rows, stock, prices, carrier settings and method. Changed original rows require cancellation and fresh checkout. Unrelated added products remain. Older orders without an OPEN reference cannot use automatic retry.
- Customer cancellation covers unpaid Pending Payment, Failed or Confirmed with known inventory. Paid orders remain blocked because there is no refund flow. Pending payment becomes Failed on cancellation because the payment enum lacks Cancelled. Only deducted stock is restored. Admin changes use existing audit_logs. Customer cancellations do not impersonate an admin. Historical unknown inventory requires manual review before fulfilment or cancellation.
- Shipped already exists in schema and the admin workflow. Timeline indicates progress inferred from current state, not recorded stage dates. Product names, thumbnails and account email are current. Prices and delivery fields come from the order where recorded. No courier API or PDF service.
- To enable mail, configure PHP mail transport with the host administrator, set SARAWAKMART_MAIL_FROM in the server environment to a verified sender and restart the relevant service. Leave unset to disable. Verify host support and use a local mail sink first. Order confirmation and payment success share one message. Status changes notify after commit. No delivery guarantee or retry queue.
- Guest cart policy supersedes earlier guest editing. Dashboard sales now require a matching paid record. Older fixtures missing payment or inventory evidence may differ from historic README figures. Review those records rather than backfilling blindly. No changes to unrelated management or public pages.

## I. Owner sequence

Review git status, git diff and new files, then this report. Back up and verify the local database, apply only missing migrations per F and confirm the structure. Start or confirm XAMPP Apache and MySQL, visit http://localhost/sarawak-crafts/ and begin T01 in a private window. Do not synchronize or deploy until the team has reviewed results.
