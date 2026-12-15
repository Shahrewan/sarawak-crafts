# Owner acceptance checklist

Use a backed-up isolated local database with migrations verified, active QA member and admin accounts and published products. Use separate browser profiles. No live payment or outbound mail. Each T reference means prepare that scenario first. Record results only after manual execution.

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
