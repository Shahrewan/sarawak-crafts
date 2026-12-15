# Owner acceptance checklist

Use a backed-up isolated local database with migrations verified, active QA member and admin accounts and published products. Use separate browser profiles. No live payment or outbound mail. Each T reference means prepare that scenario first. Record results only after manual execution.

## Local demo baseline

These are expected values derived from the fixture, not observations from a running database. Record them before T01 or any mutations. Use the two imports in README.md, with no additional phase09 data. MySQL server time at import anchors the dates. Record the import month for later comparison.

### Accounts and scenarios

All addresses use example.test and all identities are fictitious. The local owner keeps the generated demo password outside the repository in SarawakMart-QA-local.txt. Use it only in this isolated copy. If working on another machine without that file, generate a new bcrypt hash privately with PHP password_hash and replace only @demo_hash in a local seed copy before importing. Never commit a plaintext password or enable outgoing mail.

| Account | Initial scenario |
|---|---|
| admin01@example.test | Management, adjustments and dashboard |
| admin02@example.test | Personal orders and 11 personal notifications alongside admin access |
| member01@example.test | More than 10 orders, pagination and QA-RESTORE |
| member02@example.test | Four cart rows, including a multi-unit line |
| member03@example.test | Empty cart, history and inbox. Use for guest-to-member checkout |
| member04@example.test | SM-QA-069 Pay now. Original cart contains products 10 and 15 |
| member05@example.test | SM-QA-077 Retry payment. Original cart contains products 6 and 13 |
| member06@example.test | 36 unread notifications. Check newest four, next page, opening one and marking all read |
| member07@example.test | Completed receipts and order history |
| member08@example.test | Unpublished, out-of-stock and over-limit cart rows |
| member09@example.test to member11@example.test | Additional histories. Member10 owns QA-UNKNOWN-STOCK |
| member12@example.test and member13@example.test | Suspended. Login must fail |

Only 069 and 077 carry OPEN references bound to the seed cart IDs, quantities, prices, methods and fees. Test before changing those carts. PHP configuration changes can invalidate the references. Other pending and failed examples are historical. For a new retry test use Simulate failed payment during checkout. Verify the same order becomes Paid once and only the purchased rows are removed. Refunded rows are historical display cases only.

### Dashboard and report checks

| Metric | Expected before any changes |
|---|---|
| Users | 2 admins, 13 members including 2 suspended |
| Products | 20 across 4 categories, 2 unpublished, 4 low (1–5), 2 out of stock |
| Cart data | 10 carts and 25 lines |
| Orders | 80 orders, 160 lines, 80 payments |
| Status distribution | 8 Pending Payment, 10 Confirmed, 10 Processing, 8 Shipped, 32 Completed, 8 Cancelled, 4 Failed |
| Payments | 60 Paid, 8 Pending, 10 Failed, 2 Refunded |
| Methods | 35 online banking, 25 card, 20 e-wallet |
| Notifications and audit | 148 notifications and 134 log entries across five action types |
| Completed and Paid | RM 7,459.00 including RM 348.00 shipping |
| Product sales | RM 7,111.00 excluding shipping |
| Category chart | Pua Kumbu RM 2,495, Wood Carvings RM 2,190, Beadwork RM 1,399, Pottery RM 1,027 |

| Calendar month relative to import | Completed | Revenue including shipping (RM) |
|---|---:|---:|
| -5 | 3 | 829.00 |
| -4 | 4 | 688.00 |
| -3 | 5 | 1,346.00 |
| -2 | 5 | 805.00 |
| -1 | 7 | 2,127.00 |
| Import month | 8 | 1,664.00 |

| Best seller by units | Units | Item sales (RM) |
|---|---:|---:|
| Engraved Bamboo Ornament | 14 | 560.00 |
| Handcrafted Wooden Keyholder | 14 | 490.00 |
| Traditional Bead Brooch | 13 | 364.00 |
| Traditional Beaded Necklace | 13 | 585.00 |
| Sarawak Bead Keychain | 11 | 165.00 |

1. Compare the daily revenue graph with the monthly report by order creation date. Early in a month multiple orders may share a day. Filter to the previous full month for seven sales. Check the recent five orders against the order list.
2. Filter to Cancelled for eight orders and zero completed revenue. Select a full month seven months before import for empty charts. Compare CSV and print views. Stock and member totals are independent of these order filters.
3. Verify the price on SM-QA-001 uses the original line price. Check inventory at product IDs 12, 4, 11 and 14 for 1, 5, 6 and 0 units. Inventory is a snapshot, not a request to deduct all historical sales again.
4. Cancel QA-RESTORE once. Product 12 should go from 1 to 3 and product 15 from 20 to 21. Repeat must be blocked. QA-UNKNOWN-STOCK has NULL inventory history and cancellation must be unavailable. Do this after testing the over-limit cart.
5. Check that guest and other accounts cannot read private receipts or notifications. Admin purchases have personal notifications. Test new notifications separately from historical records.

All baseline scenarios are Not Tested / Pending Manual Testing.

| ID | Feature | Preconditions | Manual steps | Expected result | Actual result | Status |
|---|---|---|---|---|---|---|
| T01 | Guest opens Homepage. | Guest | Open /sarawak-crafts/ in a new private session | Home appears without a login prompt | Not Tested | Pending Manual Testing |
| T02 | Guest browses products. | Guest | Open Shop and change sort or page | Published products remain public | Not Tested | Pending Manual Testing |
| T03 | Guest searches products. | Guest | Search for an existing product by name | Relevant product appears | Not Tested | Pending Manual Testing |
| T04 | Guest filters products. | Guest | Choose a category and clear it | Results narrow then reset | Not Tested | Pending Manual Testing |
| T05 | Guest opens Product Details directly. | Guest | Paste a published product link | Detail and price appear | Not Tested | Pending Manual Testing |
| T06 | Guest clicks Add to Cart. | Guest with stock | Select two units and Add to Cart | Login opens without cart mutation | Not Tested | Pending Manual Testing |
| T07 | Guest is prompted to authenticate. | T06 | Read the login prompt | Quantity, sign-in, registration and browsing are offered | Not Tested | Pending Manual Testing |
| T08 | Guest chooses Continue Browsing. | T06 | Continue browsing then sign in | Catalog opens and no item is added | Not Tested | Pending Manual Testing |
| T09 | Guest signs in successfully. | Repeat T06 | Enter active account credentials | Returns to product | Not Tested | Pending Manual Testing |
| T10 | Intended product is automatically added. | T09 | Read notice and open cart | Selected item is present | Not Tested | Pending Manual Testing |
| T11 | Intended quantity is preserved. | T09 with empty cart | Check quantity and header | Both show two | Not Tested | Pending Manual Testing |
| T12 | Guest registration preserves the intended action. | Repeat T06 | Register then sign in within 15 minutes | Selected quantity resumes once | Not Tested | Pending Manual Testing |
| T13 | Pending action is not executed twice. | T09 | Refresh product and revisit login | Quantity stays unchanged | Not Tested | Pending Manual Testing |
| T14 | Product becomes unavailable during authentication. | T06 in isolated QA | Have admin unpublish item before login, then sign in | No addition and availability notice | Not Tested | Pending Manual Testing |
| T15 | Guest cannot directly access protected cart endpoints. | Guest | Open cart and POST update/remove/legacy endpoints | Login or JSON denial and no changes | Not Tested | Pending Manual Testing |
| T16 | Guest cannot directly access Checkout. | Guest | Open checkout and payment URLs | Login required | Not Tested | Pending Manual Testing |
| T17 | Guest cannot directly access My Orders. | Guest | Open orders and receipt URL | Login required | Not Tested | Pending Manual Testing |
| T18 | Member can Add to Cart. | Active member | Add one stocked product | Own cart increases | Not Tested | Pending Manual Testing |
| T19 | Member can access Checkout. | T18 | Open checkout | Delivery form appears | Not Tested | Pending Manual Testing |
| T20 | Member can make payment. | T19 valid delivery | Review and place order | Confirmed and Paid | Not Tested | Pending Manual Testing |
| T21 | Admin can Add to Cart. | Active admin in storefront | Add one item | Own cart increases | Not Tested | Pending Manual Testing |
| T22 | Admin can access Shopping Cart. | T21 | Open Cart | Only personal items visible | Not Tested | Pending Manual Testing |
| T23 | Admin can access Checkout. | T22 | Open Checkout | No member-only rejection | Not Tested | Pending Manual Testing |
| T24 | Admin can make payment. | T23 valid delivery | Place simulated order | Confirmed without role change | Not Tested | Pending Manual Testing |
| T25 | Admin can access personal My Orders. | T24 | Open account menu and My Orders | Only own purchases appear | Not Tested | Pending Manual Testing |
| T26 | Admin retains Admin Dashboard access. | T24 | Open Admin Dashboard | Management controls still available | Not Tested | Pending Manual Testing |
| T27 | Member cannot access Admin Dashboard. | Member | Open dashboard and its data URL | Access denied | Not Tested | Pending Manual Testing |
| T28 | Suspended account restrictions remain effective. | Suspended QA account | Try login and revisit protected route with old session | No shopping or management access | Not Tested | Pending Manual Testing |
| T29 | Increase quantity. | Cart with spare stock | Press plus once | Quantity and totals increase | Not Tested | Pending Manual Testing |
| T30 | Decrease quantity. | Quantity two | Press minus once | One remains | Not Tested | Pending Manual Testing |
| T31 | Remove item. | Cart item | Open remove dialog, cancel, then confirm | Only confirmation removes it | Not Tested | Pending Manual Testing |
| T32 | Cart total calculation. | Two known prices | Compare line sums with subtotal | Matches price times quantity | Not Tested | Pending Manual Testing |
| T33 | Header cart count synchronization. | T29–31 | Observe navigation after each action | Count updates without reload | Not Tested | Pending Manual Testing |
| T34 | Empty cart handling. | Empty cart | Open cart and checkout | Empty state and browse link | Not Tested | Pending Manual Testing |
| T35 | Insufficient stock handling. | Item at stock limit | Increase and attempt excessive quantity | No excess quantity committed | Not Tested | Pending Manual Testing |
| T36 | Customer information auto-population. | Active profile | Open checkout and compare fields | Name, email, phone and address match | Not Tested | Pending Manual Testing |
| T37 | Delivery information validation. | T36 | Submit bad phone and postcode then correct delivery | Errors shown, profile unchanged | Not Tested | Pending Manual Testing |
| T38 | Shipping fee calculation. | Valid cart | Switch carriers in sequence | RM 8, 10 and 15 respectively | Not Tested | Pending Manual Testing |
| T39 | Grand total calculation. | RM 28 item | Choose Pos Laju and review | Total RM 36.00 on both pages | Not Tested | Pending Manual Testing |
| T40 | Successful simulated payment. | T39 migrated schema | Place order | Single Paid row, reference and timestamp | Not Tested | Pending Manual Testing |
| T41 | Failed simulated payment. | Fresh cart | Simulate failed payment | Failed order and payment, no stock change | Not Tested | Pending Manual Testing |
| T42 | Eligible payment retry. | T41 unchanged original rows | Retry from My Orders. Also try Pay later then Pay now on another cart | Same order becomes Paid and Confirmed | Not Tested | Pending Manual Testing |
| T43 | Duplicate payment prevention. | T42 | Repeat original pay request and refresh | No second deduction or payment | Not Tested | Pending Manual Testing |
| T44 | Duplicate order prevention. | Fresh preview | Double submit, then repeat checkout for unchanged failed cart | No duplicate order for the same submission or open cart | Not Tested | Pending Manual Testing |
| T45 | Correct stock deduction. | Known stock S | Buy two units and reload | Stock equals S minus two | Not Tested | Pending Manual Testing |
| T46 | Failed checkout preserves cart. | T41 | Open cart before retry | Original products and quantities remain | Not Tested | Pending Manual Testing |
| T47 | Successful checkout clears purchased items correctly. | T41 | Add a different product and retry original | Only unrelated item remains | Not Tested | Pending Manual Testing |
| T48 | Order Confirmation page. | Successful payment | Read confirmation | Success, number, date, reference, products, delivery and total | Not Tested | Pending Manual Testing |
| T49 | Continue Shopping. | T48 | Click Continue shopping | Catalog opens | Not Tested | Pending Manual Testing |
| T50 | View My Orders. | T48 | Click View My Orders | History opens | Not Tested | Pending Manual Testing |
| T51 | Purchase History. | Multiple orders | Compare newest and older purchases | Newest first with items and historical prices | Not Tested | Pending Manual Testing |
| T52 | Order status counts. | Known statuses | Compare tabs with owned records | Counts include own orders only | Not Tested | Pending Manual Testing |
| T53 | Order status filtering. | T52 | Select each status and empty filter | Matching rows or specific empty message | Not Tested | Pending Manual Testing |
| T54 | Order Details. | T51 | Open details | Order, payment, totals and delivery match | Not Tested | Pending Manual Testing |
| T55 | Order Progress Timeline. | QA order | Advance through allowed stages and refresh details | Current step moves including Shipped, no invented dates | Not Tested | Pending Manual Testing |
| T56 | View Receipt. | Paid and unpaid orders | Open paid receipt and try unpaid receipt link | Only paid receipt available | Not Tested | Pending Manual Testing |
| T57 | Print Receipt. | T56 | Open print preview and Save as PDF | Readable receipt without navigation | Not Tested | Pending Manual Testing |
| T58 | Unauthorized order access prevention. | Two accounts | Try other ID on details, receipt, pay and cancel using second account | Denied and no changes | Not Tested | Pending Manual Testing |
| T59 | Eligible order cancellation. | Pay later order | Confirm cancellation then try paid order | Unpaid cancelled, paid blocked | Not Tested | Pending Manual Testing |
| T60 | Stock restoration. | Verified deducted unpaid QA fixture | Cancel and inspect stock | Each quantity restored once | Not Tested | Pending Manual Testing |
| T61 | Duplicate stock restoration prevention. | T60 | Repeat cancellation | No further stock change | Not Tested | Pending Manual Testing |
| T62 | Admin views all orders. | Admin with purchases from two users | Open dashboard Orders | Both users represented | Not Tested | Pending Manual Testing |
| T63 | Admin searches orders. | T62 | Search number, name and email separately | Matching rows only | Not Tested | Pending Manual Testing |
| T64 | Admin filters orders. | T62 | Combine payment, date and status filters then paginate | Filters and counts agree | Not Tested | Pending Manual Testing |
| T65 | Admin views order details. | T62 | Open order | Customer, recipient, carrier, items, totals and reference match | Not Tested | Pending Manual Testing |
| T66 | Admin updates order status. | Paid deducted Confirmed order | Advance through Processing, Shipped, Completed | Each valid step saved | Not Tested | Pending Manual Testing |
| T67 | Invalid status transition is rejected. | T66 | Submit skipped step and try advancing unpaid order | Rejected without mutation | Not Tested | Pending Manual Testing |
| T68 | Customer sees updated order status. | T66 customer session | Refresh personal details | Status matches admin | Not Tested | Pending Manual Testing |
| T69 | Audit log is recorded. | T66 | Inspect order status audit entries | Actor, order, before, after and date recorded | Not Tested | Pending Manual Testing |
| T70 | Dashboard order statistics update correctly. | Known QA date range | Compare dashboard counts against orders | Status counts and recent orders match | Not Tested | Pending Manual Testing |
| T71 | Dashboard revenue calculation remains correct. | Mixed paid, failed and cancelled fixtures | Compare sales report, chart and totals | Only Paid and Completed revenue including shipping | Not Tested | Pending Manual Testing |
| T72 | Order confirmation email configuration. | Isolated mail sink | Check disabled setting then configure sink and place QA order | No mail by default, configured sink receives notice, delivery failure does not undo order | Not Tested | Pending Manual Testing |
| T73 | Desktop layout. | Desktop 1440px | Review checkout, history, dashboard | Readable summaries, no overlap | Not Tested | Pending Manual Testing |
| T74 | Tablet layout. | Tablet 768px | Repeat journey in portrait | Controls and timeline fit | Not Tested | Pending Manual Testing |
| T75 | Mobile layout. | Mobile 360px | Review forms, tabs and receipt | No horizontal page scroll or clipped totals | Not Tested | Pending Manual Testing |
| T76 | Authentication-required UI. | Guest using keyboard | Tab through pending login and registration | Visible focus and clear choices | Not Tested | Pending Manual Testing |
| T77 | Error messages and empty states. | Empty list and changed stock | Open history and attempt stale checkout | Useful notices without SQL or stack trace | Not Tested | Pending Manual Testing |
| T78 | Existing feature regression checks. | Existing QA fixtures | Review profile, logout, catalog, admin products, categories, members and reports | Existing access boundaries and navigation retained | Not Tested | Pending Manual Testing |

## Optional extended dashboard run (2026-12-15)

In an isolated empty sarawak_crafts_test, import schema.sql, seed.sql and then database/testing/dashboard_extra.sql in that order. Alternatively use the combined SarawakMart-200.sql local handoff once on an empty test database. Use only one method. The extension expects the unchanged original 80-order fixture. It adds 120 historical orders without deducting today's stock or editing carts. Use the private QA login instructions above and keep mail off.

Tested against a disposable MariaDB 10.4.32 instance, PHP development server and Playwright Chromium. Both separate and combined imports returned 200 orders, 400 lines, 200 payments, 258 notifications and 239 audit logs. Repeating the extension skipped inserts. No order sum discrepancies or notification-owner mismatches. Dates shift at import.

- Dashboard showed 122 completed and paid, RM 34,844 including shipping. The daily chart had 96 dates on this run. Category totals were Pua Kumbu 17,131, Wood Carvings 8,225, Pottery 4,972 and Beadwork 3,178. The status chart showed 13 pending, 15 confirmed, 15 processing, 13 shipped, 122 completed, 13 cancelled and 9 failed.
- Checked cancelled filtering, empty dates, reversed date rejection, sales/orders/inventory CSV responses, admin pages loading and no horizontal overflow at 390px. Guest and member dashboard data requests were denied. The suspended login stayed on the login page.
- Read all 36 notifications for member06. Member04 and member05 paid 069 and 077 successfully. Cross-account order 1 returned 404 for both. Guest add resumed for member03 after login, RM 36 checkout confirmed, receipt returned 200. Admin advanced through Processing, Shipped and Completed. Member unread counts reached 2, 3 and 4. Revenue became RM 34,880.
- No uncaught browser errors or PHP warnings/fatals observed on these paths. This targeted run does not certify every checklist case, CSV field, hosted setup or phpMyAdmin UI.
