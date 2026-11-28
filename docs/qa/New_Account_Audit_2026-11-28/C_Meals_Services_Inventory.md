# C — Meals (Restaurant & Bar), Other Services, Inventory — module audit 28 Nov 2026 (new account)

Site https://hms.bingi.app (testing server). Property Hotel Noorjahan, HTL-000052, branch 34 "Hotel Noorjahan Main Branch", plan "BinGi Ultra · active", owner Kawsar Alam. Business date 28 Nov 2026, Chrome 1568 px.
Two test sessions: 18:20–18:35 and 20:15–20:40 (Dhaka). Evidence = API (https://api.bingi.app/api/...) status + numbers, or exact screen text. Other agents worked on the same property; only my own records (prefix QAN-C) are used for the maths.
Method note: the first order of each kind was done in the UI (POS, approval, kitchen, payment, QR guest page, service order, cancel, add item, PO, receive, issue, stock count, recipe); repeats were sent with the same requests the UI sends, to get three money rounds inside the time budget.

## Summary
- Works: POS dine-in / takeaway with seat codes, counter approval, kitchen flow, add items after sending, cancel / reject, discount with reason, cash payment with change, QR guest order with approval, meal totals = Orders = Overview = Reports "Accepted" = Cashbox food rows (3 rounds: 2,024.00 / 2,991.38 / 3,451.38). Inventory: PO -> GRN, weighted average cost (old P0 fixed, 4 cases), negative stock refused, stock count with variance, transfer, low stock, value = qty x cost, recipe use. Services: charge to booking adds / cancel removes the amount.
- Worst: (1) a meal cannot be posted to a room bill on this account — POS room list is empty and the Send button stays disabled; (2) service cash sales are missing from the Cashbox movement list and totals although the balance moves (balance is 2,400.00 above in − out); (3) goods received (4 GRNs, BDT 6,870) create no supplier bill; (4) Meals Reports "By channel" still counts cancelled orders; (5) selling a dish never reduces stock (recipes are not linked to the menu).
- First use: no forced setup, good empty states. Defaults differ by module (Meals tax 5 % + service 10 %; Services 0 / 0). Only Cash exists as payment method and nothing tells staff where to add another.
- Old P0s: C-MEAL-P0-01 (5 % commission on own restaurant cash) NOT REPRODUCIBLE HERE (finance ledger has 0 rows); C-INV-P0-01 (no weighted average) FIXED.
- Counts (this audit): P0 x 2 | P1 x 20 | P2 x 21.

---

## 1. Meals — Restaurant & Bar

### First-use experience
- No setup wizard. Overview shows zeros and clean empty states ("No orders waiting.", "Nothing waiting at the pass.", "No orders in this period."). Tables & QR: "No tables or QR locations match these filters." (text talks about filters although nothing exists yet).
- Already there before my test (owner, 15:04–15:07): menu items Absolute Bodka (4000 / discount 3500 / cost 2200) and Khacci Biriyani (300 / 270 / 180), categories Biryani and Drinks. Not seeded by the system. Tables 0.
- Default settings (GET meals/settings 200): tax_rate 5, vat_rate 0, service_charge_rate 10, restaurant_name "", opening/closing time "", order_acceptance kitchen_accepts, pos_approval_policy follow_existing_policy (POS button says "Send for approval"), require_counter_approval_for_qr_orders true, stock_deduction_trigger on_fulfilled, allow_negative_stock false, cashier_discount_limit_percent 10, service_types delivery false.
- Confusing on day one: a new hotel charges 5 % tax + 10 % service on every order (also takeaway) without anybody choosing it; POS still shows "Delivery" and "New delivery" although delivery is off; only Cash can be taken and Collect payment gives no hint where to add bKash / card (API: 422 "The selected payment method is not enabled in Hotel Settings."); first order number is FO-2026-000085 and first takeaway OFO-2026-000016 (numbers are global, not per hotel).

### Screens & functions tested

| Screen / function | Result | Evidence |
|---|---|---|
| Tables & QR — add table (UI) | OK | "QAN-C T1" public, 4 seats, shared: POST meals/tables 201, toast "QAN-C T1 added", seat codes 1S–4S, QR path /foods/HTL-000052-QAN-C-T1?type=table. Types live: Public, Private / VIP, Bar counter, Event / banquet, Room QR, Other spot. |
| Tables — bar counter | OK | "QAN-C Bar" (id 10) 3 seats B1–B3, 201. |
| Menu — add item with sizes (UI) | BUG (P1) | "Add sizes" pre-fills option names "Regular" / "Large" in inputs about 24 px wide (names not visible, price field takes the row, drawer gets a horizontal scrollbar). Typing "Half" / "Full" was appended: saved as "HalfRegular" / "FullLarge". POST meals/menu-items 201. Corrected with PUT (200) to Half +0 / Full +150. |
| Menu — category, items, out of stock | OK | Category "QAN-C Food" 201; 5 items 201; QAN-C Fish Fry is_available false is hidden in POS and shown "Sold out" (button disabled) on the guest QR menu. |
| Menu — discount price | BUG (P1, old C-MEAL-P1-04) | QAN-C Lassi price 95 / discount 85: POS card "BDT 95", order line 95, guest QR "BDT 95.00". |
| POS — dine-in with seats (UI) | OK | T1 seat 1S, Curry Full 350 + Rice 180 + Tea x2 80: Subtotal BDT 610, Tax (5%) BDT 30.5, Service charge (10%) BDT 61, Total BDT 701.5. POST meals/orders 201 FO-2026-000085, toast "Order sent for approval.", table card "3 of 4 free" with 1S red. |
| POS — seat already taken | OK | Second order on 2S while FO-087 open: 422 "Seat 2S is already taken. Pick a free seat." |
| POS — server-side price | OK | Line sent with price 1 for Fried Rice was stored at 180 (OFO-2026-000019). |
| POS — unavailable item | BUG (P1) | Order for the unavailable QAN-C Fish Fry accepted by the API: OFO-2026-000018, 201, total 299 (rejected by me afterwards). The UI hides the item, the server does not check it. |
| POS — takeaway + "Collect payment now" (UI) | OK / RISK (P1) | OFO-2026-000016, 370 + 18.5 + 37 = 425.5, payment_status paid Cash at creation while status is still "counter_pending" (waiting approval). No method choice, no received / change in POS. |
| POS — guest picker | BUG (P1, old C-MEAL-P2-01, worse) | After typing a name + Enter the dropdown ("Use "QAN-C Takeaway One" as guest name") stays open over the cart, survives sending the order, the refresh button, and switching to Room Service. In Room Service the Room dropdown and Guest dropdown open on top of each other and cover the Guest field and the cart. |
| POS — room service | BUG (P0) | Room picker: "No matching options found." (bookings on this account have room_id null / room_ids [] and use accommodation_items unit_ids). Guest picker lists "QAN-A Rahim Walkin — Room · WBK-2026-000107" (no room number). With the guest chosen and 2 dishes in the cart, "Send for approval" stays disabled with red text "Choose the room guest". Room service cannot be sent from the POS. |
| POS — room guest list | BUG (P1, old C-MEAL-P1-05) | At 18:30 the list also offered "QAN-A Karim Paylater — WBK-2026-000108", status CONFIRMED (not checked in). |
| Approvals | OK | "Pending Approval 1", Availability Check "All items are available for preparation", Preparation Estimate 20 min, "Accept & Send to Kitchen" -> POST meals/orders/FO-2026-000085/accept 200. Size "Full" is only in the Item Notes box, not on the item line. |
| Kitchen | OK | Queued -> "Start preparing" -> "Mark as ready" (toast "Order marked as ready.") -> "View handover" -> "Confirm handover": PATCH .../status preparing / ready / delivered 200. Card shows "QAN-C Chicken Curry: Options: Size: Full". Handover dialog is a light modal now (old dark overlay fixed) but does not show the size. |
| Orders — detail | BUG (P2, old C-MEAL-P2-05) | Status chip "Delivered", timeline ends at "Ready" (Request received / Queued / Preparing / Ready). |
| Orders — Collect payment cash (UI) | OK | FO-085: Amount BDT 701.50 (read-only), Received 1000 -> Change BDT 298.50, tick confirm, "Record Payment" -> paid 701.5. |
| Collect payment — short cash | P2 | Received 500 on 701.50: Change "BDT 0.00", button just stays disabled, no "short by 201.50" text. Changing Received un-ticks the confirm box. |
| Collect payment — partial / split / other method | NOT IN UI (P1) | Amount is read-only and Cash is the only method. API accepts partially_paid (FO-086: 100 then 176, two cashbox rows). Split cash + card / bKash is designed in the prototype, not live. |
| Add items after sending | OK | FO-087: POST .../items 201 "Items added to the order.", 360 -> 400, tax 18 -> 20, service 36 -> 40, total 414 -> 460. |
| Discount | OK | FO-087 discount 46: without reason 422 "Enter a reason for the discount."; with reason 200, total 460 − 46 = 414. Discount above subtotal 422 "The discount cannot be more than the order subtotal." Tax 20 and service 40 stay on the full 400 (P2 question: tax on the pre-discount price). |
| Cancel / reject | OK | OFO-017 accepted then PATCH status cancelled 200; OFO-018 POST reject {reason} 200 -> status "cancelled". Both unpaid. (UI cancel drawer not repeated.) |
| Table freed after pay + delivered | OK | GET meals/tables: seats_taken [] on T1 and Bar after FO-085/086/087 delivered and paid; while open: T1 ["2S","3S"], Bar ["B1"]; QR order pending: T1 ["4S"]. Old "table Ready with open bills" not seen here. |
| Cash order with cashbox closed | OK | While the main cashbox was closed for a moment (money agent): 409 "Today's main cashbox is closed. Reopen it before recording a cash food order." |
| Room bill — "Post to Room" | BUG (P0) | FO-2026-000088 created for booking 223 / WBK-2026-000107 (CHECKED_IN): order came back with room null, room_id null, billing_type "direct_payment". Orders -> Collect payment -> Post to Room: "No eligible room stay linked — Room charging requires a room-service order linked to a current in-house booking.", button disabled. Second try FO-2026-000089 with booking_id "WBK-2026-000107", billing_type room_bill, settlement_source booking_folio: still direct_payment, booking total stayed 9550.00. |
| Guest QR menu + order | OK (with P2s) | /foods/HTL-000052-QAN-C-T1?type=table: menu, cart, seat picker, "Payment due after confirmation." Order FO-2026-000090 -> status page "Awaiting confirmation"; seat 4S blocked; approved in HMS, paid cash 46, delivered. |
| Guest QR — polish | P2 | Header "Table QAN-C-T1" (code, not the name); hero background is the first dish photo (vodka bottle); fork-on-red "BiNGi HMS" mark, not the official logo; red "Sign in to use your saved details"; Tea line shows "Regular" / "Size: Regular" although Tea has no sizes; status page shows "Tax (5.00%)" and "VAT (0.00%)"; large "Pay online" button although only Cash is enabled (not clicked — gateway rule). |
| Settings — charges | OK | POST meals/settings 200 (PUT / PATCH 405). tax −5 / VAT 150 -> 422. Old settings-save 422 not seen. |
| Settings — screen | P2 | Opening / closing time empty, time zone list still offers UTC; quick link "Payment settings" exists but is not mentioned in Collect payment. |
| Overview | OK | "Today orders BDT 3,451.38 — 9 orders", "Collected BDT 3,451.38", "Not paid yet BDT 0", "Needs approval 0" = API. |
| Orders tab KPIs | OK | After round 1 + FO-088: Orders 8, Order value BDT 2,277, Collected BDT 2,024, Not paid yet BDT 253 = API. |
| Reports | BUG (P1) | Accepted orders BDT 2,991.38 "7 orders · avg BDT 427.34" correct. "Sales by day 3,037.38" = accepted + the not yet approved QR order 46. "By channel: Staff POS BDT 3,445.63" includes 3 cancelled orders (454.25). Order ledger: cancelled FO-089 / OFO-018 / OFO-017 show Balance BDT 46 / 299 / 109.25. "1 orders · 3 cancelled". API summary.average_order_value 344.56 = 3,445.63 / 10. |
| Cashbox link | OK | Cash meal payments are in main cashbox 23 as food_payment with the order number. |
| Sidebar badge | P2 | "Meals 1" stayed after the only pending order was approved. |
| Layout | P2 | After a hard reload the Meals sub-menu order (Overview, Orders, POS…) and tab order ("Settings" before "Cashbox") differ from the in-app order (Overview, POS, Orders… "Cashbox" before "Settings"). POS cart panel: Send button below the fold at 1568 px. |
| Pending Activity widget | BUG (P1, global) | Floating widget with other modules' housekeeping tasks re-opens after every reload / route change and covers the POS totals + Send button, the Orders KPI "Not paid yet" and the Approvals totals. |
| KOT / receipt print | NOT TESTED | opens the browser print dialog. |

### Orders and money (three rounds)

| Order | Type | Lines | Subtotal | Tax 5 % | Service 10 % | Discount | Total | Paid | Check |
|---|---|---|---|---|---|---|---|---|---|
| FO-2026-000085 | Dine-in T1 · 1S | Curry Full 350, Rice 180, Tea x2 80 | 610 | 30.5 | 61 | 0 | 701.5 | 701.5 cash (received 1000, change 298.50) | MATCH |
| OFO-2026-000016 | Takeaway | Lassi x2 190, Rice 180 | 370 | 18.5 | 37 | 0 | 425.5 | 425.5 cash (pay now) | MATCH |
| FO-2026-000086 | Dine-in Bar · B1 | Curry Half 200, Tea 40 | 240 | 12 | 24 | 0 | 276 | 100 + 176 cash | MATCH |
| FO-2026-000087 | Dine-in T1 · 2S 3S | Rice x2 360 + Tea 40 added later | 400 | 20 | 40 | 46 | 414 | 414 cash | MATCH |
| OFO-2026-000019 | Takeaway | Rice 180 | 180 | 9 | 18 | 0 | 207 | 207 cash | MATCH |
| OFO-2026-000017 | Takeaway | Lassi 95 | 95 | 4.75 | 9.5 | 0 | 109.25 | cancelled, unpaid | — |
| OFO-2026-000018 | Takeaway | Fish Fry 260 | 260 | 13 | 26 | 0 | 299 | rejected, unpaid | — |
| FO-2026-000088 | Room service (not on room bill) | Tea 40, Rice 180 | 220 | 11 | 22 | 0 | 253 | 253 cash | MATCH |
| FO-2026-000089 | Room service test | Tea 40 | 40 | 2 | 4 | 0 | 46 | cancelled, unpaid | — |
| OFO-2026-000020 | Takeaway, settings tax 0 / VAT 7.5 / service 5 | Curry Full 350, Lassi x3 285 | 635 | VAT 47.63 | 31.75 | 0 | 714.38 | 714.38 cash | MATCH (714.375 rounded up) |
| FO-2026-000090 | Table QR T1 · 4S | Tea 40 | 40 | 2 | 4 | 0 | 46 | 46 cash | MATCH |
| OFO-2026-000021 | Takeaway (recipe test) | Rice x2 360 | 360 | 18 | 36 | 0 | 414 | 414 cash | MATCH |

### Business logic checks

| Check | Expected | Actual | Result |
|---|---|---|---|
| Round 1 day totals (5 paid orders) | 2,024.00 | dashboard order_value 2024, collected 2024; orders summary 2024; reports revenue 2024; cashbox food rows 2,024 | MATCH |
| Round 2 (+ FO-088, OFO-020) | 2,991.38 | dashboard 2,991.38 / 7 orders; reports 2,991.38; cashbox food rows 2,991.38 | MATCH |
| Round 3 (+ FO-090, OFO-021) | 3,451.38 | Overview "BDT 3,451.38 · 9 orders", collected 3,451.38; cashbox food rows (10) 3,451.38 | MATCH |
| Category sales | sum of subtotals 1,800 (round 1) | QAN-C Food 13 qty / 1800 | MATCH |
| Food cost | my cost prices 622 (round 1), 880 (round 2) | 622 / 880 | MATCH |
| Average order value (API) | 2,991.38 / 7 = 427.34 | 344.56 (cancelled included); screen shows 427.34 | WRONG in API field |
| Reports by channel | 2,991.38 + 46 QR | Staff POS 3,445.63 (cancelled 454.25 included) | WRONG (P1) |
| Sales by day | accepted only 2,991.38 | 3,037.38 (waiting-approval order included) | WRONG (P1) |
| "Profit" | sales − cost | 1402 = collected incl. tax + service (2024) − food cost 622 | MISLEADING (P2) |
| Settings change applies to new orders only | new order 0 / 7.5 / 5; old orders unchanged | OFO-020 kept VAT 47.63 / service 31.75 after restore | MATCH |
| Commission on own restaurant cash (old C-MEAL-P0-01) | no commission | GET finance/ledger total 0 rows after all meal payments | NOT REPRODUCIBLE HERE (no commission rows; also no payment_collected rows — the ledger of this property is empty although the cashbox has room and food payments) |
| Meal to room bill | booking total + order total | not possible (see P0); roomfolio_posted_orders 0 | BLOCKED |
| Served dish reduces stock (trigger on_fulfilled) | QAN-C Rice −0.5 kg for 2 Fried Rice | 33.000 -> 33.000 | WRONG (see C-INV-P1-04) |
| Cash food order needs an open cashbox | refused when closed | 409 with clear message | MATCH |

Shared settings changed by me: Meals charges set to tax 0 / VAT 7.5 / service 5 at about 20:21 for one order, RESTORED about 15 seconds later; final GET meals/settings = 5 / 0 / 10, temporarily_paused false, kitchen_accepts, follow_existing_policy, on_fulfilled. Nothing else changed.

### UI/UX vs approved design (prototype src/components/hms/meals)

| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | Overview, POS, Orders, Kitchen, Menu, Tables & QR, Reports, Cashbox, Settings | same + separate "Approvals"; tab order changes after reload | PARTLY |
| Tables & QR — table types, seats, seat codes, shared table | types, seat codes on chairs | LIVE (table picture, 1S–4S, B1–B3, "Share the table") | MATCH (live, not "designed only") |
| POS — seat picking | pick seats, free / taken | live, table cards with seat chips | MATCH |
| POS — cart | compact, Send visible | cramped, Send below the fold, stuck dropdowns, floating widget on top | PARTLY |
| Pay sheet | discount (৳ or %) with reason, then cash / card / bKash / split / room; cash goes to the right cashbox | discount amount + reason, Cash only, no split, no partial, Post to Room tab unusable | NO (split / card / bKash / % discount = designed, not live) |
| Order detail | lines, service charge, VAT, add items | lines, tax, service charge, timeline without Served | PARTLY |
| Kitchen | oldest first | Queued / Preparing / Ready columns, sort, light handover modal | MATCH |
| Settings | 3 toggles + service % + VAT % | Profile / Ordering / Charges / Kitchen / Printing / QR appearance; Tax and VAT both | PARTLY |
| Currency | ৳ | "BDT 701.5", "BDT 701.50", "BDT 414" (decimals vary) | NO |
| Names | Restaurant & Bar | page "Restaurant & Bar", sidebar "Meals", breadcrumb "F&B" | NO |

### Old issues status (Module_Audit_2026-11-28 C-MEAL-*)

| ID | Old property 28 Nov | New account 28 Nov |
|---|---|---|
| C-MEAL-P0-01 commission on own restaurant cash | open | NOT REPRODUCIBLE HERE (ledger 0 rows) |
| C-MEAL-P1-01 old pending orders hidden in Approvals | open | NOT REPRODUCIBLE HERE (no old orders) |
| C-MEAL-P1-02 cancelled paid room-bill keeps money | open | NOT REPRODUCIBLE HERE (room bill impossible) |
| C-MEAL-P1-03 reports count cancelled / not approved | open | STILL THERE (By channel, Sales by day, ledger balance); daily_sales API now excludes cancelled |
| C-MEAL-P1-04 discount price ignored, can exceed price | open | STILL THERE (ignored); "exceeds price" not re-tested |
| C-MEAL-P1-05 room bill on not checked-in booking | open | STILL THERE in the guest list (posting itself impossible) |
| C-MEAL-P1-06 table status ignores open bills | open | FIXED / not seen (seats shown taken, freed after pay + delivered) |
| C-MEAL-P2-01 guest picker sticks | open | STILL THERE (worse in Room Service) |
| C-MEAL-P2-02 duplicate bKash method id | open | NOT REPRODUCIBLE HERE (only Cash) |
| C-MEAL-P2-03 payment header total after discount | open | NOT RE-TESTED in UI |
| C-MEAL-P2-04 paused menu no notice | open | NOT TESTED (pause not switched on this shared property) |
| C-MEAL-P2-05 timeline without Served | open | STILL THERE |
| C-MEAL-P2-06 cost not checked | open | NOT RE-TESTED |
| C-MEAL-P2-07 Cashbox tab leaves module, Tk. vs BDT | open | NOT RE-TESTED |
| MEAL names / "1 orders" / UTC / Tax + VAT / QR polish | open | STILL THERE |
| Dark handover overlay | open | FIXED (light modal) |

### Bugs

| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| C-MEAL-P0-01 | Meals cannot be charged to a room bill on a new account | POS -> Room Service -> Room list empty; pick guest QAN-A Rahim Walkin (CHECKED_IN, WBK-2026-000107); also Orders -> Collect payment -> Post to Room on FO-2026-000088 | Room / unit list of in-house stays; order linked to the booking; total added to the booking bill | Room "No matching options found.", Send disabled "Choose the room guest"; API stores room null + billing_type direct_payment; "No eligible room stay linked"; booking total unchanged 9550.00 | POS and order API must read the stay from accommodation_items / unit_ids (new unit model), not room_id; show unit name; allow guest-only selection. |
| C-MEAL-P1-01 | Reports count cancelled and not-approved orders | Reports (Today) | 2,991.38 everywhere | By channel Staff POS 3,445.63; Sales by day 3,037.38; cancelled rows Balance 46 / 299 / 109.25; API average 344.56 | Exclude cancelled / rejected / pending in every block; cancelled balance 0. |
| C-MEAL-P1-02 | Discount price never used | Lassi 95 / 85 in POS and QR | sell at 85 or remove the field | 95 everywhere | Use discount_price in order lines (POS, QR, API) or hide the field. |
| C-MEAL-P1-03 | Server accepts an order for an unavailable item | POST meals/orders with Fish Fry (is_available false) | 422 | 201 OFO-2026-000018 | Validate availability and channel on the server. |
| C-MEAL-P1-04 | Room-service guest list includes not checked-in bookings | POS Room Service guest list at 18:30 | CHECKED_IN only | WBK-2026-000108 CONFIRMED listed | Filter by in-house status. |
| C-MEAL-P1-05 | "Add sizes" option names invisible, wrong names saved | Menu -> Add item -> Add sizes -> type names | visible name inputs | 24 px inputs pre-filled "Regular" / "Large"; saved "HalfRegular", "FullLarge" | Fix the row grid (name flex 1, price fixed width); do not pre-fill silently. |
| C-MEAL-P1-06 | "Collect payment now" takes cash before the order is approved | POS takeaway, tick the box, Send for approval | pay after approval, or pay now only when POS auto-accepts | paid Cash while status is waiting approval; reject of a paid order NOT TESTED | Hide pay-now when approval is required, or define refund on reject. |
| C-MEAL-P1-07 | No partial / split payment and only Cash, no guidance | Collect payment | amount editable, cash + card / bKash split, link "Add payment methods" | Amount read-only, Cash only; API supports partially_paid | Bring the prototype pay sheet; link to Payment settings when only Cash exists. |
| C-MEAL-P1-08 | Guest / room dropdowns stay open and stack | POS: type guest + Enter; switch to Room Service | closes on choice / outside click / mode change | stays over the cart after send and refresh; two dropdowns on top of each other | Close on select, blur, mode change and after submit; reset search text. |
| C-MEAL-P1-09 | Floating "Pending Activity" widget covers money and action buttons | Any reload on POS / Orders / Approvals | stays collapsed once collapsed; never over primary buttons | re-opens every time, covers Total + Send for approval | Remember collapsed state; dock it away from action areas. |
| C-MEAL-P2-01 | Charges rules not chosen by the owner | discount 46 on 400; any takeaway | rule decided and shown; per service type | tax 20 / service 40 on full 400 after discount; 10 % service also on takeaway and QR by default | Decide rule; per-type switch; ask during first setup. |
| C-MEAL-P2-02 | Delivery buttons while delivery is off | POS | hidden | "Delivery", "New delivery" shown | Read service_types. |
| C-MEAL-P2-03 | Timeline stops at Ready for delivered orders | order detail | Served / Paid steps | 4 steps | FE. |
| C-MEAL-P2-04 | Size not shown on Approvals item line and Handover dialog | FO-085 | "Chicken Curry · Full" | only in notes box / kitchen card | FE. |
| C-MEAL-P2-05 | Short cash gives no message; confirm box un-ticks | Collect payment, received 500 | "Short by BDT 201.50" | Change BDT 0.00, disabled button | FE. |
| C-MEAL-P2-06 | Guest QR shows "Size: Regular" for a dish without sizes | Tea on QR checkout and status page | nothing | "Regular" / "Size: Regular" | Do not default a size label. |
| C-MEAL-P2-07 | Guest QR status: "Pay online" with only Cash enabled; Tax and VAT both; header code, dish-photo hero, fork icon instead of official logo | status page FO-090, QR menu | hidden when no gateway; one tax line; table name; official logo | as described | FE reads payment methods; brand files only. |
| C-MEAL-P2-08 | Two different tab / sub-menu orders; sidebar badge stale | reload vs in-app | one order; badge 0 | differs; "Meals 1" after approval | FE. |
| C-MEAL-P2-09 | Text / format | Reports, POS | "1 order"; one money format | "1 orders"; "BDT 701.5" vs "BDT 701.50"; names Meals / F&B / Restaurant & Bar; UTC in time zone list; empty-state "match these filters" with no data | FE. |
| C-MEAL-P2-10 | "Profit" = collected incl. tax and service − food cost | dashboard profit_today | net sales − cost | 1402 on 2024 collected | BE formula. |
| C-MEAL-P2-11 | Order numbers are global across hotels | first order of a new hotel | FO-…-000001 per hotel | FO-2026-000085, OFO-2026-000016 | Per-property sequence. |

---

## 2. Other Services

### First-use experience
- Today: "No services yet — Add your first service, like an airport transfer." + "Go to Service Catalog" (good). Catalog: "No services found" + "Add Service". Nothing pre-seeded (services 0, categories 0, resources 0, vendors 0; staff 5; payment methods Cash only).
- Settings default service_charge 0 / VAT 0 / max_discount 0 (Meals default is 5 / 10 on the same property).
- Add Service needs a category first ("Add a category first" + inline "New category" — works).

### Screens & functions tested

| Screen / function | Result | Evidence |
|---|---|---|
| Add category inline | OK | "QAN-C Transport" (id 8). |
| Add Service (UI) | OK / BUG | "QAN-C Airport Pickup" 1200, duration typed "45" -> saved and listed as "45" (no unit). No "Charged per" (hour / person / trip), no child price. "Horizon Experiences" text is gone (now "your website's experiences section"). Negative price 422. |
| Services fixed / per hour / free | OK | ids 11 (1200), 12 "QAN-C Bike Rental (per hour)" 150 — "per hour" only by name + quantity, 13 "QAN-C Welcome Drink (free)" 0. |
| New order — cash sale (UI) | OK | Airport Pickup x2, "Cash sale · paid now", "Cash posts to today's open Cashbox.", total BDT 2,400 -> POST other-services/orders 201 OSO-YX4PPOSKHA, toast "Cash sale recorded." |
| Cash sale — discount | OK | Bike Rental x3, discount 10 %: 450 − 45 = 405, paid (OSO-TGHFFVLZZR). Accepted although settings max_discount_percent is 0 (owner has approve_discounts). |
| Cash sale — free service | BUG (P1) | Welcome Drink (0) as cash sale: 422 "Cashbox movement amount must be greater than zero." No order saved. |
| Charge to booking (in-house guest) | OK | Airport Pickup on WBK-2026-000107: OSO-42JSOLSNT8, booking total 9,550.00 -> 10,750.00. Free drink on booking saved (0). |
| Cancel booking order (UI) | OK | OSO-LNY2X8DXAE (Bike x2 = 300): reason list, "Linked booking charge — The charge is removed from the guest's booking bill." -> POST .../32/cancel 200; booking 11,050.00 -> 10,750.00. |
| Cancel paid cash sale | OK / P2 | OSO-TGHFFVLZZR: cancel with refund_method null -> 200, payment_status refunded, refund_method "Cash", refund_amount 405 (server chose Cash itself; UI refund choice not seen). |
| Mark done | OK | OSO-42JSOLSNT8 -> completed. |
| Status after save | BUG (P1, old SRV-P1-01) | Every new order, nobody assigned, lands in "Active — Open work to deliver". |
| Order details | BUG (P1, old SRV-P1-02) | Close / Edit Order / Mark done + "Cancel this order"; no Assign / Start. Shows chip "On booking" and row "Payment: Unpaid" together. |
| Today board | PARTLY (old SRV-P1-07) | Scheduled / Assigned / Active / Done; no "New requests" / "To assign". |
| Orders tab KPIs | OK / P2 | Orders today 5, Sales today BDT 4,305 (= 2,400 + 405 + 1,200 + 300 + 0: booking charges counted as today's sales), Charged to bookings BDT 1,500. List only updated after pressing refresh. |
| Reports | OK | Order value BDT 3,600 / 3 orders (2,400 + 1,200 + 0; cancelled excluded); By service Airport Pickup 2 orders / qty 3 / BDT 3,600; "3 orders have nobody assigned." |
| Cash sale -> Cashbox | BUG (P0) | See business logic. |
| Cash sale -> Finance ledger | BUG (P1, old C-SRV-P1-01) | finance/ledger 0 rows. |
| Setup / Timeline / resources / vendor cost / edit order | NOT TESTED | time. |

### Business logic checks

| Check | Expected | Actual | Result |
|---|---|---|---|
| Charge to booking | +1,200 | 9,550.00 -> 10,750.00 | MATCH |
| Cancel booking charge | −300 | 11,050.00 -> 10,750.00 | MATCH |
| Cash sale total | 2 x 1,200 = 2,400; 3 x 150 − 10 % = 405 | 2,400.00; 405.00 | MATCH |
| Cash sale in Cashbox movements | row +2,400 (and +405 / −405) | GET cashbox/23/movements, all 33 rows at 20:28: no row for OSO-… / service. totals in 31,032.94 − out 10,086.49 = 20,946.45, current_balance 23,346.45 (difference 2,400.00). At 20:36: in 39,196.94 − out 11,866.49 = 27,330.45, balance 29,730.45 (difference 2,400.00 again). | WRONG (P0): balance moved, movement list and totals do not show it |
| Refund of cancelled cash sale in Cashbox | row −405 | no row | WRONG (part of P0) |
| Finance ledger | payment row 2,400 | 0 rows | WRONG (P1) |
| Reports order value | 3,600 | 3,600 | MATCH |
| Work status rule | new, unassigned -> "To assign" | "Active" | WRONG (P1) |

### UI/UX vs approved design (prototype src/components/hms/services)

| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | Today, Service Catalog, Orders, Reports, Setup | same | MATCH |
| Today board | New requests / To assign / Assigned / In progress / Done | Scheduled / Assigned / Active / Done | PARTLY |
| Order details | Assign, Start, Done | Mark done only | NO |
| New order | pay now by method or later; charge to booking | cash only or booking | PARTLY |
| Cancel | reason + refund method (Cash / Bank / bKash / Booking bill) for paid orders | reason; refund set by server | PARTLY |
| Add service | charged per, one duration | unit price + free-text duration | NO |
| Breadcrumb | module name | "Dashboard" / "Dashboard > Catalog" | NO |

### Old issues status

| ID | Old property | New account |
|---|---|---|
| C-SRV-P1-01 cash sale not in ledger | open | STILL THERE (and not in the cashbox movement list — new P0) |
| C-SRV-P1-02 / SRV-P1-01 assigned shown Active | open | STILL THERE |
| C-SRV-P1-03 / SRV-P1-02 no Assign / Start | open | STILL THERE |
| C-SRV-P1-04 cash only, no pay later | open | STILL THERE |
| C-SRV-P2-01 "Sales today" counts booking orders | open | STILL THERE (booking charges inside 4,305) |
| C-SRV-P2-02 same-name staff | open | NOT REPRODUCIBLE HERE |
| SRV-P1-05 no charged per / SRV-P1-06 durations / SRV-P1-07 no New requests / SRV-P2-10 OSO-random numbers | open | STILL THERE |
| SRV-P2-15 "Horizon Experiences" | open | FIXED (text gone) |

### Bugs

| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| C-SRV-P0-01 | Service cash sale (and its refund) is not in the Cashbox movement list or totals, but the balance changes | New order -> Cash sale 2,400 (OSO-YX4PPOSKHA); cash sale 405 then cancel (OSO-TGHFFVLZZR); GET cashbox/23/movements | rows "Service payment +2,400", "+405", "Refund −405"; in − out = balance | no rows; balance is exactly 2,400.00 above in − out at two different times | Post service payments / refunds as normal cashbox movements (category service_payment) and include them in totals and in the list. |
| C-SRV-P1-01 | Service cash sales not in the Finance ledger | same | payment row | 0 rows | BE post, no commission. |
| C-SRV-P1-02 | Free service cannot be recorded as a walk-in sale | Cash sale of a BDT 0 service | saved as complimentary, no cashbox movement | 422 "Cashbox movement amount must be greater than zero." | Skip the cashbox movement when total is 0. |
| C-SRV-P1-03 | New unassigned order shown as Active | any new order | To assign / Assigned | Active | Status from assignee + start. |
| C-SRV-P1-04 | No Assign / Start in details | Order details | Assign, Start, Done | Mark done only | FE. |
| C-SRV-P1-05 | Cash only, no pay later, no method | New order -> Cash sale | cash / bKash / card, pay later | "Cash sale · paid now" | FE + BE. |
| C-SRV-P1-06 | No "charged per"; duration is free text | Add Service | per hour / person / trip; duration with unit | unit price; "45" | FE + BE. |
| C-SRV-P2-01 | "Sales today" includes booking charges | Orders tab | collected sales vs charged to bookings | 4,305 incl. 1,500 on bookings | Split. |
| C-SRV-P2-02 | Paid cash sale cancelled without asking refund method | cancel API with refund_method null | choice required | server sets Cash | Require choice. |
| C-SRV-P2-03 | Order details show "On booking" and "Payment: Unpaid" together; list needs manual refresh | details drawer | one clear payment state | both | FE. |
| C-SRV-P2-04 | Breadcrumb "Dashboard"; OSO-random order numbers; defaults 0 / 0 vs Meals 5 / 10 | — | module breadcrumb; readable numbers; one default rule | as described | FE / setup. |

---

## 3. Inventory

### First-use experience
- No forced setup. Already there (owner, 14:28–15:15): items Foultry Murgi (20 piece, 250, in "Alom store") and Kashmiri Rice (11 kg, 250), categories Chicken / Rice, supplier Hamim, stores Main Store + Alom store. Stock value BDT 7,750.00 = 20 x 250 + 11 x 250.
- Recipes, counts, purchase orders: clear empty states ("No recipes yet", "No counts yet").
- Confusing: Issue drawer opens on the first item with Store = Main Store and shows "Balance 0 piece" for Foultry Murgi (its 20 pieces are in the other store); Stock KPI "Low Stock 0" next to banner "1 item to reorder" and "Out of Stock 1" after adding an item with 0 stock.

### Screens & functions tested

| Screen / function | Result | Evidence |
|---|---|---|
| Add Item (UI) | OK | "QAN-C Rice" kg, reorder 5, cost 0, opening 0: POST inventory/items 201 (id 13), toast "Inventory item added." No SKU -> list shows "kg" under the name (old INV-P2-02). |
| Units | P2 (old INV-P2-01) | UI list: piece, kg, litre, packet, box. API accepts any text ("gram" 201). |
| Items with opening stock | OK | Chicken 10 kg @300, Tea Leaf 6 packet @80, Oil 5 litre @190, Egg 24 piece @12 (buy unit dozen x12): 201 each, "Opening stock" rows in History. Negative opening 422. |
| Suggested to order | OK | "3 items are at or below reorder level…": Rice has 0 -> 10 kg, Tea Leaf has 6 -> 10 packet, Egg has 24 -> 36 piece; Rice left the list after PO-0001. |
| New Purchase Order (UI) | OK / BUG | Hamim, Main Store, Rice 10 kg @60 -> POST inventory/purchase-orders 201 PO-0001 "approved" (po_needs_approval false), Total BDT 600.00. Drawer title and X are hidden under the top bar (only "Submitted orders are approved and ready to receive." visible); dark backdrop; cost field shows "060". |
| Receive goods (UI) | OK | "10 kg still due" (unit now shown), invoice QAN-C-INV-1 -> POST .../3/receive 200 GRN-0001 "Order fully received." Stock 10, cost 60. Header hidden as above. |
| Weighted average — case 1 | OK (old P0 fixed) | Rice 10 kg @60 + PO-0002 30 kg @80 -> unit_cost 75.00 = (600 + 2,400) / 40. |
| Weighted average — case 2 (partial receipt) | OK | Chicken 10 kg @300 + PO-0003 5 kg @360, received 2 -> 12 kg, cost 310.00 = (3,000 + 720) / 12; message "Received. Some items are still due." |
| Weighted average — cases 3 and 4 | OK | Oil 5 @190 + PO-0004 15 @210 -> 20 litre, 205.00. Direct stock-in (no PO) Tea Leaf 6 @80 + 6 @100 -> 90.00. |
| GRN -> supplier bill | BUG (P1, old C-INV-P1-01) | GET operations/expenses: 15 expenses, 0 with inventory_goods_receipt_id. GRN-0001…0004 = 600 + 2,400 + 720 + 3,150 = 6,870 owed to Hamim, no bill, no "Create bill" button. |
| Issue (UI) — more than stock | OK | Rice 50 kg: POST inventory/movements 422 "Only 40 kg of QAN-C Rice is in Main Store." shown under the field; "Discard your changes?" bar on close. |
| Issue form content | BUG (P1, old C-INV-P1-03) | Issue / Wastage show Supplier + Unit Cost + "A unit cost entered here replaces the item's current unit cost." Server ignores it (issue of Chicken with unit_cost 999 left cost 310.00) — the text is wrong for issue and for receive (receive is weighted). |
| Issue / use | OK | Rice −4 kg (ref "QAN-C kitchen use") -> 36. |
| Wastage without reason | BUG (P1, old C-INV-P1-02) | Rice wastage 1 kg, note null -> 201; History note "-". |
| Wastage with reason | OK | "QAN-C spoiled" -> 34. |
| Negative quantity / bad type | OK | 422. |
| Stock count (UI) | OK | "Start count" -> CNT-0001 Main Store, 8 lines with "System n". Entered Oil 20 "Match", Rice 33 "−1 kg", Tea Leaf 13 "+1 packet". "Post count" stays disabled until every line has a number. Post: PUT inventory/counts/2 200 "Count sent for review." + POST .../post 200 "Count posted. 2 item(s) adjusted." List: "Posted +BDT 15.00" = −1 x 75 + 1 x 90. No separate review screen before posting. |
| Transfer | OK | Oil 4 litre Main -> Alom: 201 "Stock transferred."; stock {Main 16, Alom 4}, total 20. |
| Recipe (UI) | OK | "QAN-C Fried Rice", Main Store, price 180, Rice 0.25 kg: "Food cost BDT 18.75 · 10.4%" -> POST inventory/recipes 201. Dish name is free text; no link to a Meals menu item (recipe has no menu_item_id). |
| Record sales (manual) | OK | 3 portions -> SALE-0001, Rice 33 -> 32.25, food cost 56.25; 500 portions -> 422 "Not enough QAN-C Rice in Main Store: needs 125 kg, has 32.25. Transfer stock first." |
| Meal sold in POS reduces stock | BUG (P1) | OFO-2026-000021: 2 x QAN-C Fried Rice delivered and paid; Rice stayed 33.000 (Meals setting stock_deduction_trigger "on_fulfilled"). |
| History | OK / P2 | 21 rows, Asia/Dhaka, "history can't be edited or deleted". Transfer rows: Main "−4 litre · 16 litre" (store balance), Alom "+4 litre · 20 litre" (property total) — mixed (old INV-P2-12). |
| Reports | OK | Estimated Stock Value BDT 19,137.75; Needs Attention 1 (QAN-C Egg 24 piece, reorder 30, short 6); Cost of goods used "Uncategorized BDT 816.25"; by store Alom BDT 5,820.00 + Main BDT 13,317.75. |
| Low stock | OK | Egg 24 <= 30 -> low_stock_count 1; Tea Leaf 13 > 8 not listed. |
| Breadcrumbs | P2 | "Dashboard", "Dashboard > Purchase", "Dashboard > Count", "Dashboard > Recipes". |
| Setup, CSV / PDF export, "Send to Accounts", buying-unit conversion on PO, cancel PO, item edit | NOT TESTED | time; exports open downloads. |

### Business logic checks

| Check | Expected | Actual | Result |
|---|---|---|---|
| Weighted average x4 | 75 / 310 / 205 / 90 | 75.00 / 310.00 / 205.00 / 90.00 | MATCH (old C-INV-P0-01 FIXED) |
| Rice quantity trail | 0 + 10 + 30 − 4 − 1 − 1 − 1 (count) − 0.75 (recipe) = 32.25 | 32.250 | MATCH |
| Stock value = sum qty x cost | 5,000 + 2,750 + 3,410 + 288 + 1 + 4,100 + 32.25 x 75 + 1,170 = 19,137.75 | 19,137.75 (API and screen) | MATCH |
| Value by store | Alom 5,000 + 4 x 205 = 5,820; Main 13,317.75 | same | MATCH |
| Cost of goods used | 4 x 75 + 75 + 75 + 1 x 310 + 56.25 = 816.25 | 816.25 | MATCH |
| Count variance value | −75 + 90 = +15 | "+BDT 15.00" | MATCH |
| Negative stock | refused (allow_negative_stock false) | 422 on issue and on recipe sale | MATCH |
| Transfer keeps total | 20 | 16 + 4 | MATCH |
| GRN creates supplier bill | 4 bills, 6,870 | none | WRONG (P1) |
| Dish sale reduces stock | −0.5 kg | 0 | WRONG (P1) |
| Wastage needs a reason | required | saved without | WRONG (P1) |

### UI/UX vs approved design (prototype src/components/hms/inventory)

| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | Stock, Purchase orders, Stock count, Recipes & sales, History, Reports, Setup | same | MATCH |
| Add Item | cost text "weighted average when you receive stock" | 5 units; hint "Enter 0 if this item has no stock yet." | PARTLY |
| Receive / Issue text | weighted average | behaviour is weighted, text still says "replaces the item's current unit cost" | NO (text) |
| Issue / Wastage | no supplier / cost; reason for wastage | supplier + cost shown; reason optional | NO |
| PO / Receive / Recipe / Count drawers | title visible, light backdrop | title hidden under the top bar, dark backdrop | NO |
| Stock count | count, review differences, post | count + post in one step, variance per line, value on the list | PARTLY |
| Reports | value, low stock, movements, COGS, by store | same | MATCH |

### Old issues status

| ID | Old property | New account |
|---|---|---|
| C-INV-P0-01 no weighted average | open | FIXED (4 cases) |
| C-INV-P1-01 GRN no supplier bill | open | STILL THERE |
| C-INV-P1-02 wastage without reason | open | STILL THERE |
| C-INV-P1-03 Issue / Wastage show cost + supplier | open | STILL THERE (server now ignores the cost) |
| C-INV-P1-04 drawer header hidden | open | STILL THERE (PO, receive, recipe, count) |
| INV-P1-07 recipes not linked to Meals | open | STILL THERE |
| C-INV-P2-01 history balance mixed | open | STILL THERE |
| C-INV-P2-02 no auto SKU / short units / hint | open | STILL THERE; default first item also on Issue |
| INV-P2-09 "5 still due" without unit | open | FIXED ("10 kg still due") |
| INV-P2-11 count without review | partly | PARTLY (variance shown per line, posted in one click) |

### Bugs

| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| C-INV-P1-01 | Goods receipt creates no supplier bill | PO-0001…0004 -> Receive goods | Expense "Supplier bill GRN-000n" due to Hamim, or a "Create bill" button | 0 expenses with a GRN id; 6,870 not in payables | BE create draft bill per GRN; FE link on PO. |
| C-INV-P1-02 | Wastage saved without a reason | Wastage 1 kg, empty note | required | 201 | FE + BE required for wastage and count adjustment. |
| C-INV-P1-03 | Issue / Wastage / Receive text and fields are wrong | Issue drawer | no supplier / cost on issue; "cost is averaged" on receive | supplier + cost + "replaces the item's current unit cost" | Hide on issue / wastage; fix copy. |
| C-INV-P1-04 | Selling a dish never reduces stock; recipes are not linked to menu items | sell 2 x Fried Rice in POS (trigger on_fulfilled), recipe exists with the same name | Rice −0.5 kg | no change; recipe has no menu link; manual "Record sales" only | Add menu item picker on recipe; deduct on fulfilled. |
| C-INV-P1-05 | Drawer header hidden under the top bar | New order, Receive goods, Add recipe, Stock count | title + X visible | hidden; only the subtitle shows | Top offset / z-index. |
| C-INV-P2-01 | History balance mixes store and property totals | after transfer | store balance on both rows | 16 (store) and 20 (property) | Use store balance. |
| C-INV-P2-02 | Stock KPI wording | new item with 0 stock | Low stock 1 or clear split | "Low Stock 0", banner "1 item to reorder", "Out of Stock 1" | Align wording. |
| C-INV-P2-03 | Issue drawer pre-selects first item + Main Store | open Issue | empty item, or store with stock | "Foultry Murgi · Balance 0 piece" | No default item; default to a store that has stock. |
| C-INV-P2-04 | No auto SKU ("kg" shown as SKU); short unit list in UI while API accepts any unit | Add Item | SKU auto; same unit list on both sides | "kg" under name; "gram" accepted by API | FE + BE validation. |
| C-INV-P2-05 | Cost field "060"; dark drawer backdrops; breadcrumbs "Dashboard > Purchase / Count / Recipes"; COGS "Uncategorized" | PO drawer, tabs, Reports | clean number; light backdrop; "Inventory > …" | as described | FE. |
| C-INV-P2-06 | Stock count cannot be posted until every line is filled; no review step | count 3 of 8 lines | post counted lines or a clear review screen | Post disabled; one click posts | Decide rule; add review summary. |

---

## Payments recorded (for the money agent)

All Cash, main cashbox CB-2026-000023 (id 23), posted time Asia/Dhaka.

| Cashbox movement ID | Amount | Method | Time | Record |
|---|---|---|---|---|
| 99 | 701.50 | Cash | 18:24:07 | FO-2026-000085 |
| 110 | 425.50 | Cash | 18:25:15 | OFO-2026-000016 |
| 112 | 207.00 | Cash | 18:27:13 | OFO-2026-000019 |
| 113 | 100.00 | Cash | 18:27:21 | FO-2026-000086 (part) |
| 115 | 176.00 | Cash | 18:27:33 | FO-2026-000086 (rest) |
| 116 | 414.00 | Cash | 18:27:33 | FO-2026-000087 (after discount 46) |
| 124 | 253.00 | Cash | 20:21:35 | FO-2026-000088 |
| 125 | 714.38 | Cash | 20:21:53 | OFO-2026-000020 |
| 127 | 46.00 | Cash | 20:24:31 | FO-2026-000090 (QR) |
| 135 | 414.00 | Cash | 20:33:13 | OFO-2026-000021 |
| (no movement row) | 2,400.00 | Cash | about 20:26 | Service order OSO-YX4PPOSKHA (id 27) |
| (no movement row) | 405.00 in, 405.00 refunded | Cash | about 20:26–20:28 | Service order OSO-TGHFFVLZZR (id 28), cancelled |

Meals cash total 3,451.38 (10 rows). Services cash net 2,400.00 (not in the movement list). Booking WBK-2026-000107 (agent A): my service charges raised its total from 9,550.00 to 10,750.00 (OSO-42JSOLSNT8 +1,200 completed; OSO-MFHYKOEZVR +0; OSO-LNY2X8DXAE +300 then cancelled).
No expense, gateway payment, settlement or online payment was made.

## Test data created (all on HTL-000052)

| Module | Record | State left |
|---|---|---|
| Meals | Tables QAN-C T1 (id 9), QAN-C Bar (id 10) | active, all seats free |
| Meals | Category QAN-C Food (id 16) | active |
| Meals | Items QAN-C Chicken Curry (21, Size Half / Full), QAN-C Fried Rice (22), QAN-C Tea (23), QAN-C Lassi (24, discount 85), QAN-C Fish Fry (25, unavailable) | active |
| Meals | Orders FO-2026-000085, 086, 087, 088, 090; OFO-2026-000016, 019, 020, 021 | delivered + paid |
| Meals | Orders OFO-2026-000017, OFO-2026-000018, FO-2026-000089 | cancelled, unpaid |
| Services | Category QAN-C Transport (8); services QAN-C Airport Pickup (11), QAN-C Bike Rental (per hour) (12), QAN-C Welcome Drink (free) (13) | active |
| Services | OSO-YX4PPOSKHA (27) cash 2,400 | paid, Active |
| Services | OSO-TGHFFVLZZR (28) cash 405 | cancelled, refunded |
| Services | OSO-42JSOLSNT8 (30) on WBK-2026-000107, 1,200 | completed, on booking |
| Services | OSO-MFHYKOEZVR (31) on WBK-2026-000107, 0 | Active, on booking |
| Services | OSO-LNY2X8DXAE (32) on WBK-2026-000107, 300 | cancelled |
| Inventory | Items QAN-C Rice (13) 32.25 kg @75, QAN-C Chicken (14) 11 kg @310, QAN-C Tea Leaf (15) 13 packet @90, QAN-C Oil (16) 20 litre @205 (Main 16, Alom 4), QAN-C Egg (17) 24 piece @12, QAN-C Gram Test (18) 1 gram @1 | active |
| Inventory | PO-0001 (600), PO-0002 (2,400), PO-0004 (3,150) received; PO-0003 (5 kg Chicken, 2 received, 3 due); GRN-0001…0004; supplier Hamim (owner's record, used only as PO supplier) | as stated |
| Inventory | Movements: issue 4 kg Rice, wastage 1 + 1 kg Rice, issue 1 kg Chicken, direct receive 6 packet Tea Leaf, transfer 4 litre Oil; count CNT-0001 (Rice −1, Tea Leaf +1; owner's items counted at system value, no change); recipe QAN-C Fried Rice (2); SALE-0001 (3 portions) | posted |
| Settings | Meals charges changed for about 15 s, restored to 5 / 0 / 10 | restored |

Not mine and not changed: menu items Absolute Bodka, Khacci Biriyani; inventory items Foultry Murgi, Kashmiri Rice (their stock is unchanged); bookings of agent A (only service charges added to WBK-2026-000107 as the brief asked).

## Not tested (why)
- Meal on a room bill, cancel of a paid room-bill order: blocked by C-MEAL-P0-01.
- A second manual payment method (bKash / card / bank): only Cash is enabled on this property; enabling a method is a shared Hotel Settings change outside my modules.
- Reject / cancel of an already paid meal order (refund path), split payment, void: no UI for split; refund path left out to avoid unplanned cash-out rows.
- Guest "Pay online": payment gateway (safety rule).
- Pause ordering, POS "auto accept" / "require counter approval" policy switch: shared setting, left as found.
- KOT / receipt / QR print, CSV / PDF export, Inventory "Send to Accounts": open print / download dialogs or post to accounts.
- Roles and permissions (cashier discount limit 10 %), narrow / phone layout.
- Services Setup, Timeline, resources, vendor cost, edit order. Inventory Setup, buying-unit conversion on a PO, PO cancel, item edit.
- The live prototype tab was not opened; the design comparison uses the prototype source in /home/claude/wt/preview/src/components/hms/{meals,services,inventory}.
- In the UI I clicked seats 1S and 2S for FO-085 but the request carried only ["1S"]; not repeated, so not reported as a bug.
