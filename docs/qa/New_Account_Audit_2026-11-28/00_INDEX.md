# BinGi HMS — new-account audit, 28 Nov 2026 (evening)

Property: Hotel Noorjahan (HTL-000052), plan BinGi Ultra, live https://hms.bingi.app. Tested 18:15–21:40 by 5 module agents + 2 verification agents.
**Totals (deduplicated): 220 issues — P0 7 · P1 95 · P2 118.** Owner's Bangla list: `BN_Somossar_Talika.md`.

## P0 (6 re-confirmed in round 2)
| ID | Problem | Round 2 |
|---|---|---|
| A-BKG-P0-01 | New booking page crashes when a unit is picked (`ReferenceError: Cannot access 'sh' before initialization`, bookings/new chunk). Only Walk-in works. | CONFIRMED |
| A-BKG-P0-02 / B-HK-P0-01 | Room with pending cleaning is unsellable on ALL future dates (availability follows HK state, not dates). | CONFIRMED |
| B-HK-P0-02 | Add maintenance room picker empty — reads GET /api/rooms (0 rows) instead of accommodation units. | CONFIRMED + root cause |
| B-RATE-P0-01 | Campaign "Save draft" (status draft) is saved as scheduled/live. | not re-run (no new campaigns allowed) |
| C-MEAL-P0-01 | Meal cannot be charged to a room bill (POS room list empty; bookings use unit_ids, room_id null). | CONFIRMED |
| C-SRV-P0-01 / D-CASH-P0-02 | Service cash changes drawer balance but has no cash-log row (gap 2,400). | CONFIRMED |
| E-COM-P0-01 | New Ultra account has 0 SMS/email credits, no packs; 157 messages skipped. | CONFIRMED |

## Money reconciliation (final)
Guest money 28,551.38 = bookings 22,700 + meals 3,451.38 + services 2,400 net = Reports collections. Drawer 26,730.45 matches; cash log 24,330.45 (−2,400 service). Finance 0.00, 0 ledger rows. Full table: D_Money_Reports.md §2, R2_Verify.md.

## Old P0s from the previous audit
FIXED: weighted average cost, desk cash as BinGi payable, commission on own restaurant cash, cashbox close/carry-over. STILL: service money outside cash log/ledger. Not reproducible: subscription payment raising payable.

## Files
| File | Content |
|---|---|
| BN_Somossar_Talika.md | Owner list in Bangla, 220 numbered items |
| A_Bookings_Guests.md | Bookings, Guests, Payments (booking side) |
| B_Rooms_Housekeeping_Rates.md | Rooms, Housekeeping, Rates & Discounts |
| C_Meals_Services_Inventory.md | Restaurant, Services, Inventory |
| D_Money_Reports.md | Payments, Cashbox, Finance, Expenses, Reports, Billing + reconciliation |
| E_Staff_Comms_Website_Settings_Global.md | Dashboard, HR, Communication, Website, Settings, global UI |
| R2_Verify.md + R2_shots/ | Round 2: P0 re-run, money re-check, top-10 P1 |
| R2_UI_Compare.md + R2_UI_shots/ | Round 2: 26 screens live vs new design (13 match, 11 partly, 2 no) |
| 00_RULES.md | Test rules used by agents |

## Test data left in the account
See the last section of BN_Somossar_Talika.md (bookings WBK-107/110/111 etc., paused campaign "QAN-B 10pct deal", QAN-E staff, payroll run 2 draft, cashbox CB-2026-000023 open with ৳11,784.57 test money, supplier bills, expenses EXP-019…036).
