# Round 2 — independent verification (agent V), 28 Nov 2026, 21:02–21:45
Own tab 1828566494 (window 500 px wide). Property Hotel Noorjahan (HTL-000052), plan "BinGi Ultra" (plan_code PLAN_ENTERPRISE). Baseline = D_Money_Reports.md §2 (20:59–21:00).
No test data created by V (all checks read-only; no booking saved, no campaign created, no order sent). Screenshots: `R2_shots/` in this folder.

## 1. P0 re-run
| P0 | Verdict | Steps (V, ~21:02–21:15) | Endpoint / status | Console / evidence | Screenshot |
|---|---|---|---|---|---|
| A-BKG-P0-01 New booking crash | **CONFIRMED** | Bookings → New booking → 28→29 Nov, 2 adults → Single Room → tap unit chip MAIN-F3-101308 | all GETs 200 (rooms, bookings/accommodation-options, bookings/accommodation-availability ×4); crash is client-side | `ReferenceError: Cannot access 'sh' before initialization` at `bookings/new/page-92fbbe44f7e01dae.js:1:37632` (inside Array.map → Array.flatMap in fn `el`); page "This page couldn't load" | R2_shots/P0_A-BKG-01_newbooking_crash.jpg |
| A-BKG-P0-02 / B-HK-P0-01 dirty room unsellable on future dates | **CONFIRMED** | GET accommodations/tonight → Deluxe 101201 state available / housekeeping **dirty**, no booking on it. GET bookings/accommodation-availability per category for 3–4 Dec, 15–17 Dec, 10–11 Jan 2027 | all 200. Deluxe **0 / 0 / 0**. Control: Single 101308 (now **clean**) 0 / 1 / 1 (the 0 on 3 Dec = WBK-2026-000111 3–6 Dec, correct); Family 1/1/1; Standard Double 1/1/1 | New booking screen: Deluxe "Full" for tonight with an empty dirty unit. Note: Single Room became clean since round 1 and is sellable again → confirms availability follows housekeeping state, not dates | (same screen as above, pre-crash: Deluxe "Full", Single "1 free") |
| B-HK-P0-02 Add maintenance has no rooms | **CONFIRMED** + root cause | Housekeeping → Maintenance → Add maintenance → Room "Choose room…" | dropdown reads GET **/api/rooms → 200, rooms.data [] total 0** (legacy rooms). The units exist: GET housekeeping/maintenance/accommodation-options → 200 with 4 units (101201, 101301, 101304, 101308) — the form does not use it | "No options matched your search."; "Add maintenance" button disabled | R2_shots/P0_B-HK-02_add_maintenance_empty.jpg |
| B-RATE-P0-01 Save draft → scheduled | **CONSISTENT (not re-run by brief)** | Discounts & Rates → Discounts → tabs | GET discounts → 1 row id 18 dsc_Wc3Adld5CW "QAN-B 10pct deal", status **paused**, 1–7 Feb 2027, usage 0, updated 14:23Z; GET discounts?status=draft → 0 rows | Tabs: All 1 · Active 0 · Scheduled 0 · Paused 1 · Expired 0 · **Draft 0** — a campaign that was saved as a draft is nowhere in Draft. Cannot reproduce the POST without creating a campaign (forbidden in brief) | R2_shots/P0_B-RATE-01_paused_campaign_draft0.jpg |
| C-MEAL-P0-01 meal cannot go to a room bill | **CONFIRMED** | Restaurant & Bar → POS → Room Service → Room "Search room number" | list empty "No matching options found." while 2 stays are CHECKED_IN (WBK-107, WBK-110). GET meals/orders: both room_service orders (FO-088 paid, FO-089 cancelled) have room_id null, booking_id null, billing_type direct_payment | no console error | R2_shots/P0_C-MEAL-01_roomservice_no_rooms.jpg |
| C-SRV-P0-01 / D-CASH-P0-02 service cash missing from cash log | **CONFIRMED** (unchanged) | Cashbox → Today; GET cashbox/23/movements | 200, 41 rows, ids 90–138, **missing 128, 129, 130** (= service +2,400, +405, −405; 114/118/119/121/122 belong to D's other test boxes). totals in 39,196.94 / out 14,866.49 → 24,330.45; close-preview expected 26,730.45 → gap **2,400.00** | Screen itself shows it: "Cash in (includes float) Tk. 39,196.94 · Cash out Tk. 14,866.49" but "Cash in the drawer now Tk. 26,730.45" (39,196.94 − 14,866.49 = 24,330.45) | R2_shots/P0_C-SRV-01_cashbox_in_out_vs_drawer.jpg |
| E-COM-P0-01 zero credits | **CONFIRMED, growing** | Communication → Credits | GET communication-notifications/reports → 200: email **74 skipped**, SMS **83 skipped** (157, was 80 in round 1), cost 0 | "Your plan gives 0 email and 0 SMS credits every month" · "No SMS packs are offered right now." · Overview still says "0 email · 0 SMS sent · all within free credits" (misleading) | R2_shots/P0_E-COM-01_zero_credits.jpg |

Extra P0-level note: the room-service and maintenance pickers both read the legacy `/api/rooms` (0 rows on a new account) — one root cause for B-HK-P0-02 and very likely C-MEAL-P0-01; A-BKG-P1-01 / B-ROOM-P1-02 also come from unit vs legacy-room split.

## 2. Cross-module money check (read 21:15–21:35)
**What changed since 20:59: nothing in money.** Bookings Σ paid 22,700 (5 bookings, same IDs/status), meals paid Σ 3,451.38 (12 orders, same), cash log still 41 rows ending CBM-2026-000138 (20:48:46), drawer 26,730.45, Operations figures identical. Only growth: skipped messages 80 → 157.
Truth (from D §2, re-verified): guest money net 28,551.38 = rooms 22,700 + meals 3,451.38 + service cash 2,400 (OSO-YX4PPOSKHA; OSO-TGHFFVLZZR 405 paid and refunded). Expected drawer 26,730.45. Expenses paid 22,353.25 (13,605.50 cash). Open guest due 13,050 = WBK-111 6,900 + WBK-107 6,150.

| Screen | Figure | Live value | Should be | Diff | Explained by (record IDs) |
|---|---|---|---|---|---|
| Bookings API | Σ amount_paid | 22,700.00 | 22,700 | 0 | WBK-107 4,600 · 108 10,350 · 109 2,000 · 110 5,750 · 111 0 |
| Meals API | paid Σ grand_total | 3,451.38 | 3,451.38 | 0 | FO-085/086/087/088/090, OFO-016/019/020/021; cancelled FO-089, OFO-017/018 excluded |
| Services Today | orders | OSO-YX4PPOSKHA 2,400 cash · OSO-MFHYKOEZVR free · Airport Pickup on WBK-107 (folio 1,200) | — | — | 405 order OSO-TGHFFVLZZR cancelled/refunded. UI quirk: 2 orders in "Active" column show "Done" |
| Operations | Expenses approved+paid / Paid / Due / Awaiting | 36,752.25 / 22,353.25 / 14,399.00 / 2,560.00 | same as D | 0 | unchanged; categories 17,376.25+9,200+8,000+2,176 = 36,752.25 ✔ |
| Operations | Net (collected − expenses) | −8,200.87 | +6,198.13 (28,551.38 − 22,353.25) | −14,399 | unpaid approved parts deducted (D-EXP-P1-02) |
| Cashbox | drawer / close-preview | 26,730.45 / 26,730.45 | 26,730.45 | 0 | MATCH |
| Cashbox | Cash in − out on the same screen | 39,196.94 − 14,866.49 = 24,330.45 | 26,730.45 | −2,400 | CBM 128–130 (service +2,400 / +405 / −405) not in log (P0) |
| Cashbox | "Where cash came from" Room Payment / Food | 18,100 / 2,749.88 | 22,700 / 3,451.38 | −4,600 / −701.50 | only latest 30 of 41 rows: WBK-107 4,600 (CBM-090) and FO-085 701.50 fall out (D-CASH-P1-07) |
| Payments | Total collected | Tk. 22,700 · "4 with a payment" | 28,551.38 if "every payment" | −5,851.38 | meals 3,451.38 + service 2,400 not on page (D-PAY-P1-07) |
| Payments | Total Revenue | Tk. 39,500 · 5 bookings | 33,750 + kept fee 2,000 = 35,750 | +3,750 | WBK-109 cancelled counted at 5,750 (A-PAY-P1-03) |
| Payments | Balance due | Tk. 13,050 | 13,050 | 0 | MATCH |
| Payments | Average transaction | Tk. 5,675 "per paid booking" | 22,700 / 4 = 5,675 | 0 | label ok; "Transactions 5" tab counts the unpaid WBK-111 |
| Finance Overview | collected / payable / available | 0.00 all, ledger empty | 0 | 0 | MATCH (no online money) |
| Finance Commissions | Gross / "Hotel payable" | 28,956.38 / 28,956.38 | 28,551.38 collected; payable 0 | +405 | OSO-TGHFFVLZZR 405 still in gross after refund; desk cash labelled "Hotel payable" (D-FIN-P1-04). Sub-rows: Manual 22,700 ✔ · Meal 3,405.38 + "QR Food Order" 46 (FO-090 is a table order, not QR) · Service 2,805 |
| Reports · Daily Sales | Gross / Collections | 41,601.38 / 28,551.38 | 41,601.38 / 28,551.38 | 0 | MATCH |
| Reports · Daily Sales | Expenses | 40,162.25 | 22,353.25 paid | +17,809 | pending 2,560 (EXP-018 "Internet Bill" 2,500, "QAN-D Pending view test" 60) + rejected 850 + unpaid 14,399 (D-REP-P1-01) |
| Reports · Daily Sales | Net Cash card vs table row | card −12,015.87 / row "Nov 28" −11,610.87 | +14,945.88 cash (or +6,198.13) | card ≠ row by 405 | **NEW:** same report shows two Net Cash values; the card deducts refund 405 a second time (D-REP-P1-02/-12) |
| Reports · Daily Sales | Outstanding Due | 13,909.25 | 13,050 | +859.25 | cancelled FO-089 46 + OFO-017 109.25 + OFO-018 299 (= 454.25) + refunded OSO-TGHFFVLZZR 405 (D-REP-P1-11) |
| Reports · Daily Sales | Payment methods | "Cash 15 · 26,151.38" + "Cash 3 · 2,400" | one Cash row 28,551.38 | split | service payments stored as "cash" (D-REP-P1-03) |
| Reports · Master Sales | Total collections | 28,551.38 but cards only Room 22,700 + Food 3,451.38 | + Service 2,400 card | — | service collections have no card; cards do not add up to the total |
| Reports · Master Sales | Completed Expenses | 11,852.25 | 22,353.25 paid | −10,501 | part-paid expenses (QAN-D rent 5,000 of 15,000, rice 1,300 of 3,300, …) ignored (D-REP-P1-06; value moved from 5,401.50 at 20:26) |
| Reports · Master Sales | Net Sales | 17,104.13 | 28,551.38 − 11,852.25 = 16,699.13 (with its own inputs) | +405 | **NEW:** "Refunds & Reversals −405" is ADDED back (sign error), and collections are already net of the refund |
| Reports · Master Sales | Cashbox In / Out | 76,506.94 / 14,976.49 | today box 39,196.94 (+2,400 hidden) / 14,866.49 | +37,310 / +110 | adds D's test boxes 2026-02-01/02/03 (36,110 + 1,000 + 200; out 110) (D-REP-P1-10) |
| Dashboard | Room revenue today | BDT 33,750 | today's booked/received | — | = Σ totals of all 4 live bookings incl. WBK-111 (stay 3–6 Dec, future) → future stay shown as "today" revenue (P1, new wording of D's note) |
| Dashboard | Arriving today | tile 4 / list "Arriving today (3)" | 0 still to arrive | +4 | list shows WBK-107 CHECKED IN, 108 CHECKED OUT, 110 CHECKED IN; Room "—" on every row (A-BKG-P1-02) |
| Dashboard | Available rooms | 2 (Deluxe 101201 dirty + Single 101308) | matches tonight API | — | but New booking says Deluxe "Full" → 3 screens disagree (A-BKG-P1-01) |

## 3. Top-10 P1 re-check (one line each)
1. A-PAY-P1-03 / D-PAY-P1-01 Revenue counts cancelled booking — **CONFIRMED** (Payments Total Revenue Tk. 39,500 incl. WBK-109 5,750).
2. D-PAY-P1-07 meal + service money missing from Payments — **CONFIRMED** (22,700 vs 28,551.38).
3. D-REP-P1-01 Daily Sales expenses include pending/rejected/unpaid — **CONFIRMED** (40,162.25 vs paid 22,353.25).
4. D-REP-P1-02 Net Cash not cash — **CONFIRMED** and worse: card −12,015.87 vs table row −11,610.87 on the same page.
5. D-REP-P1-11 Outstanding Due counts cancelled/refunded orders — **CONFIRMED** (13,909.25 vs 13,050).
6. D-REP-P1-06 Master Sales "Completed Expenses" ignores part-paid — **CONFIRMED** (11,852.25 vs 22,353.25); plus Net Sales sign error (+405).
7. D-REP-P1-10 Master Sales Cashbox In mixes other days' boxes — **CONFIRMED** (76,506.94 vs 39,196.94).
8. D-CASH-P1-07 Cashbox Today cards use latest 30 rows — **CONFIRMED** (Room Payment 18,100 vs 22,700; on-screen note "latest 30 of 41 entries").
9. D-EXP-P1-02 Operations Net deducts unpaid approved bills — **CONFIRMED** (−8,200.87 vs +6,198.13).
10. B-RATE-P1-01 campaign cannot target room types — **CONFIRMED** (GET /api/discounts/rooms/available → 200 {"rooms":[]} with 4 live categories).
Also seen: D-FIN-P1-04 CONFIRMED (Commissions "Hotel payable 28,956.38", refunded 405 inside); D-REP-P1-03 CONFIRMED ("Cash" + "cash"); A-BKG-P1-02 CONFIRMED (dashboard "Arriving today 4").

## New findings by V
| ID | Sev | What | Evidence |
|---|---|---|---|
| V-REP-P1-01 | P1 | Daily Sales: Net Cash card (−12,015.87) ≠ Daily breakdown row (−11,610.87) for the same single day | Reports → Today → Daily Sales |
| V-REP-P1-02 | P1 | Master Sales Net Sales adds the refund back (17,104.13 = 28,551.38 − 11,852.25 + 405) and has no Service collections card although Total includes 2,400 | Reports → Master Sales |
| V-DASH-P1-01 | P1 | Dashboard "Room revenue today" 33,750 includes future stay WBK-111 (3–6 Dec) | Dashboard tile vs bookings API |
| V-FIN-P2-01 | P2 | FO-2026-000090 (restaurant_table order) is shown as "QR Food Order" in Finance Commissions | Finance → Commissions |
| V-COM-P2-01 | P2 | Communication Overview says "all within free credits" while plan credits are 0/0 and 157 messages were skipped | Communication → Overview vs Credits |
| V-SUB-P2-01 | P2 | subscription/current returns plan_code PLAN_ENTERPRISE with plan_name "BinGi Ultra" (naming mismatch; may explain 0 credits if quota is looked up by plan code) | GET /api/subscription/current |
| root cause | — | Add-maintenance form reads legacy GET /api/rooms (0 rows) instead of housekeeping/maintenance/accommodation-options (4 units) | network + API |

## Test data created
None. V did not save any booking, order, payment, expense, campaign or maintenance record. No shared setting changed.

## Not tested (why)
- B-RATE-P0-01 POST itself (brief: do not create a campaign).
- Post-to-room from Orders → Collect payment (would create money records on agent C's order).
- Narrow vs 1568 px layout: window is 500 px wide; no resize done.
