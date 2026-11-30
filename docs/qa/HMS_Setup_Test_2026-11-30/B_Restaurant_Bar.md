# Restaurant & Bar + Inventory link — setup + test 30 Nov 2026

Property "Bingi By" (HTL-000053), https://hms.bingi.app/dashboard/meals, owner NAZMUL, tested 12:18–12:35 (Asia/Dhaka).

## Summary
- **Setup:** 2 categories, 6 menu items, 2 tables (a public table and a bar counter), 1 stock item and 1 recipe linked to a menu dish. There are no "outlets". The property has one restaurant ("Bingi By · Restaurant"), so I used categories and a bar-counter table to stand for the restaurant and the bar.
- **What works:** the full POS flow (dine-in, approve, kitchen, served, cash). Order numbers follow `FO-53-2026-000N`. Change is worked out correctly. Cash reaches the main Cashbox and the Payments page right away. The QR menu page shows all items. Page names now match across sidebar, header and H1.
- **Worst problem:** recipe stock went to **-1** even though the setting "Allow negative stock" is OFF (R3 #73 is confirmed). Stock is also taken at approval time, while the setting says "When fulfilled".
- **Also wrong:** the receipt still uses "BDT 450.00" and "2026-11-30 12:23", while the screen shows ৳ and "30 Nov 2026". Charge to room was NOT TESTED because no guest is checked in.
- **Counts:** P0 = 0, P1 = 1, P2 = 9.

## Setup done
| What | Name | ID / evidence |
|---|---|---|
| Outlet | — | NOT AVAILABLE. No outlet or section concept. `GET /api/meals/settings` has a single restaurant (branch 35, "Bingi By Main Branch"). Settings sections are Profile, Ordering, Charges, Kitchen, Printing and QR appearance only. |
| Category (restaurant) | QA 30Nov Food (description "QA 30Nov Restaurant - food test category") | id 17. Toast "Meal category created successfully." |
| Category (bar) | QA 30Nov Drinks (description "QA 30Nov Bar - beverage test category") | id 18 |
| Menu items, food | QA 30Nov Chicken Biryani ৳450 · QA 30Nov Beef Tehari ৳380 · QA 30Nov Vegetable Soup ৳220 | ids 26, 27, 28 (`GET /api/meals/menu-items` 200) |
| Menu items, bar | QA 30Nov Mint Lemonade ৳180 · QA 30Nov Cold Coffee ৳250 · QA 30Nov Mineral Water ৳40 | ids 29, 30, 31 |
| Table 1 | QA 30Nov T1 (Public, 4 seats 1S–4S) | QR `https://hms.bingi.app/foods/HTL-000053-QA-30NOV-T1?type=table` |
| Table 2 | QA 30Nov Bar (Bar counter, 4 seats B1–B4) | QR `.../foods/HTL-000053-QA-30NOV-BAR?type=bar` |
| Stock item | QA 30Nov Lemon, opening stock 2 pieces, ৳10 each | inventory id 19, SKU ITM-0001 |
| Recipe | QA 30Nov Mint Lemonade = 1 × QA 30Nov Lemon, linked to menu dish 29, Main Store | Screen: "Linked to menu dish QA 30Nov Mint Lemonade: stock goes down when an order is approved · Cost ৳10 · Sells ৳180 · 5.6% food cost" |
| Order 1 | FO-53-2026-0001: Table QA 30Nov T1 · 1S, Biryani + Mint Lemonade, ৳630, cash, Paid | order id 117 |
| Order 2 | FO-53-2026-0002: Bar · B1, 3 × Mint Lemonade, ৳540, cash, Paid (the stock test) | |

Tax, VAT and service charge are all 0% (settings `tax_rate 0, vat_rate 0, service_charge_rate 0`). I did not change them.

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Restaurant settings | Settings for hours, service types, approval, kitchen, tax | Present. Dine-in, Room service and Takeaway are on; Delivery is off. "Require counter approval for QR orders" is on. Kitchen settings: "Kitchen accepts orders", Stock deduction "When fulfilled", "Allow negative stock" OFF. | PASS | `/api/meals/settings` → `stock_deduction_trigger:"on_fulfilled", allow_negative_stock:false` |
| 2 | Create 2 categories and 6 items | Saved and listed | All saved. The list shows "Items · 6 / Categories · 2" with ৳ prices. | PASS | Toast "Menu item created successfully." |
| 3 | Create 2 tables | Saved, with a QR link | Both saved, "Ready", each with its own QR URL | PASS | Tables & QR page text |
| 4 | POS dine-in order on T1 seat 1S | Order created | "Order sent for approval." The POS card shows `1S FO-53-2026-0…  ৳630`. | PASS | `/api/meals/orders` → `FO-53-2026-0001, status counter_pending, subtotal 630` |
| 5 | Order number format | FO-53-… | `FO-53-2026-0001` and `FO-53-2026-0002` | PASS | as above |
| 6 | Approve, then kitchen | Approval sends it to the kitchen | "Order accepted and sent to the kitchen." Kitchen moves it Queued → Preparing ("Ready in 20 min") → Ready → Confirm handover. | PASS | toasts "Preparation started." and "Order marked as ready." |
| 7 | Mark served | Status shows served | API status is `delivered` with `served_at = delivered_at = completed_at = 06:24:30Z`. The timeline says "Served", but the badge and Orders list say "Delivered". | PASS (labels mixed, see Bug 6) | API values |
| 8 | Settle cash ৳630 (received ৳1000) | Change ৳370, order Paid | Change shows "৳370". Order becomes Paid. Collected ৳630. Not paid yet ৳0. | PASS | Orders page cards |
| 9 | Receipt | Receipt with order no., items, total | Receipt preview opens the browser print dialog straight away (it blocked my tab, which I had to close). The receipt HTML shows "Order ID: FO-53-2026-0001 · Date: 2026-11-30 12:23 · BDT 450.00 · BDT 180.00 · Total Amount: BDT 630.00 · Payment Method: Cash". | PARTLY | blob receipt HTML (auto `print()`) |
| 10 | Money format on screen | One format | ৳ everywhere I checked in Restaurant, Orders, Reports, Cashbox and Payments. Form labels say "(BDT)". The receipt uses "BDT 630.00". | PARTLY | see R3 #15 |
| 11 | Room service / Post to Room: in-house list | Only checked-in stays | "Checked-in guest: No guest is checked in right now. Only guests who are checked in now are listed." | PASS | Collect Payment / Room Charge drawer |
| 12 | Post ৳40 water to a room bill | Charge appears on the booking folio | No guest is in-house, so this could not be done. The only booking today is "NAZMUL 30 Nov – 1 Dec CONFIRMED ৳12,500", not checked in, belonging to another agent. | NOT TESTED: no checked-in stay | Dashboard "Arriving today (1)" |
| 13 | Cash reaches Cashbox | Movement plus drawer total | "30 Nov 2026, 12:25 PM · Cash received · Food Payment · FO-53-2026-0001 · Cash · +৳630 · ৳1,210", then "12:32 PM · FO-53-2026-0002 · +৳540 · ৳1,750". "Where cash came from: Food Payment ৳1,170". The drawer went from ৳500 (float) to ৳580 (another agent's service sale) to ৳1,210 to ৳1,750. | PASS | /dashboard/cashbox |
| 14 | Cash on the Payments page | Listed | "30 Nov 2026, 12:25 PM · Restaurant · FO-53-2026-0001 · TXN-2026-000122 · Cash · Payment · ৳630 · NAZMUL". Sales line "Restaurant ৳630". | PASS | /dashboard/payments |
| 15 | Cash in Finance | Per its own text, Finance shows only online money | "Cash, card and your own bKash/bank payments stay with you and are not part of this balance." Ledger: "No ledger entries yet". | PASS (by design) | /dashboard/finance |
| 16 | Restaurant Reports | Sales match | "Accepted orders ৳630 · Collected ৳630 · 0 posted to rooms". Order ledger row FO-53-2026-0001 ৳630/৳630/৳0. Chart label "30/11". | PASS (date label, Bug 8) | Reports tab |
| 17 | Recipe linked to inventory | Stock goes down; it should not go below 0 while "Allow negative stock" is OFF | Stock was 2. Order 2 (3 × Mint Lemonade) was sent and approved with no warning. Stock is now **-1.000**. The Inventory page shows "QA 30Nov Lemon · -1 piece · Out of stock" and "Stock value -৳10". Handover did not take a second deduction (still -1). | **FAIL** | `/api/inventory` → `current_stock:"-1.000"` |
| 18 | QR guest page | Opens and shows items | `/foods/HTL-000053-QA-30NOV-T1?type=table` shows "Bingi By / Bingi By · Table Service · Table QA 30Nov T1 · Opening Hours Open", all 6 items with ৳ prices, and a cart. I did not place a guest order. | PASS | screenshot |
| 19 | Seats freed after payment | T1 free again | The POS shows "QA 30Nov T1 · 4 of 4 free" after order 1 was paid | PASS | POS tables view |

## R3 items retest
| R3 item | What it was | Status 30 Nov | Evidence |
|---|---|---|---|
| #8 (R3 #5) POS in-house stays vs Dashboard | POS listed 2 stays while the Dashboard said 1 | **PARTLY**. POS now lists only checked-in guests: "No guest is checked in right now". The Dashboard says "Occupancy 1 of 10 rooms · 1 stay tonight" for a CONFIRMED arrival that is not checked in. That is not a contradiction, but the Dashboard does not say that the stay is not in-house yet. I could not verify posting to a bill. | Post to Room drawer; Dashboard text |
| #9 (R3 #6) cash reaches cashbox | — | **FIXED** (also holds for restaurant cash): +৳630 and +৳540 at once, drawer ৳1,750 | Cashbox movements |
| #12 sidebar and page names | Old names; a name changed on reload | **FIXED.** I loaded Restaurant, Cashbox, Services, Messaging, Rates & Discounts, Inventory, Housekeeping and Plan & Billing and read each at 0.8 s, 2.5 s and 5 s. Sidebar, header and H1 match every time ("Restaurant & Bar", "Services", "Messaging", …). One leftover: the Restaurant › Cashbox tab says "Meals cashbox". | DOM read |
| #13 header vs title | Header "F&B", title "Restaurant & Bar" | **FIXED.** Header, H1 and sidebar all say "Restaurant & Bar". Every browser tab title is the same generic "BINGI \| Hotel Management" (P2). | DOM read |
| #14 date format | Mixed formats that jump while loading | **PARTLY.** Cashbox on first load (1 s) already shows "30 Nov 2026, 12:25 PM" and does not jump. The receipt still uses "2026-11-30 12:23". The Reports chart uses "30/11". | Cashbox text; receipt HTML |
| #15 money format | "Tk. 200.00" / "BDT 10,386" / "৳3,500" | **PARTLY.** Every screen I checked uses ৳ (Cashbox now "৳1,750"). The receipt still uses "BDT 450.00". Form labels use "(BDT)". | Receipt HTML |
| #16 number format | FO new, OSO and WBK old | **PARTLY.** FO is `FO-53-2026-0001` and a booking is `WBK-53-2026-0002` (seen in another tab's URL). Still old: service `OSO-2026-000002`, transaction `TXN-2026-000122`, cashbox `CB-2026-000029`. | Cashbox and Payments rows |
| #24 / #73 recipe stock goes below zero | Risk left to the owner | **NOT FIXED / CONFIRMED.** Stock went to -1 with negative stock OFF and no warning. | `/api/inventory` |

## Bugs
1. **P1: Recipe stock goes below zero while "Allow negative stock" is OFF (R3 #73).**
   - Steps: Inventory › Add Item "QA 30Nov Lemon", opening stock 2. Add a recipe "Mint Lemonade = 1 Lemon" linked to the menu dish. In POS, order 3 × Mint Lemonade and approve it.
   - Actual: no warning at order or approval. `current_stock:"-1.000"`, "Out of stock", "Stock value -৳10".
   - Fix: when allow_negative_stock is false, block or warn at order or approve time if any recipe ingredient is short. Never store a negative value.
2. **P2: The stock deduction moment contradicts the setting.** Settings › Kitchen says "Stock deduction: When fulfilled" (`on_fulfilled`), but stock dropped at approval. The recipe card also says "stock goes down when an order is approved".
   - Fix: follow `stock_deduction_trigger`, or remove that option.
3. **P2: "Receipt preview" opens the print dialog immediately.** In Orders › View › Receipt preview, the receipt is a blob window with `print()` built in. The browser tab froze until I closed it.
   - Fix: show the preview first and print only when the user clicks a Print button.
4. **P2: The receipt uses a different money and date format** from the screens: "BDT 450.00" and "Date: 2026-11-30 12:23", against ৳450 and "30 Nov 2026, 12:23 PM" on screen. It also leaves out cash received (৳1000) and change (৳370). (R3 #14 and #15.)
   - Fix: use the shared ৳ and "30 Nov 2026" formatters in the receipt template.
5. **P2: The Collect Payment hint is wrong.** Under "Amount to collect now" it says "Leave as is to collect the full balance", but Record Payment stays disabled until "Received Amount" is filled in (seen on order 0002).
   - Fix: make received amount default to the balance, or change the hint.
6. **P2: Status words are mixed for the same state.** The Kitchen button says "Confirm handover", the timeline says "Served", and the badge and list say "Delivered" (with an hourglass icon). The Orders filter "Served" has no count. The API also sets `completed_at` while the order is still unpaid, and `status_history` is `[]`.
   - Fix: use one word (Served) and a done icon, and fill in status_history.
7. **P2: Payment method appears twice with different case.** Payments › By method shows "Cash ৳630" and "cash ৳80" as two rows (the restaurant row against the services row).
   - Fix: normalise the method key to lower case and the label to "Cash".
8. **P2: Dates are still mixed outside Cashbox.** The Reports "Sales by day" axis shows "30/11", and the receipt shows "2026-11-30".
   - Fix: use the shared date formatter.
9. **P2: Number formats are still mixed (R3 #16).** FO and WBK use the new `XX-53-2026-000N` pattern, but OSO, TXN and CB still use `XXX-2026-00000N`.
   - Fix: apply the hotel-scoped pattern everywhere, or record the owner's decision.
10. **P2: Small UI issues.**
    - Clicking a seat (B1) on the POS Tables view does not select it in the order panel. The panel still says "Seat B1, free" and Send stays disabled until the seat is clicked again.
    - The order note shows under the heading "Item Notes" in Approvals.
    - The bar-counter card name is cut to "QA 30No…".
    - On a 784 px-high window, the Send button is below the fold.
    - Table seats are labelled "1S–4S" while bar seats are "B1–B4".
    - The QR page header repeats "Bingi By / Bingi By".
    - The Restaurant › Cashbox tab says "Meals cashbox".
    - Every browser tab title is "BINGI | Hotel Management".
    - Fix: select the clicked seat, rename the leftover labels, and set per-page titles.

**Not available / not tested:**
- Outlets or sections: the feature does not exist.
- Charging an order to a room folio: no checked-in stay.
- Guest QR ordering: the page was viewed only, no order placed.
- Printing settings: not opened.

**Test data to clean up later:**
- Categories 17 and 18; menu items 26–31.
- Tables QA 30Nov T1 and QA 30Nov Bar.
- Stock item 19 "QA 30Nov Lemon" (stock -1), and its recipe.
- Orders FO-53-2026-0001 (৳630) and FO-53-2026-0002 (৳540), both cash in Cashbox CB-2026-000029.
