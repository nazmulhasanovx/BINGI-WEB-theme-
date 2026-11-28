# R2 — UI/UX compare: live HMS vs new HMS prototype (agent U, 28 Nov 2026)

Method (read-only, no data created):
- Live: https://hms.bingi.app, new owner account (property "Hotel Noorjahan", plan Ultra, 4 units). The shared Chrome window is only **500 px wide** (other agents work in it, so I did not resize). To see the live **desktop** layout I loaded each live route in a same-origin iframe at **1568 px** and scaled it to fit (screens in `R2_UI_shots/` are these scaled 1568-px views; text is small, use zoom). DOM text (headings, tabs, buttons, table headers) was read from the same iframe.
- Prototype: https://claude.ai/artifact/Lf55YctfZstU6D43HpAiBd — viewed in my own tab at the window's 400 px width (= prototype **mobile** layout; deep links `#/hms/<route>` do not route inside the artifact, so I navigated with its menu). Prototype **desktop** names/tabs/sub-pages were taken from the prototype source `/home/claude/wt/preview/src/components/hms/` (Shell.tsx GROUPS + SUBS).
- Live mobile layout (500 px) was seen for Dashboard and Website. Prototype was looked at directly for Dashboard, Bookings, Calendar, New booking, Rooms, Guests, Restaurant overview, POS and the mobile menu; other prototype screens were compared from source.
- Screenshots folder: `/home/claude/wt/qa/docs/qa/New_Account_Audit_2026-11-28/R2_UI_shots/` (one live shot per screen). Read-only: no data created or changed.
- Verdict scale: MATCH / PARTLY / NO.

## Summary table

| # | Screen | Verdict | Biggest difference | Screenshot |
|---|---|---|---|---|
| 1 | Dashboard | PARTLY | "Today's priorities" instead of Morning summary; fee % shown without "Booking fees" label; arrivals list includes a checked-out guest, KPI 4 vs list 3; 1-column KPIs on mobile | 01_dashboard_live_desktop.jpg |
| 2 | Bookings list | PARTLY (close) | No "Needs attention" banner; unit code "MAIN-F3-101308" instead of room no.; KPI 0-flash while loading | 02_bookings_list_live.jpg |
| 3 | Booking calendar | MATCH | Defaults to Simple (no prices); unit codes truncated | 03_booking_calendar_live.jpg |
| 4 | Booking detail | MATCH | Crumb "Reservations"; unit code | 04_booking_detail_live.jpg |
| 5 | New booking / Walk-in | PARTLY | 4 sources vs 7; ৳ here vs BDT elsewhere; no "x of y free"/meal chip | 05_new_booking_live.jpg, 05b_walkin_live.jpg |
| 6 | Rooms | MATCH | Title "Room / Accommodation"; no type filter; Out-of-order badge vs KPI 0 | 06_rooms_live.jpg |
| 7 | Housekeeping | PARTLY (close) | Floor map tab missing (3 vs 4 tabs) | 07_housekeeping_live.jpg |
| 8 | Guests | MATCH | Reviews "to reply" badge missing; Last stay = planned date | 08_guests_live.jpg |
| 9 | Restaurant overview | MATCH | 3 names (Meals / F&B / Restaurant & Bar); extra Approvals tab; paisa decimals | 09_restaurant_overview_live.jpg |
| 10 | POS | MATCH | Table names truncated | 10_pos_live.jpg |
| 11 | Orders | MATCH | Orders 12 vs Overview 9 (cancelled) unexplained | 11_orders_live.jpg |
| 12 | Kitchen | MATCH | Tall tinted empty lanes | 12_kitchen_live.jpg |
| 13 | Inventory | MATCH | Crumb "Dashboard"; Title Case | 13_inventory_live.jpg |
| 14 | Services | PARTLY | "Other Services"; tab order Catalog/Orders swapped; sidebar 6 vs page 5; crumb "Dashboard" | 14_services_live.jpg |
| 15 | Rates & Discounts | PARTLY | "Discounts & Rates"; extra Calendar sync tab; calendar opens on past weeks | 15_rates_live.jpg |
| 16 | Payments | PARTLY | Different KPI set; revenue counts cancelled booking; no source filter; "Tk." | 16_payments_live.jpg |
| 17 | Cashbox | MATCH | Crumb "Dashboard"; 3 date formats; Feb close on new account | 17_cashbox_live.jpg |
| 18 | Finance | PARTLY | 7 tabs vs 4 | 18_finance_live.jpg |
| 19 | Expenses | PARTLY | Title "Operations"; 11 KPI tiles vs 4 | 19_expenses_live.jpg |
| 20 | Reports | NO | 12-report centre vs 3 owner reports; Cash listed twice | 20_reports_live.jpg |
| 21 | Communication | MATCH | "Communication Center" vs "Messaging"; Sent today 157 vs 0 sent | 21_communication_live.jpg |
| 22 | Website | NO (overview) | /website/overview "This page couldn't load" (3/3); sub-pages match | 22a/22b/22c_website_*.jpg |
| 23 | Settings | MATCH | "Website & channels" missing; raw activity text | 23_settings_live.jpg |
| 24 | Staff | MATCH | Sidebar "Staff" vs title "Team & HR" | 24_staff_live.jpg |
| 25 | Sidebar Flat + Expandable | PARTLY | Same mechanics; 8 module names + 4 group names differ; default Expandable vs Flat; sub-lists ≠ page tabs | 25_sidebar_flat_live.jpg |
| 26 | Header | PARTLY | Wrong crumbs (Dashboard/F&B/Reservations); mobile header layout differs; Pending Activity overlay | (all shots) |

Count: MATCH 13 · PARTLY 11 · NO 2 (Reports, Website overview).

### Top fixes (in order)
1. Website overview crash (`/dashboard/website/overview`) — P1.
2. One naming map app-wide = prototype names (sidebar, title, crumb, mobile tab bar): Rooms/Accommodations, Restaurant & Bar, Team & HR, Services, Rates & Discounts, Expenses, Messaging, Website, Plan & Billing.
3. Breadcrumbs from the route map (fix "Dashboard" on Inventory/Services/Cashbox, "F&B", "Reservations").
4. One money format (prototype ৳ whole taka, or BDT everywhere) — today BDT, ৳ and Tk. all appear, plus paisa decimals.
5. Show room number/name instead of unit code (MAIN-F3-101308) in lists, calendar, housekeeping.
6. Pending Activity → into the bell, or a small dismissible pill.
7. Dashboard: label "Booking fees · plan"; arrivals list = today's arrivals only; 2×2 KPIs on mobile.
8. Sidebar sub-items generated from each page's tabs; default Flat for new accounts.

### Live does better than the prototype (keep)
- Desktop tables with Status/Due/Actions (Bookings, Guests, Orders, Payments, Dashboard arrivals) — denser and more useful than prototype cards.
- Bookings "All dates" filter; footer note "status, payment and cleaning are kept separate"; calendar "Show rooms not on sale".
- Booking detail money strip sub-lines (tax inclusive / % paid / last paid).
- New booking "Estimate — the server re-prices VAT, service charge and meals" (honest).
- Rooms: draft-unit warning + "Waiting for approval" card.
- Kitchen: Active/Scheduled/Completed counters + "Last updated".
- Reports: PDF/Excel/CSV export and per-table search.
- Cashbox: "covers the latest 30 of 41 entries" honesty line.
- Payments: Revenue trend chart (useful once there is history).


## Details per screen

### 1. Dashboard — PARTLY
Live: `/dashboard/dashboard` · shot `R2_UI_shots/01_dashboard_live_desktop.jpg` (+ `01b_dashboard_live_mobile500.jpg`)
- Same skeleton as prototype: greeting + date, 4 KPI tiles (Arriving today / Occupancy / Available rooms / Room revenue today) in the same pastel colours (peach, lilac, cream, mint), "Website & booking" card, "Arriving today (n)" list, "Team & inventory" card. Good.
- Prototype has a **Morning summary** card (owner text summary + SMS / Email / Send now + "Send every morning at 08:03"). Live has **"Today's priorities"** card instead (1 rooms need cleaning / 0 QR orders waiting / 0 attendance exceptions / progress bar / Open tasks). Different block.
- **Website & booking card**: prototype labels the three numbers **"Booking fees · Ultra"** → Marketplace 4% / Web booking 0.5% / Walk-in 0%. Live shows the same three percentages **without the "Booking fees" label**, so they read like booking-share stats (misleading). Live chips "Draft" + "Domain not connected" vs prototype "Published" + "Free BinGi address" (data state, OK).
- **Arriving today** — live heading says "(3)" but KPI tile says **4 Arriving today**; the list contains a **CHECKED OUT** guest (QAN-A Karim Paylater) and every Room cell is "—". Prototype list = only guests arriving today, with room number and paid status.
- Team & inventory: prototype rows Staff on duty / Low stock / **Restaurant orders today** + button "Open Staff"; live rows Staff on duty / Low stock / **Menu items 6** + button "View operations" (goes to Expenses). Naming drift.
- Header: live has "+ New property" red pill + expand icon + search "Search modules ⌘K" + EN + bell(9+) + avatar "Kawsar Alam" — prototype header is title + search + bell + avatar only (New booking is on the page). "New property" in the global header is louder than the prototype.
- **Pending Activity widget** (live only, bottom-right, red badge, "NEW ACTIVITY … Room housekeeping"): floats over content on every page; not in prototype. On mobile 500 px it covers the bottom-right of the KPI/list area.
- Mobile (500 px): live stacks the 4 KPI tiles one per row (4 tall cards before any content); prototype uses a **2×2 grid** — prototype is clearly better on phone.
- Live does better: arrivals as a real table with Status + Due + Open (more useful on desktop than prototype's one-line card).
- Fix: rename block to "Booking fees · <plan>"; Arriving list = today's arrivals only with room no.; KPI and list from one source; 2×2 KPI grid on mobile; make Pending Activity a collapsible pill.

### 2. Bookings list — PARTLY (close)
Live: `/dashboard/bookings` · shot `R2_UI_shots/02_bookings_list_live.jpg`
- Matches: title "Bookings" + "Manage your hotel reservations · Today …", 4 KPI cards (All bookings / Arrivals today / In house today + "x room free tonight" / Outstanding + "n bookings"), status tabs All / Arrivals / In House / Departures / Payment Due with counts, view switch **Table · Calendar · Room board · More**, search + All status + All sources, buttons Walk-in / Full screen / + New booking.
- Differences: live has extra "All dates" date filter (good). Prototype has a **"Needs attention · 1 booking — Show"** amber banner above the list; live has none. Live footer note "Booking status, payment and room cleaning are kept separate: Housekeeping · Payments" (good, not in prototype).
- Table: live columns Guest / Room-unit / Source / Stay / Status / Total / Paid / Due / Actions — dense but clear; unit shown as internal code **"MAIN-F3-101308"** (raw unit code, not a room number like "Room 105"). Due in red, "Open" + "…" actions. Prototype mobile = cards (name, room, dates, nights, BK-ref, status chip + source chip + Paid chip + primary action e.g. "Check out").
- Currency: live "BDT 13,050", prototype "৳3,44,…" (prototype truncates the Outstanding value in the 2-column KPI at 400 px — prototype bug).
- Loading: live first paints KPI **0 / 0 / 0 / BDT 0** with "Loading bookings…" before real data — zero-flash; use skeletons.
- Fix: show room number/name not unit code; add "Needs attention" banner; skeleton instead of 0 during load.

### 3. Booking calendar — MATCH (minor)
Live: `/dashboard/bookings/calendar` · shot `R2_UI_shots/03_booking_calendar_live.jpg`
- Same design as prototype: Today / ‹ › / date range "27 Nov – 10 Dec", **7 / 14 / 30 days**, **Simple · Details·prices**, legend chips with counts (In house, Arriving today, Leaving today, Checkout overdue, Booked, Not arrived, On hold, Checked out, Payment due, Out of order, Needs cleaning, Booked on another site), category header "Deluxe Room · 1 unit", a per-category availability row, unit rows with booking bars, help text at the bottom ("To book: tap the first night…"). Live also has "Show rooms not on sale (1)" (good, extra).
- Differences: (a) default mode is **Simple** on live → category row reads "Free · Full / 1 free" with no price; prototype default **Details·prices** row "Price · free" shows "12,000 / 4 free". (b) live unit labels are raw codes **"MAIN-F2-101201"**, truncated to "MAIN-F3-10…" in the narrow first column; prototype shows "101". (c) prototype has a "No room · 1 booking" unassigned lane at top; live explains dashed bars in help text instead. (d) live "Today" column highlight + red header matches.
- Fix: show unit short name/number (e.g. "101") and widen first column; default to Details·prices for owners.

### 4. Booking detail — MATCH (close)
Live: opened from list → `/dashboard/bookings` page view · shot `R2_UI_shots/04_booking_detail_live.jpg`
- Tabs identical to prototype in name and order: **Overview · Stay & room · Guest · Meals & services (count) · Bill & payments · Documents & messages · Activity**.
- Header matches: guest name, ref "WBK-2026-000107", chips Walk-in / In house / Partly paid, unit · type · dates · nights · guests, primary **Check out** (red) + Payment + Send to guest + "…"; 3-part money strip Total / Paid (green, "43% of total") / Balance (red, "Last paid…"). Overview cards Stay / Guest (ID Missing in red) / Bill (Room & other charges 9,297 + Meals 253 + Services 1,200 = 10,750 ✔) / Meals & services.
- Differences: live breadcrumb reads **"Reservations › …"** in the header while sidebar and page say "Bookings" (naming drift; prototype crumb "Bookings › Booking"). Unit shown as code "MAIN-F3-101301". Live money strip has a sub-line under each value (tax inclusive / % / last paid) — nicer than prototype.
- Fix: breadcrumb "Bookings"; show room number.

### 5. New booking / Walk-in — PARTLY
Live: `/dashboard/bookings/new` + `/dashboard/bookings/walkin` · shots `R2_UI_shots/05_new_booking_live.jpg`, `05b_walkin_live.jpg`
- Matches: 4-step stepper (1 Rooms & rates · 2 Guest · 3 Meals & services (Optional) · 4 Payment & review), "Booking source" chips, Dates & guests with Adults/Children steppers and **1 / 2 / 3 / 7 nights** chips, room cards with photo + "Tap one or more", right Summary card with Total + red **Next**. Walk-in page = separate quick form (free room tonight, guest phone/name/ID, Pay later / Full now / Part now, "Save & check in") — same idea as prototype "Walk-in (quick check-in)".
- Differences: (a) **Booking source: live 4 chips (Walk-in, Phone, Agent, Corporate)** vs prototype 7 (Walk-in, Phone, **Website, Marketplace, OTA**, Agent, Corporate). (b) Room card: prototype shows price **per night + "4 of 8 free" + "Breakfast included"** chip; live shows "From ৳3,500 a night · stay calendar applies" + "Full"/"1 free" and lists the free unit code under the card. (c) Currency on this page is **৳** ("From ৳3,500", "Total ৳0") while the rest of live uses **BDT** → inconsistent. (d) Live summary note "Estimate — the server re-prices VAT, service charge and meals" (honest, good). (e) "Hold room for later" (prototype step 4) not visible on live step 1 — NOT TESTED further (read-only).
- Fix: one currency format app-wide; show "x of y free" and meal plan on room cards.

### 6. Rooms — MATCH (minor)
Live: `/dashboard/rooms` · shot `R2_UI_shots/06_rooms_live.jpg`
- Same structure: title + "Manage your rooms, prices and availability · <hotel>", tabs **Room types · Room numbers · Setup** (same 3, same order), green "Rooms in use: 5 · Package limit: 17 · 12 left" bar, 4 KPI cards (Total rooms / Available tonight / Booked tonight / Out of order·Maintenance), search + status filter + grid/list toggle, photo cards with status badge, "ROOM · PUBLISHED", "1 room: 101201 See rooms", guests/bed/amenity chips, "৳3,500 /night · ৳4,025 with service + VAT", Edit + "…".
- Differences: (a) title — prototype **"Accommodations"** (name follows property type), live **"Room / Accommodation"** (slash label in title, sidebar and breadcrumb). (b) prototype has an **"All types"** filter; live only status. (c) Live extra amber line "1 draft unit not bookable yet — Review in Room numbers" and a draft card "Waiting for approval" (good, explains drafts). (d) Live badge on Deluxe card reads **"Out of order"** while the KPI tile says **0 Out of order** — badge and KPI disagree (check data). (e) prototype badge text "4 of 8 available" vs live "1 of 1 available" / "Fully booked tonight" — same pattern.
- Fix: title "Rooms" or the property-type name (no slash); add type filter; align Out-of-order badge with KPI.

### 7. Housekeeping — PARTLY (close)
Live: `/dashboard/housekeeping` · shot `R2_UI_shots/07_housekeeping_live.jpg`
- Matches: subtitle "Cleaning tasks, maintenance and room checklists · 28 Nov", status strip **Pending → Cleaning → Awaiting inspection → Ready rooms**, "TEAM NOW" staff chips (Free/Busy), search + All floors + All staff, History, Cards/List toggle, task card (Unit, type · floor · Check-out cleaning, Pending, Not assigned / Assign someone, Due time, High, Checklist 0/8, View task, Assign…), footer "Check-out in Bookings makes the room dirty and opens a cleaning task".
- Differences: **tabs live 3 (Tasks · Maintenance · Checklist) vs prototype 4 (Tasks · Floor map · Maintenance · Checklist)** — Floor map missing on live. Unit title "Unit MAIN-F2-101201" (code) vs prototype room number.
- Fix: add Floor map tab (or hide it from prototype until built); show room number.

### 8. Guests — MATCH
Live: `/dashboard/guests` · shot `R2_UI_shots/08_guests_live.jpg`
- Same: title + "Everyone who stays with you, their visits and what they said.", red "+ Add guest", tabs **Guests (n) · Reviews (n)**, 4 KPI cards (In house now / Arriving / Returning guests / Average rating · n reviews) in blue/peach/green/cream, search, filter chips (All, In house, Arriving, Returning, VIP, ID missing, Blocked), list.
- Differences: live desktop = table (Guest+GST-id+ID badge / Phone / Now / Stays / Last stay / Paid / Open) — denser and more useful than prototype mobile list (name, phone · n stays, status chip). Prototype Reviews tab shows a red "16 to reply" badge; live shows count only. Live empty rating shows "—" (good). Text glitch in live row: "In house" chip and room type run together in DOM ("In houseStandard Double"; visually OK). Checked-out guest "Last stay 30 Nov 2026" = planned check-out date, not actual (guest left 28 Nov) — misleading.
- Prototype issue: "1 stays" (plural) in prototype list.
- Fix: Last stay = actual check-out date; reviews "to reply" badge.

### 9. Restaurant overview — MATCH (naming drift)
Live: `/dashboard/meals` · shot `R2_UI_shots/09_restaurant_overview_live.jpg`
- Same blocks/order as prototype: title **Restaurant & Bar** + "<hotel> · Restaurant", Today filter, Full screen, red + New order; 4 KPIs (Today orders / Collected / Not paid yet / Needs approval); cards Needs approval · Ready to serve · Kitchen now (Queued / Preparing / Ready + Cashbox Open); Recent orders table.
- Differences: (a) **three names for one module**: sidebar "Meals", breadcrumb "F&B", page title "Restaurant & Bar" (prototype: "Restaurant & Bar" everywhere). (b) **Tabs: live 10** (Overview, POS, Orders, **Approvals**, Kitchen, Menu, Tables & QR, Reports, Cashbox, Settings) vs prototype 9 (no Approvals — prototype handles approval as an Orders filter + Overview card); live sidebar sub-list also omits Approvals → tab and sidebar disagree. (c) Money shows **paisa decimals "BDT 3,451.38"**; prototype whole taka "৳22,872". (d) Recent orders on live = full table with From/Where/Items/Payment/Status (good on desktop).
- Fix: rename sidebar "Meals" + crumb "F&B" → "Restaurant & Bar"; drop Approvals tab (keep as filter) or add it to sidebar; round display to whole taka.

### 10. POS — MATCH
Live: `/dashboard/meals?tab=pos` · shot `R2_UI_shots/10_pos_live.jpg`
- Same: **Tables · Menu** switch, legend Free seat / Taken, "Tap a table to order on its free seats · tap an order to add dishes", table cards with seat chips (1S 2S…) and "x of y free", New room service / New takeaway / New delivery, right "New order" panel (Dine-in / Room service / Takeaway / Delivery, Table select, Guest optional, Note·service & payment, Subtotal/Tax/Service charge/Total, **Send for approval** + Save draft).
- Differences: table card title truncates ("QAN-…" for "QAN-C Bar") on desktop; live has a "Drafts" button (good). Prototype mobile stacks tables then order sheet; live desktop 2-column. No real gap.
- Fix: let table name wrap 2 lines.

### 11. Orders — MATCH
Live: `/dashboard/meals?tab=orders` · shot `R2_UI_shots/11_orders_live.jpg`
- Same: 4 KPIs (Orders / Order value / Collected / Not paid yet), search, Today, filters, status chips (All, Needs approval, Queued, Preparing, Ready, Served, Cancelled, Not paid) — prototype chips: All, Needs approval, In kitchen, Ready, Not paid, Served, Cancelled (live splits "In kitchen" into Queued + Preparing; fine). Table with checkbox, Order no + time, From (Staff POS / Table QR), Where, Items, Total, Payment, Status, View; pager "Rows 10 · Page 1 of 2".
- Differences: KPI "Orders 12" here vs Overview "9 orders" with the same BDT 3,451.38 (Overview excludes cancelled — say so). Paisa decimals again (BDT 714.38, 109.25).

### 12. Kitchen — MATCH
Live: `/dashboard/meals?tab=kitchen` · shot `R2_UI_shots/12_kitchen_live.jpg`
- Same 3 lanes Queued / Preparing / Ready with Oldest/Newest sort, Sound off toggle, empty text "No queued orders." Live extra: Active / Scheduled / Completed counters, Expand workspace, "Last updated 9:10 PM" (good). Lanes are tinted (cream/blue/green) full-height — on an empty day they are three tall empty coloured columns; prototype uses white cards with small empty text.
- Fix: cap empty lane height / neutral background when empty.

### 13. Inventory — MATCH (text case + crumb)
Live: `/dashboard/inventory` · shot `R2_UI_shots/13_inventory_live.jpg`
- Tabs identical to prototype in name and order: **Stock · Purchase orders · Stock count · Recipes & sales · History · Reports · Setup**. Same header actions (Add Item / Transfer / Issue / red Receive / …), amber "1 item to reorder – review what is short" bar, 3 KPI cards (Active Items + stock value / Low Stock / Out of Stock) with the same lilac/amber/red icons, "Stock Items — On hand across the property" table with store/category/status filters, status pills In stock / Low stock.
- Differences: (a) **breadcrumb says "Dashboard"** on the Inventory page (wrong crumb). (b) Title Case labels "Add Item", "Stock Items", "Low Stock", "Out of Stock", "Unit Cost" (prototype uses the same in KPIs but sentence case for buttons) — mixed case. (c) Unit cost with paisa "BDT 250.00". (d) Live footer "Showing 8 of 8 items" (good).
- Fix: crumb "Inventory"; sentence case; whole-taka display where price is whole.

### 14. Services — PARTLY
Live: `/dashboard/other-services` · shot `R2_UI_shots/14_services_live.jpg`
- Matches: Board with lanes **Scheduled · Assigned · Active · Done** with the same hints ("Booked for later, nobody assigned", "Staff knows, not started", "Open work to deliver", "Finished on this day"), **Board / Timeline** toggle, date picker, red "+ New Service Order", job cards with time, service, booking ref · guest, red Done button.
- Differences: (a) name **"Other Services"** (sidebar + title) vs prototype **"Services"**. (b) **Tab order**: live Today · **Service Catalog · Orders** · Reports · Setup vs prototype Today · **Orders · Service catalog** · Reports · Setup. (c) Live **sidebar sub-list has 6 items (Today, Orders, Service catalog, Categories, Reports, Setup)** but the page has 5 tabs (no Categories) and a different order → sidebar ≠ tabs. (d) **Breadcrumb "Dashboard"** (wrong). (e) "Service Catalog" Title Case vs sidebar "Service catalog".
- Fix: rename to "Services"; one tab list shared by sidebar and page (prototype order); crumb "Services".

### 15. Rates & Discounts — PARTLY
Live: `/dashboard/discounts` · shot `R2_UI_shots/15_rates_live.jpg`
- Matches: month calendar per room category on the left list (category, rooms, base, "Sold out tonight"), **Easy / Advanced** switch, Select range / Weekends / Whole month, day cells with ৳ price, legend, right panel "<Category> · default prices" (Base/night, Fri–Sat/night, Save weekend price, "Change base price in Room / Accommodation"), month stats card (Average night, Money made, Occupancy, Rooms left, Custom nights, Closed nights), Discounts card.
- Differences: (a) **name order flipped**: live "Discounts & Rates" (sidebar, title) vs prototype "Rates & Discounts". (b) Tabs: live **Rates & Availability · Calendar sync · Discounts · 0 active** (3) vs prototype **Rates calendar · Discounts · n active** (2; iCal lives in Settings). (c) Switch labels "Easy · by type / Advanced · all types" vs prototype "Easy · by category / Advanced · room by room". (d) Past days are shown greyed with prices (OK) but whole first 4 weeks are past → most of the visible calendar is disabled; prototype opens on the current fortnight. (e) Currency here ৳, elsewhere BDT.
- Fix: rename "Rates & Discounts"; start calendar at today (or hide past weeks); single currency format.

### 16. Payments — PARTLY
Live: `/dashboard/payments` · shot `R2_UI_shots/16_payments_live.jpg`
- Matches: title + "Every booking payment, what is still due, and refunds waiting", Print + red Export Report, period chips, KPI row, **Transactions · To collect · Refunds due** tabs (same 3 lists as prototype), search + method + status filters, transactions table (Date, Booking + PAY ref, Guest, Method + source, Gateway/transaction, Total, Paid, Payment pill).
- Differences: (a) **KPIs differ**: live Total Revenue / Total collected / Balance due / Average Transaction vs prototype **Collected / Refunded / Net received / Balance due**. Live "Total Revenue Tk. 39,500 · 5 bookings" includes the **cancelled** booking (WBK-2026-000109, QAN-A Selim Cancel, 5,750) — revenue label misleading. (b) Live has a **Revenue Trend** chart (3M/6M/1Y/ALL) + "By method" card ("Cash is counted in Cashbox") — prototype has no chart; on a new account the 6-month chart is a flat line with one spike (low value). (c) Prototype has a **source filter (Rooms / Restaurant / Services)**; live lists booking payments only. (d) Period chips order: live **All** · Today · 7 · 30 · 90 vs prototype Today · 7 · 30 · 90 · All. (e) **Currency "Tk."** here (third format after BDT and ৳). (f) "Partial Paid" / "Fully Paid" pills — prototype "Part paid / Paid".
- Fix: prototype KPI set (Collected / Refunded / Net / Balance due); exclude cancelled from revenue; add source filter; one currency format.

### 17. Cashbox — MATCH (format issues)
Live: `/dashboard/cashbox` · shot `R2_UI_shots/17_cashbox_live.jpg`
- Same as prototype: title + "Main cash drawer (front desk) · business date", tabs **Today · Movements · Closed days** (same), green open bar with **Cash in / Cash out / red Close day**, big "Cash in the drawer now (expected)" + Opening float / Cash in / Cash out parts, **Where cash came from** (green bars) / **Where cash went** (red bars), Recent movements table (Time, Activity, Reference, Method, Amount ±, Balance).
- Differences: (a) **breadcrumb "Dashboard"** (wrong). (b) Dates in 3 styles on one screen: "2026-11-28" (ISO), "11/28/2026, 2:57:18 PM" (US), "Nov 28" elsewhere. (c) Paisa "Tk. 26,730.45" and "Tk." prefix. (d) New-account text "Opening float includes cash kept at the **2026-02-01** close (CB-2026-000025)" — a brand-new property shows a February close (first-use oddity). (e) Live helper line "Cash in and out cover the latest 30 of 41 entries" (honest; good).
- Fix: crumb; one date format (28 Nov 2026, 2:57 PM); whole taka.

### 18. Finance — PARTLY
Live: `/dashboard/finance` · shot `R2_UI_shots/18_finance_live.jpg`
- Matches: title + "Money guests paid online through BinGi, fees, and payouts to you", Available balance card + Request payout (disabled at 0), KPI tiles (Paid online, Commission, Gateway fees, SMS & email, Refunded, Hotel payable, Pending settlement, Settled), "How to read your finance", Latest activity with empty state "No ledger entries yet".
- Differences: **tabs live 7** (Overview · Ledger · Payouts · Statement · **Commissions · Refunds · Subscription invoices**) vs prototype 4 (Overview · Ledger · Payouts · Statement). Live has 8 KPI tiles vs prototype 6. Label "Commission" vs prototype "BinGi booking fees". All zero on a new account — fine. "Billing →" button top-right (good link).
- Fix: fold Commissions/Refunds into Ledger filters, move Subscription invoices to Plan & Billing (as prototype).

### 19. Expenses — PARTLY
Live: `/dashboard/operations` · shot `R2_UI_shots/19_expenses_live.jpg`
- Matches: tabs Overview · Expenses (n) · Supplier bills · Payees · Categories & rules (+ live "Audit log" ≈ prototype "Activity"), red + New expense, period chips, "Where the money went", "Needs approval" with Approve buttons, Recent expenses.
- Differences: (a) **Name: sidebar "Expenses" but page title "Operations"** (prototype "Expenses" everywhere); dashboard button "View operations" also points here. (b) **11 KPI tiles** in 3 rows (Expenses approved+paid, Paid Amount, Due Amount, Awaiting Approval, Pending Approvals, Approved, Rejected, Completed, Collected, Net…) vs prototype **4** (Spent / To pay / Waiting approval / Left after costs) — live is heavy for owners. (c) Extra "Operations settings" card and "Collected vs expenses" list on overview; "Expense trend" is a list of days, mostly BDT 0.00. (d) Title Case "Paid Amount", "Due Amount".
- Fix: title "Expenses"; reduce to the prototype's 4 KPIs; move settings to Categories & rules.

### 20. Reports — NO (different concept)
Live: `/dashboard/reports` · shot `R2_UI_shots/20_reports_live.jpg`
- Live = report centre: "One date range for every report. Export what you see." + PDF / Excel / Print, period chips (Today … Custom Range, shown as ISO "2026-11-28 to 2026-11-28"), left list of **12 reports** in groups SALES (Master Sales, Daily Sales, Sales Register, Dashboard Summary, Revenue Report) / ROOMS (Booking, Occupancy, Guest) / MONEY (Payment, Expense) / DEPARTMENTS (Meal); Daily Sales Summary = 12 KPI tiles + bar chart + donut + 3 tables with per-table search/CSV.
- Prototype = **3 owner reports** (Daily sales · Revenue & profit · Occupancy, ADR, RevPAR) in plain language. Live has no "profit" view and no ADR/RevPAR headline.
- Live sidebar sub-list (Daily sales, Master sales, Revenue, Bookings, Occupancy, Payments, Expenses, Restaurant = 8) ≠ page list (12). Title Case "Last 7 Days", "Custom Range".
- Data glitch visible in UI: "Collections by Payment Method · 2 rows" shows **Cash twice** (Cash 15 txns BDT 28,151.38 and Cash 3 txns BDT 2,400.00) — same method split in two rows.
- Live does better: exports (PDF/Excel/CSV) and per-table search — keep.
- Fix: add the 3 prototype owner reports on top ("Owner view"), keep the 12 as "All reports"; merge duplicate Cash rows; sidebar = page list.

### 21. Communication — MATCH (name)
Live: `/dashboard/communication` · shot `R2_UI_shots/21_communication_live.jpg`
- Tabs identical to prototype: **Overview · Automatic messages · Delivery · Credits · History · Delivery report**; same subtitle; amber "Email and SMS credits are low — Buy credits"; 4 KPI cards (Email credits / SMS credits / Sent today / Cost this month); 3 info cards (n automatic messages on / 0 failed in last 30 days / Buy credits).
- Differences: name **"Communication Center"** (sidebar + title) vs prototype **"Messaging"**. Numbers contradict each other on one screen: credits **0 / 0**, "Sent today **157** (Email 74 · SMS 83)" but "Cost this month BDT 0.00 · **0 email · 0 SMS sent** · all within free credits".
- Fix: rename "Messaging"; make Sent today and Cost this month use the same counter.

### 22. Website — NO (overview crashes) / sub-pages MATCH
Live: `/dashboard/website` → redirects to `/dashboard/website/overview` · shots `R2_UI_shots/22a_website_live_error_first_load.jpg`, `22b_website_live_error_toplevel_mobile.jpg`, `22c_website_design_live.jpg`
- **Website overview does not load**: "This page couldn't load — Reload / Back", 3 tries (2 in 1568-px frame, 1 top-level 500-px tab, ~21:05–21:10). The error page also drops the whole app shell (no sidebar/header). Sidebar "Website Management" and dashboard "Manage website" both land here. (P1)
- `/dashboard/website/design` works and matches the prototype: inner left nav identical (Overview · Design: Theme & Style, Homepage, Pages & Menu, Photos · Content: Rooms, Services & Dining, Offers, Reviews, Contact & Policies · Bookings: Booking Engine, Inquiries · Settings: Google & Sharing, Domain, Languages, Online On/Off · Publish), top bar with site address + "2 changes not published" + Preview + red Publish, theme cards NEST / COTTAGE / BUNK / CITY / VILLA / FLAT / ESCAPE / GRAND with plan tags, Colour swatches, Heading font Modern/Classic, Logo.
- Differences: name "Website Management" vs prototype "Website"; live sidebar sub-list (Overview, Theme & style, Homepage, Rooms, Booking engine, Inquiries, Reviews, Domain, Online on/off, Publish) is a shortened copy of the inner nav — two navs for the same pages.
- Fix: fix overview crash; rename "Website"; in Expandable mode show only 4–5 key sub-pages (prototype: Overview, Theme & style, Rooms, Booking engine, Inquiries, Reviews, Online on/off).

### 23. Settings — MATCH
Live: `/dashboard/settings` · shot `R2_UI_shots/23_settings_live.jpg`
- Same 2-pane layout as prototype: search settings + grouped left list (Property: Property profile, Branding, Language & region · Stay & operations: Booking policies, Taxes & pricing, Housekeeping rules, Restaurant & inventory · Online: How guests book · Money: Guest payments, Invoices & documents · Messages: Guest messages · Access: Users & roles, Security, Properties · System: Activity log, My preferences); Overview = "Setup checklist 3 of 8" with progress bar and Set up links + "Recent changes".
- Differences: prototype Online group also has **"Website & channels"** — missing on live. Recent changes text is raw/lower-case and has no currency: "recorded payment of 730.00 on expense", "created expense from supplier bill". Plan tag "Ultra" chip next to hotel name (good).
- Fix: add Website & channels; format activity lines ("Payment BDT 730 recorded on expense EXP-…").

### 24. Staff (Team & HR) — MATCH (name)
Live: `/dashboard/staff` · shot `R2_UI_shots/24_staff_live.jpg`
- Same as prototype Team overview: **Easy / Full HR** switch, Settings, red + Add staff, tabs Overview · People · Attendance · Schedule · More▾, search + date, 4 KPIs (Total staff / Present / On leave / Needs attention), Today's duty (empty state "No departments to show yet. Add departments and a roster…"), People updates, Pending approvals list (Leave requests, Attendance corrections, Overtime, Shift swap, Salary advances, Payroll runs), Attendance method card, Recent activity.
- Differences: sidebar label **"Staff"** + breadcrumb "Staff" vs page title "Team & HR" (prototype: sidebar = "Team" or "Team & HR" by plan, same as title). Live sub-list (Overview, People, Attendance, Schedule, Leave, Payroll & Benefits, Hiring, Team Operations, Reports & Settings) vs prototype (… Payroll, Hiring, Department views, HR settings & reports) — "Team Operations" vs "Department views".
- Fix: sidebar + crumb = "Team & HR".

### 25. Sidebar — Expandable MATCH / Flat PARTLY / naming NO
Live shots: Expandable = every shot above (e.g. `02_bookings_list_live.jpg`); Flat = `R2_UI_shots/25_sidebar_flat_live.jpg`. (I switched Flat → screenshot → back to Expandable within ~10 s; localStorage `bingi-sidebar-nav-mode` restored to `expandable`.)
- Both have the **Flat / Expandable** radio pill at the bottom above the property card (hotel name + "BinGi Ultra · active", "…", Collapse). Same 4 groups, same module order, red active pill with white text, chevrons on expandable modules, sub-items indented with red text for the active one.
- **Default differs**: prototype default = **Flat** (`readNavMode()` → "flat"); this browser/account is on **Expandable**.
- **Group names**: live "Daily operations / Property & team / Money & pricing / Reports & online" vs prototype "Daily work / Team & property / Money / Online & reports".
- **Module names (live → prototype)**: Room / Accommodation → Rooms (or Accommodations by property type) · Meals → Restaurant & Bar · Staff → Team / Team & HR · Other Services → Services · Discounts & Rates → Rates & Discounts · Billing & Subscription → Plan & Billing · Communication Center → Messaging · Website Management → Website. Same: Dashboard, Bookings, Housekeeping, Guests, Chat, Inventory, Payments, Cashbox, Finance, Expenses, Reports, Settings.
- Long names truncate in the 1568-px sidebar: "Room / Accommodatio…", "Website Managem…", "Hotel Noorjah…".
- Expandable sub-lists vs page tabs on live disagree in several modules (Restaurant: no Approvals; Services: has Categories, page doesn't; Reports: 8 vs 12; Website: 10 vs 17). Prototype rule = "the same tabs the module page has".
- Fix: adopt prototype names + group names; default Flat for new accounts; generate sub-items from the page's own tab list.

### 26. Header — PARTLY
- Desktop live: breadcrumb (left) · red "+ New property" pill · expand icon · "Search modules… ⌘K" · EN · bell with "9+" · avatar + "Kawsar Alam ▾". Prototype desktop: breadcrumb · "New property" glow button · ⌘K search · language · notifications · account menu — **same set**.
- Breadcrumb is wrong/inconsistent on live: **"Dashboard"** on Inventory, Other Services and Cashbox; **"F&B"** on Restaurant; **"Reservations"** on Bookings/Booking detail; "Staff" on Team & HR. Prototype crumbs = module name › sub-page.
- Mobile (500 px) live header: logo left, then download · EN · search · announcements · ☰ on the **right**; no page title, no bell, no avatar. Prototype mobile: ☰ **left** + page title + search + bell (badge) + avatar. Live bottom bar Dashboard / Bookings / **Room / Accommodation** (wraps on 2 lines) / Guests / More vs prototype … / **Accommodations** / … (one line).
- **Pending Activity widget** (live only): fixed bottom-right card ~360×110 px at 1568 px ("Pending Activity ① · NEW ACTIVITY · MAIN-F2-101201 New housekeeping task · checkout") on every page; on mobile it is a floating red icon over content. Prototype has no such overlay (notifications live in the bell). It covers table rows/actions at the bottom-right (e.g. Kitchen lane, Payments last rows).
- Fix: correct crumbs from route map; mobile header = prototype pattern; move Pending Activity into the bell or make it a small dismissible pill that remembers "closed".
