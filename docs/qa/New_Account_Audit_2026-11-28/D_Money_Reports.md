# D Money & Reports — module audit 28 Nov 2026 (new account)

Tester: QA agent D. Site https://hms.bingi.app (testing server). NEW property **Hotel Noorjahan**, HTL-000052, owner Kawsar Alam (user 178), plan PLAN_ENTERPRISE shown as "BinGi Ultra", room quota 17. Business date 28 Nov 2026. Desktop Chrome 1568 px. Session 1: 18:17–18:30, session 2: 20:18–21:02 (usage-limit pause between).
Evidence = API (api.bingi.app/api/…) + on-screen text. Prototype = /home/claude/wt/preview/src/components/hms/{payments,cashbox,finance,expenses,reports,settings/billing}.

## Summary
- WORKS: the new account starts at true zero in Payments, Cashbox, Finance, bookings and meals; every booking, meal and expense cash payment hit the drawer once and the drawer reconciles to the paisa at every snapshot (final 26,730.45); day close now has blind count, variance reason, bank deposit + slip and "kept for the next day", and kept cash really becomes the next opening float; Finance stays 0.00 with 28,551.38 of desk cash (no payable, no commission, ledger 0 rows); expense guards (overpay, reject / draft / delete after payment, cash vs non-cash) all hold; supplier bills from goods receipts can be paid in full or in parts.
- OLD P0s: D-FIN-P0-01 FIXED · C-MEAL-P0-01 FIXED · D-CASH-P0-01 FIXED · D-FIN-P0-02 NOT REPRODUCIBLE HERE (no paid subscription invoice) · "service sales missing" STILL THERE in a new form (service cash is missing from the cashbox log).
- WORST: (1) service cash (2,400 net) is inside the drawer balance but has no row in the cash log — log says 24,330.45, drawer says 26,730.45; (2) Reports count every expense row (pending, rejected, unpaid): "Expenses 40,162.25 / Net Cash −12,015.87" while 22,353.25 was paid and real cash net is +14,945.88 — wrong from the very first pending expense on an empty account; (3) editing the amount of a paid cash expense silently takes the difference out of the drawer; (4) reopening a closed day erases the close (count, shortage, bank deposit); (5) Master Sales "Cashbox In 68,342.94" mixes other business days, opening floats and carry-over.
- Also: "Waiting approval" shown although no approval rule exists (and such expenses can be paid); Outstanding Due includes cancelled food / service orders (+859.25); refund deducted twice in Net Cash; two "Cash" rows ("Cash"/"cash"); ?tab= deep links lock the tab bar on Payments and Finance; Today cashbox cards use only the latest 30 movements; unpaid supplier bill (3,150) is in no payable total; Billing "Monthly · Next bill 28 Aug 2027".
- Counts (this file): **P0 × 1 · P1 × 26 · P2 × 27**. Exports: Payments CSV, Daily Sales Excel + PDF download and match the screen; Excel money is text, PDF 0.9 MB without Bengali font.

---

## RECONCILIATION (most important) 
All money on this property so far is CASH. Snapshots: T0 18:21 · 18:28 · (pause) · 20:18 · 20:34 · 20:48 (T+30) · 20:59 (final; agents A/B/C/E had finished and closed their tabs; nothing moved after 20:31 except my own bill payments; re-read at 21:01 = identical, so no separate T+60 column). Numbers from API, cross-checked with the screens named.

### A. Source records (what really happened), final 20:59
| # | Record | Owner | In | Out | Evidence |
|---|---|---|---|---|---|
| 1 | WBK-2026-000107 walk-in, full now | A | 4,600.00 | | TXN-2026-000101 18:22, CBM-090 |
| 2 | WBK-2026-000108 advance | A | 3,000.00 | | 18:28, CBM-118 |
| 3 | WBK-2026-000108 balance at check-out | A | 7,350.00 | | 20:24:23, CBM-126 |
| 4 | WBK-2026-000109 advance (booking later CANCELLED, 2,000 kept as fee) | A | 2,000.00 | | TXN-2026-000116 20:29:10, CBM-133 |
| 5 | WBK-2026-000110 full | A | 5,750.00 | | 20:31 |
| | **Booking payments** | | **22,700.00** | | bookings API Σ amount_paid 22,700 |
| 6 | Meal orders paid (FO-085 701.50 · OFO-016 425.50 · FO-086 100 + 176 · FO-087 414 · OFO-019 207 · FO-088 253 · OFO-020 714.38 · FO-090 46 · later orders 414.00) | C | 3,451.38 | | meals/orders paid Σ grand_total 3,451.38 |
| 7 | Service cash sale OSO-YX4PPOSKHA Airport pickup | C | 2,400.00 | | 20:26 |
| 8 | Service cash sale OSO-TGHFFVLZZR Bike rental, then cancelled + refunded | C | 405.00 | 405.00 | TXN-2026-000114 / 115 20:27 |
| | **Guest money, net** | | **28,551.38** | | 22,700 + 3,451.38 + 2,400 |
| 9 | My expenses paid in cash (12 payments on EXP-019…031) | D | | 10,605.50 | see Test data |
| 10 | Supplier bills paid in cash: GRN-0001 600 (EXP-034) · GRN-0002 1,000 + 1,400 (EXP-035) | D | | 3,000.00 | 20:49–20:51 |
| | **Expense cash out** | | | **13,605.50** | Σ expense cash movements |
| 11 | Expenses paid NOT in cash (bKash 777 · bank 5,000 · bKash 2,250.75 · bKash 720) | D | | (8,747.75, no drawer effect) | |
| 12 | Manual cash in: float 5,000 · owner 1,234.56 · bank 800 · other 11 | D | 7,045.56 | | |
| 13 | Manual cash out: owner 700 · bank 450 · petty 99.99 · reversal 11 | D | | 1,260.99 | |
| 14 | Carry-over from my 2026-02-01 test close | D | 6,000.00 | | CBM-120 |
| | **Expected drawer** = 28,551.38 + 7,045.56 + 6,000 − 13,605.50 − 1,260.99 | | | **26,730.45** | |

### B. What each screen says, and whether it agrees
| Where | Figure | Value | Should be | Diff | Explained by |
|---|---|---|---|---|---|
| Cashbox · drawer (current_balance, close-preview expected) | cash now | 26,730.45 | 26,730.45 | 0 | MATCH to the paisa (also matched at 18:28: 9,583.07 · 20:18: 12,583.07 · 20:30: 23,566.45) |
| Cashbox · movement log totals (41 rows) | in − out | 39,196.94 − 14,866.49 = 24,330.45 | 26,730.45 | **−2,400.00** | service cash rows (ids 128–130: +2,400, +405, −405) are not in the log → D-CASH-P0-02 |
| Cashbox · room_payment rows | Σ | 22,700.00 | 22,700.00 | 0 | MATCH |
| Cashbox · food_payment rows | Σ | 3,451.38 | 3,451.38 | 0 | MATCH |
| Cashbox · expense rows | Σ | 13,605.50 | 13,605.50 | 0 | MATCH |
| Cashbox · Today cards | Cash in / out | "latest 30 of N entries" | full day | varies | D-CASH-P1-07 |
| Payments page (21:00) | Total collected | Tk. 22,700 · 4 with a payment; Balance due Tk. 13,050 | 28,551.38 (all guest money) | −5,851.38 | meals 3,451.38 + services 2,400 are not on this page → D-PAY-P1-07 |
| Payments page (21:00) | Total Revenue | Tk. 39,500 · 5 bookings | 33,750 live + 2,000 kept fee | +3,750 | cancelled WBK-109 counted at full 5,750 (A-PAY-P1-03 / old D-PAY-P1-01) |
| Finance · Overview | collected / payable / available / commission | 0.00 / 0.00 / 0.00 / 0.00 | 0 (no online money) | 0 | MATCH — desk cash is not BinGi payable (D-FIN-P0-01 fixed) |
| Finance · Ledger | rows | 0 | 0 | 0 | MATCH |
| Finance · Commissions tab | Gross / "Hotel payable" | 28,956.38 | 28,551.38 collected, payable 0 | +405 and wrong label | refunded 405 still inside gross; desk cash labelled "Hotel payable" → D-FIN-P1-04, D-FIN-P2-07 |
| Finance · Commissions tab | Commission | 0.00 (17 snapshots at 0%) | 0 | 0 | MATCH (C-MEAL-P0-01 fixed) |
| Reports · Daily Sales | Collections | 28,551.38 | 28,551.38 | 0 | MATCH |
| Reports · Daily Sales | Refunds | 405.00 | 405 (already netted out of collections) | — | deducted twice in Net Cash → D-REP-P1-12 |
| Reports · Daily Sales | Expenses | 40,162.25 | 22,353.25 paid (or 13,605.50 cash) | **+17,809.00** | counts all 19 expense rows: unpaid parts 14,399 + pending 2,560 (EXP-018 2,500 owner, EXP-033 60) + rejected EXP-026 850 → D-REP-P1-01 |
| Reports · Daily Sales | Net Cash | −12,015.87 | +14,945.88 (28,551.38 − 13,605.50) | **−26,961.75** | = +17,809 non-paid expenses + 8,747.75 non-cash payments + 405 refund twice → D-REP-P1-02 |
| Reports · Daily Sales | Outstanding Due | 13,909.25 | 13,050.00 (WBK-111 6,900 + WBK-107 6,150) | **+859.25** | cancelled food orders 454.25 + cancelled/refunded service 405 → D-REP-P1-11 |
| Reports · Daily Sales | Gross sales | 41,601.38 | room 32,550 + food 3,451.38 + service 3,600 + kept fee 2,000 | 0 | MATCH (room 32,550 = live booking totals 33,750 − 1,200 airport pickup shown under Service) |
| Reports · Booking | paid / due / payable | 22,700 / 13,050 / 35,750 | 22,700 / 13,050 / 33,750 + 2,000 fee | 0 | MATCH |
| Reports · Payment | collected / due | 28,551.38 / 13,909.25 | 28,551.38 / 13,050 | 0 / +859.25 | same as Outstanding |
| Reports · Payment | advance + full + other | 5,100 + 7,526 + 16,330.38 = 28,956.38 | 28,551.38 | +405 | buckets are before refund; walk-in "full now" 4,600 and 5,750 sit in "Other" → D-REP-P2-06 |
| Reports · Payment methods | rows | "Cash" + "cash" | one Cash row | — | D-REP-P1-03 |
| Reports · Expense | Total / Revenue / Net profit | 40,162.25 / 41,601.38 / +1,439.13 | paid 22,353.25 vs received 28,551.38 → +6,198.13 | −4,759.00 | booked (not received) revenue minus all-status expenses |
| Reports · Meal | revenue | 3,451.38 | 3,451.38 | 0 | MATCH |
| Reports · Master Sales (20:26 reading) | Completed Expenses | 5,401.50 | 14,602.50 paid then | −9,201.00 | part-paid expenses ignored → D-REP-P1-06 |
| Reports · Master Sales (20:26) | Cashbox In / Out | 68,342.94 / 10,196.49 | 31,032.94 / 10,086.49 (today's box) | +37,310 / +110 | adds my 2026-02-01/02/03 boxes (36,110 + 1,000 + 200; out 110) → D-REP-P1-10 |
| Operations · Overview | Expenses (approved + paid) | 36,752.25 | 36,752.25 | 0 | MATCH (40,162.25 − pending 2,560 − rejected 850) |
| Operations · Overview | Paid | 22,353.25 | 22,353.25 | 0 | MATCH |
| Operations · Overview | Due | 14,399.00 | 14,399 + unpaid supplier bill GRN-0004 3,150 = 17,549 | −3,150 | unpaid goods-receipt bills are in no total → D-EXP-P1-07 |
| Operations · Overview | Collected | 28,551.38 | 28,551.38 | 0 | MATCH |
| Operations · Overview | Net (collected − expenses) | −8,200.87 | +6,198.13 (collected − paid) | −14,399 | unpaid approved bills deducted → D-EXP-P1-02 |
| Dashboard | Room revenue today | 19,900 (20:25 reading) | = booked totals of the 2 bookings then | 0 | booked value, not received money (label) |

### C. Snapshot history (API)
| Time | Bookings paid | Meals paid | Services net | Collections (Reports) | Expenses paid / cash | Drawer | Log in − out | Finance collected / ledger rows | Reports "Expenses" | Reports "Outstanding" |
|---|---|---|---|---|---|---|---|---|---|---|
| T0 18:21 | 0 | 0 | 0 | 0 | 0 / 0 | 0 | 0 | 0 / 0 | 2,500 | 0 |
| 18:28 | 4,600 | 2,024 | 0 | 6,624 | 14,602.50 / 8,825.50 | 9,583.07 | 9,583.07 | 0 / 0 | 30,351.50 | 16,858.25 |
| 20:18 | 7,600 | 2,024 | 0 | 9,624 | 14,602.50 / 8,825.50 | 12,583.07 | 12,583.07 | 0 / 0 | 30,351.50 | 14,111.25 |
| 20:30 | 16,950 | 3,037.38 | 2,400 | 22,387.38 | 18,633.25 / 10,605.50 | 23,566.45 | 21,166.45 | 0 / 0 | 36,382.25 | 10,759.25 |
| 20:48 (T+30) | 22,700 | 3,451.38 | 2,400 | 28,551.38 | 18,633.25 / 10,605.50 | 29,730.45 | 27,330.45 | 0 / 0 | 36,442.25 | 13,909.25 |
| 20:59 (final) | 22,700 | 3,451.38 | 2,400 | 28,551.38 | 22,353.25 / 13,605.50 | 26,730.45 | 24,330.45 | 0 / 0 | 40,162.25 | 13,909.25 |
Rule that held at every snapshot: Collections = bookings paid + meals paid + services net; Drawer = Collections + my manual entries − expense cash. From 20:26 on, Drawer − Log = 2,400 (service cash).

### D. Business logic in plain words (observed) and where it is wrong for an owner
- VAT 5% and service charge 10% are added on the room base (base 22,000 → VAT 1,100 + service 2,200); meals: tax 5% + service 10% (agent C changed and restored settings during the test). Reports "Room sales" include VAT and service.
- BinGi fee: Marketplace 4%, Website 0.5%, Walk-in 0%. Every desk payment only writes a 0% "commission snapshot". Nothing reaches Finance unless the guest paid online through BinGi. Payable to hotel = online collected − commission − gateway fee − SMS/email − refunds; Available = payable − payouts requested. Not testable with real money here; all zero is the right answer for a cash-only day.
- Wrong for an owner: (a) "Net Cash" and "Net Profit" in Reports are not cash and not profit — they subtract bills that are unpaid, waiting or rejected; (b) "Outstanding Due" keeps cancelled orders; (c) Commissions tab says "Hotel payable 28,956.38" for cash already in the drawer; (d) cash short / over at close is stored but never appears in any report; (e) typed "counted cash" on an empty day becomes float without any cash-in; (f) supplier goods received but unpaid are not in "Due".

---

## T0 snapshot (18:21 browser time, before any agent payment)

| Source | Figures | Zero? |
|---|---|---|
| Payments page | Total Revenue Tk. 0 · 0 bookings · Total collected Tk. 0 · Balance due Tk. 0 · Average Tk. 0 · tabs 0/0/0 | YES |
| Cashbox | CB-2026-000023 open (opened 2:57:18 PM), opening 0, current 0, 0 movements, open_earlier_days []. Closed days already had 1 row made by the owner at 15:19–15:21: CB-2026-000024, business date 2026-01-28, opening 0, no movements, counted 35,610 (excess +35,610, reason typed by owner) | today YES; 1 owner test day |
| Finance | Available 0.00, all 8 KPIs 0.00; finance/summary balance = null; ledger total 0; settlements 0 | YES |
| Bookings / meal orders API | 0 / 0 | YES |
| Operations | 1 expense already there: EXP-2026-000018 "Internet Bill" 2,500 pending (owner's own, created 15:22:35, category "Maintenance") → Awaiting approval 2,500; Expenses (approved+paid) 0 | pre-existing owner record |
| Reports Daily Sales (today) | all 0 EXCEPT **Expenses BDT 2,500.00 · Net Cash BDT −2,500.00** | NO |
| Reports Expense | total_expenses 2,500 · net_profit −2,500 · entries 1 | NO |
| Reports others | revenue/bookings/payments/meals all 0; occupancy total_rooms 4, available 4; guests total 1, new 1 | YES |
| Operations summary (today) | total_expenses 0 · awaiting 2,500 · pending 1 | consistent with module |

T0 finding: a pending (not approved, not paid) expense already shows as "Expenses 2,500 / Net Cash −2,500 / Net profit −2,500" in Reports, while Operations says 0 → D-REP-P1-01 STILL THERE on the new account from the very first record.


## 1. Payments (/dashboard/payments)

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Empty state (T0) | OK | "Tk. 0 · 0 bookings", "No payments in this period · Pick a longer period." |
| KPIs (20:24) | OK numbers | Total Revenue Tk. 21,050 · 2 bookings; Total collected Tk. 7,600; Balance due Tk. 13,450; Average Tk. 3,800 = bookings API (Σ total 21,050, Σ amount_paid 7,600) |
| Transactions tab | BUG (P1) | one row per BOOKING (WBK-108 one row although it has 2 payments 3,000 + 7,350; agent A saw the same) |
| Meals / services money | GAP (P1) | page shows booking money only: 16,950 at 20:30 while the hotel collected 22,387.38 (meals 3,037.38 + services 2,400 are nowhere on Payments) |
| To collect tab | BUG (P1) | "2026-11-27 to 2026-11-29" for stays 28–30 Nov (UTC, one day early, raw ISO) |
| Refunds due tab | OK empty | "Requested and approved refunds. BinGi reviews and processes each request. · No refunds waiting" (cash refund still worded as BinGi's job) |
| Export Report | OK | text/csv 395 B, 3 lines, numeric money, no UTF-8 BOM, one row per booking |
| Print | NOT REPRODUCED cleanly | first click was followed by a 45 s renderer freeze + extension unreachable ~1 min; second click (window.print stubbed) no freeze. Treat old D-PAY-P1-03 as still open |
| Deep link ?tab=refunds / ?tab=collect | BUG (P1) | with a ?tab= value in the URL the three tabs stop reacting to clicks (stayed on Refunds); works again after loading /dashboard/payments without the parameter |
| Chart | P2 | 6M curve starts rising at "Oct 26" although the account was created on 28 Nov (smoothed line draws money in a month that has none) |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Total collected vs bookings API | Σ amount_paid | 7,600 = 4,600 + 3,000 (20:24); 16,950 at 20:30 | MATCH |
| Balance due | Σ(total − paid) live bookings | 13,450 = 21,050 − 7,600 | MATCH |
| Collected vs Cashbox room_payment | equal | 7,600 = CBM-090 4,600 + CBM-118 3,000 | MATCH |
| Collected vs Reports collections | Payments should be all guest money | 16,950 vs 22,387.38 | DIFFERENT BASIS (P1) |
| Average transaction | whole taka | Tk. 3,800 | OK (old 3-decimal bug not seen) |

### UI/UX vs approved design
| Screen | Prototype | Live | Match |
|---|---|---|---|
| KPI row | Collected · Refunded · Net received · Balance due | Total Revenue · Total collected · Balance due · Average Transaction | NO |
| Rows | one row per payment / refund / deposit, Source + Type, receipt sheet | one row per booking | NO |
| Tabs | Transactions / To collect / Refunds due | same | MATCH |
| Filters | Search, Source, Method, Type | Search, Method, Status | PARTLY |
| Currency | ৳ whole numbers | "Tk. 21,050" here, "BDT" in Reports/Expenses, "৳" in Billing | NO |

### Old issues status
| ID | old property 28 Nov | new account |
|---|---|---|
| D-PAY-P1-01 revenue counts cancelled | open | STILL THERE (21:00: Total Revenue Tk. 39,500 · 5 bookings includes cancelled WBK-109 at 5,750; agent A logged it as A-PAY-P1-03) |
| D-PAY-P1-02 rows = bookings | open | STILL THERE |
| D-PAY-P1-03 Print freezes | open | NOT REPRODUCED cleanly (1 freeze, 1 clean) |
| D-PAY-P1-04 To-collect dates UTC | open | STILL THERE |
| D-PAY-P1-05 overpaid not in refunds | open | NOT REPRODUCIBLE HERE (overpay blocked by A: "Enter an amount up to BDT 7,350") |
| D-PAY-P2-01 average 3 decimals | open | FIXED (Tk. 3,800) |
| D-PAY-P2-02 unpaid shows Cash | open | NOT REPRODUCIBLE HERE (no unpaid booking) |
| D-PAY-P2-04 CSV no BOM | open | STILL THERE |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| D-PAY-P1-02 | Transactions are bookings, not payments | Transactions tab / CSV | 3 rows for WBK-107/108 payments (4,600 · 3,000 · 7,350) | 2 rows | use payment transactions (TXN-…) as rows |
| D-PAY-P1-04 | To-collect dates one day early | To collect | 28 Nov – 30 Nov | 2026-11-27 to 2026-11-29 | format in Asia/Dhaka |
| D-PAY-P1-06 | ?tab= in URL locks the tab bar (Payments and Finance) | open /dashboard/payments?tab=refunds, click Transactions | tab changes | nothing happens | read the param once, then let state drive |
| D-PAY-P1-07 | Meal and service money missing from Payments | compare with Reports | all guest money, Source filter | bookings only (16,950 vs 22,387.38) | list every payment transaction (prototype) |
| D-PAY-P2-04 | CSV without BOM | Export | BOM | none | prepend BOM |
| D-PAY-P2-05 | Trend line shows money in October | 6M chart | flat until 28 Nov | curve rises from Oct 26 | no smoothing across empty months |

---

## 2. Cashbox (/dashboard/cashbox, /movements, /days)

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Today, empty | OK | "Tk. 0.00 · No cash in yet · No cash movements recorded for this business date." |
| Cash in ×4 (5,000 float UI · 1,234.56 owner_deposit · 800 bank_withdrawal · 11 other) | OK | drawer 125.50 → 5,125.50 → … every step exact (see log) |
| Cash out ×3 (700 owner UI · 450 bank_deposit · 99.99 petty_cash) | OK | POST cashbox/23/withdrawals 201; balances exact |
| Validation | OK | amount 0 / negative 422 "must be at least 0.01"; unknown category 422; withdrawal 999,999 > drawer 422 "Cashbox does not have enough cash for this movement." |
| Idempotency | OK | same idempotency_key twice → 201 then 200 replayed:true, counted once |
| Reverse manual entry | OK | POST cashbox/23/movements/105/reverse 201 "Entry reversed." → CBM-106 −11, original marked reversed |
| Close day sheet | OK, improved | Before-closing checks (unpaid arrivals/departures 0 · pending refunds 0 · open food orders 1 · open maintenance 0); "Enter total / Count notes"; counted field EMPTY (blind count); variance reason required; "Where the counted cash goes": bank deposit + slip (required) + bank, "Kept for the next day" auto = counted − deposit |
| Close #1 today, SHORTAGE | OK | expected 2,687.07, counted 2,600, variance −87.07, deposit 600 slip QAN-D-SLIP-1, kept 2,000; POST cashbox/23/close 200; screen "Reconciliation complete … Variance Tk. -87.07" |
| While closed | OK | cash expense 409 "Today's cashbox is closed. Reopen it before recording this cash expense."; cash in 422; agent C's cash food order 409 |
| Next-day suggestion | OK | GET cashbox?business_date=2026-11-29 → opening_suggestion 2,000 from CB-2026-000023 |
| Reopen today | BUG (P1) | POST cashbox/23/reopen 200; counted / variance / bank deposit 600 / kept 2,000 all back to null, day disappears from Closed days, no history endpoint or screen shows the first close |
| Past-date box 2026-02-01 (UI date picker) | OK | "The 2026-01-28 close kept Tk. 35,610.00 in the drawer", float pre-filled 35610.00; opened CB-2026-000025; "Opening float includes cash kept at the 2026-01-28 close (CB-2026-000024)" |
| Close #2 MATCH (2026-02-01) | OK | expected 36,000, counted 36,000, deposit 30,000, kept 6,000; validations: variance without reason 422, deposit > counted 422, deposit without slip 422, negative counted 422 |
| Carry-over target | CHECK (P1) | the 6,000 went into TODAY's already open box: CBM-120 "Carry Over +6,000" at 18:27:45 and today's opening_balance changed 0 → 6,000 |
| Close #3 SHORT (2026-02-02, float 1,000, counted 900) | OK | variance −100, Closed days "Short" |
| Close #4 OVER (2026-02-03, float 200, counted 250.75) | OK | variance +50.75, Closed days "Over" |
| Reopen a past day | OK blocked | 422 "Only the current business date can be reopened. Use an adjustment workflow for past dates." (no such workflow exists in the UI) |
| "Earlier day still open" banner | OK / P2 | shown with "Close first"; also shown on the page of that same day ("1 earlier day is still open · 2026-02-01" while viewing 2026-02-01). Cash payments for today were NOT blocked while an older day was open (EXP-024 +1 → 201) |
| Movements tab | OK | date picker (business day) + search + filters; "Cash in and cash out typed here can be reversed once" |
| Today cards after 30 entries | BUG (P1) | note on screen: "Cash in and out cover the latest 30 of 36 entries. Cash in the drawer is the full server balance." → Cash in 33,032.94 / Cash out 11,866.49 / "Where cash went: Maintenance 4,001" (real 6,001; Utilities 125.50 gone) |
| Service cash in the log | BUG (P0) | see D-CASH-P0-02 |
| Closed days tab | OK | 2026-02-03 Over +50.75 · 2026-02-02 Short −100.00 · 2026-02-01 Matched · 2026-01-28 Over +35,610.00 (owner) · "2026-11-28 is still open" |
| Settings | view only | not changed |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Every expense cash payment = one cash-out | 12 cash payments | 12 movements, amounts equal (8,825.50 + 1,780 = 10,605.50) | MATCH |
| Non-cash expense payment | no cash movement | bKash 777, Bank 5,000, bKash 2,250.75 → drawer unchanged | MATCH |
| Booking / meal cash | one movement each | room_payment 4,600 · 3,000 · 7,350 · 2,000; food_payment rows = C's list | MATCH |
| Service cash | one movement each, visible | balance moved +2,400 / +405 / −405 but no rows (ids 128–130 missing between 127 and 131: balance_after 20,946.45 → next balance_before 23,346.45) | WRONG (P0) |
| Movement totals = drawer | in − out = current balance | 33,032.94 − 11,866.49 = 21,166.45 vs current_balance 23,566.45 (diff 2,400 = service cash) | WRONG |
| Kept cash = next opening float | yes | 2026-01-28 → 2026-02-01 35,610 OK; today close #1 → 29 Nov suggestion 2,000 OK | MATCH (old P0 fixed) |
| Shortage / excess | recorded as an adjustment so money story stays whole | only stored on the closed-day row; nothing in Movements, Expenses or Reports. The next float = counted − deposit, so the 87.07 simply vanishes | PARTLY (P1) |
| Excess on an empty box | should need a cash-in | owner's 2026-01-28 box: 0 movements, counted 35,610 → accepted and became 35,610 opening float of the next box, of which I "deposited" 30,000 and 6,000 landed in today's drawer | WRONG (P1) — cash created from a typed number |
| Reopen keeps history | first close stays visible | erased | WRONG (P1) |

### UI/UX vs approved design
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | Today · Movements · Closed days | same + Cash settings | MATCH |
| Today cards | Opening float · Cash in · Cash out + came from / went | same; breakdown truncated to 30 rows | PARTLY |
| Movements | Business-day select + search + direction | date picker + search + filter | MATCH (was PARTLY) |
| Close day | count notes or total, reason, "Kept for tomorrow", "The rest goes to" | Enter total / Count notes, reason, bank deposit + slip, kept for next day | MATCH (was missing) |
| Cash in / out sheets | chips, booking datalist, petty-cash category | selects (5 / 4 reasons), free text | PARTLY |
| Row text | label · category, party · note, Auto-posted badge | "Income / Room Payment", "Expense Adjustment / Supplies"; received-from and note not shown | PARTLY |
| Header | "Cashbox" | breadcrumb "Dashboard" / "Dashboard > Movements" | NO |
| Dates | 28 Nov 2026, 6:26 PM | "11/28/2026, 6:26:10 PM" + ISO "2026-11-28" | NO |

### Old issues status
| ID | old property | new account |
|---|---|---|
| D-CASH-P0-01 old days never close / no carry-over | open | FIXED (close works, kept cash carries, "earlier day still open" banner, past-day date picker). New side effects: D-CASH-P1-08/09 |
| D-CASH-P1-01 opening float card vs float top-up | open | STILL THERE in another form: float top-up 5,000 is "Cash in", carry-over 6,000 is "Opening float" AND listed inside "Where cash came from" |
| D-CASH-P1-02 movements only today | open | FIXED |
| D-CASH-P1-03 expense label "Expense Adjustment · Other" | open | PARTLY: category is right now (Supplies…), activity still "Expense Adjustment" for Pay-part payments and "Expense" for Mark paid |
| D-CASH-P1-04 counted pre-filled | open | FIXED (empty field) |
| D-CASH-P1-05 reopen erases closed record | open | STILL THERE |
| D-CASH-P1-06 no float/deposit step | open | FIXED |
| D-CASH-P2-01 party/note not shown | open | STILL THERE |
| D-CASH-P2-02 breadcrumb Dashboard | open | STILL THERE |
| D-CASH-P2-03 US date format | open | STILL THERE |
| D-CASH-P2-04 http:// pagination links | open | STILL THERE (bookings path "http://api.bingi.app/api/bookings") |
| DOC-P1-12 no cashbox day report/export | open | STILL THERE (no export/print on any Cashbox tab) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| D-CASH-P0-02 | Service cash changes the drawer but has no line in the cash log | Other services → Cash sale 2,400 (OSO-YX4PPOSKHA), 405 + refund (OSO-TGHFFVLZZR); open Cashbox | 3 visible rows "Service payment / refund"; in − out = drawer | no rows; movement ids 128–130 skipped; totals 21,166.45 vs drawer 23,566.45; "Where cash came from" has no Services line | movements list/totals must include the service source type; add category service_payment |
| D-CASH-P1-05 | Reopen wipes the first close (count, variance, bank deposit, kept cash) | close with −87.07 + deposit 600, reopen | history row "closed 18:26 … reopened 18:26 reason" | all null, row gone | keep closure versions |
| D-CASH-P1-07 | Today cards and breakdown use only the latest 30 movements | >30 movements in a day | full-day totals | "latest 30 of 36 entries" → wrong Cash in/out and "Where cash went" | use movements `totals` from the API / group on server |
| D-CASH-P1-08 | Closing an older day drops its kept cash into today's open drawer and rewrites today's opening float | close 2026-02-01 keeping 6,000 while 28 Nov is open | ask "put 6,000 into today's drawer?" or keep it as a pending carry-over | CBM-120 +6,000 added silently, opening float 0 → 6,000 mid-day | confirmation + keep opening_balance immutable |
| D-CASH-P1-09 | Counted cash on an empty box becomes real money | open a box with 0, no movements, close with counted 35,610 | block or require owner-level "cash found" entry | accepted with a free-text reason; carried as float | large excess → require cash-in entry / second approval |
| D-CASH-P1-10 | Shortage / excess not posted anywhere | close with −87.07 | "Cash short 87.07" line in movements + Reports | only on the closed-day row | post variance movement + show in Daily Sales |
| D-CASH-P2-05 | "1 earlier day is still open" shown on that day's own page | view 2026-02-01 while open | no banner | banner lists itself | filter date < viewed date |
| D-CASH-P2-06 | Two activity names for the same thing | Mark paid vs Pay part | "Expense" | "Expense" / "Expense Adjustment" | one label |
| D-CASH-P2-07 | "Adjustment workflow for past dates" does not exist | reopen past day | link to the workflow | 422 text only | add or reword |
(D-CASH-P2-01/02/03/04 from the old list still apply.)

---

## 3. Finance (/dashboard/finance) — view only

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Overview (T0, 18:28, 20:18, 20:30, T+30, T+60) | OK | every KPI Tk. 0.00; GET finance/summary: total_collected 0, total_hotel_payable 0, commission_receivable 0, owed_to_bingi 0, available_balance 0 |
| Ledger | OK empty | 0 rows all session; type filter: Paid online, Booking fee you owe, Hotel Payable, BinGi Commission, Gateway Fee, SMS & Email Cost, Refund Adjustment, Settlement Reserved, Settlement Paid |
| Payouts | OK | "Tk. 0.00 available · No valid bank or mobile wallet account configured · Add an active bank or mobile wallet account in Settings > Payments first. · No available balance is ready for a payout request." Request payout NOT clicked |
| Statement | OK | all 0.00; CSV / PDF buttons present (not downloaded: nothing in it) |
| Commissions | PARTLY (P1) | "Gross booking value Tk. 17,987.38 · Commission deducted 0.00 · Hotel payable Tk. 17,987.38"; Manual Booking 3 snapshots avg 0.00%, Meal Order 8 × 0.00%, QR Food Order 1 × 0.00% |
| Refunds | OK empty | form Payment ID / Transaction ID / Amount / Reason, "BinGi approves and processes it" |
| Subscription invoices | BUG (P2) | tab body completely empty (no rows, no empty text) while Billing lists SIN-2026-000013 / 000014 |
| Deep link ?tab=settlements | BUG (P1) | page opens on Payouts and the 7 tabs stop reacting (same as D-PAY-P1-06) |

### Business logic checks (what the system does, in plain words)
| Check | Expected | Actual | Result |
|---|---|---|---|
| Desk cash in Finance (D-FIN-P0-01) | cash never becomes "BinGi holds for you" | 22,387.38 of cash collected → Finance collected 0, payable 0, available 0, ledger 0 rows | FIXED |
| Commission on own restaurant cash (C-MEAL-P0-01) | 0 | 9 meal snapshots at 0.00%, commission_receivable 0 | FIXED |
| Walk-in fee | 0% | Manual Booking snapshots 0.00%; Billing "4% · 0.5% · 0%" | FIXED (old 0.01% gone) |
| Subscription payment as hotel income (D-FIN-P0-02) | never | no paid subscription invoice exists here (2 cancelled ৳11,425); ledger 0 | NOT REPRODUCIBLE HERE |
| Commissions tab wording | cash is not "payable by BinGi" | "Hotel payable Tk. 17,987.38" = Σ of every cash payment snapshot | MISLEADING (P1) |
| Commission gross = collections | equal | 17,987.38 = Reports collections 17,987.38 at 20:26 | MATCH |
| Refunded payment in commission gross | removed or shown negative | final gross 28,956.38 (17 snapshots) = collections 28,551.38 + the refunded 405 | WRONG +405 (P2) |
| Online payment → ledger, fee 4% / 0.5% | — | NOT TESTED (no gateway allowed) | — |

How it works now (observed): only money paid online through BinGi enters Finance. Each desk payment only creates a "commission snapshot" with rate 0%. Marketplace fee 4%, website 0.5%, walk-in 0% (Billing + Dashboard tiles). Available balance = online collected − commission − gateway − SMS/email − refunds − payouts requested. With no online payment the whole module stays at zero — correct for a hotel owner. What still looks wrong: the Commissions tab calls desk cash "Hotel payable".

### UI/UX vs approved design
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | 4: Overview · Ledger · Payouts · Statement | 7 (+ Commissions, Refunds, Subscription invoices) | NO |
| Overview KPIs | Paid online · BinGi booking fees · Gateway fees · SMS & email · Online refunds · Paid out to you | Paid online through BinGi · Commission · Gateway fees · SMS & email cost · Refunded · Hotel payable · Pending settlement · Settled amount | PARTLY |
| Subtitle + "cash stays with you" note | yes | yes, and now the data agrees | MATCH |
| Payout card | request + list | same, good empty/blocked state | MATCH |

### Old issues status
| ID | old property | new account |
|---|---|---|
| D-FIN-P0-01 desk cash/bKash as BinGi payable | open | FIXED / not reproducible (all zero with 22K cash) |
| D-FIN-P0-02 subscription payment raises payable | open | NOT REPRODUCIBLE HERE (no paid invoice) |
| D-FIN-P1-01 5% on restaurant cash | open | FIXED (0%) |
| D-FIN-P1-02 statement ignores SMS | open | NOT REPRODUCIBLE HERE (all 0) |
| D-FIN-P1-03 refund not reserved | open | NOT REPRODUCIBLE HERE |
| D-FIN-P2-01 raw labels | open | PARTLY (ledger filter labels are clean; no rows to check) |
| D-FIN-P2-02 ?tab deep link breaks tabs | open | STILL THERE and wider (any ?tab= value; also Payments) → raised to P1 |
| D-FIN-P2-03 payout period in future | open | NOT REPRODUCIBLE HERE (form disabled) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| D-FIN-P1-04 | Commissions tab shows desk cash as "Hotel payable" | Finance → Commissions | "Collected at the hotel 17,987.38 · BinGi fee 0" | "Hotel payable Tk. 17,987.38" (Overview says 0.00) | rename; split online vs at-hotel |
| D-FIN-P1-05 | ?tab= deep link locks tabs | /dashboard/finance?tab=settlements → click Statement | Statement | stays on Payouts | same fix as D-PAY-P1-06 |
| D-FIN-P2-05 | Subscription invoices tab blank | open tab | list or "No invoices yet" | empty area | empty state / same source as Billing |
| D-FIN-P2-06 | 7 tabs instead of 4 | — | prototype | Commissions / Refunds / invoices extra | fold into Ledger filters and Billing |
| D-FIN-P2-07 | Refunded payment stays in commission gross | refund a service cash sale | gross 28,551.38 | 28,956.38 | reverse snapshot on refund |

---

## 4. Expenses / Operations (/dashboard/operations)

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| First use | PARTLY | 1 owner expense EXP-2026-000018 (2,500 pending). "Categories & rules": "No categories yet", but the New expense dropdown offers Staff Salary, Utilities, Supplies, Maintenance, Marketing… (built-in list that cannot be seen or edited in Categories) |
| Create expense (UI) | OK | POST operations/expenses 201; toast "Expense recorded successfully." |
| Status after create | BUG (P1) | approval rule is "Off / Now: off", API sent_for_approval false, needs_approval false — yet status = pending, list chip "Waiting approval", Overview "Needs approval · Approve", KPI "Awaiting Approval" |
| Pay without approval | BUG (P1) | POST …/EXP-2026-000020/payments 201 "fully paid" on a pending expense; also EXP-029 5,000 and EXP-030 1,300. Approved-by stays empty. (Right when the rule is off — but then nothing should say "waiting approval".) |
| Approve / Mark paid (UI) | OK | PATCH …/status approved 200; "Mark paid BDT 350.00" → "Expense marked as completed", panel shows "Cash · Kawsar Alam · Cashbox CBM-2026-000091 · Paid in full with Mark paid." |
| Part payments ×3 expenses | OK | 500 + 1,500; 333 + 666; 1 + 3,999 + 1; overpay 422 "You can pay at most BDT 666.00"; after full 422 "already fully paid" |
| Cash + bKash on one expense | BLOCKED (P2) | 422 "This expense is paid by Cash. Record the rest the same way (cash stays cash, non-cash stays non-cash)." A hotel cannot pay a bill half cash, half bKash |
| Reject ×3 | OK | pending → rejected; approved-unpaid → rejected; part-paid → 422 (also draft / delete 422). Paying a rejected expense 422 |
| Rejected → approved again | CHECK (P2) | allowed (EXP-025), no reason asked |
| Edit amount after payment ×3 | BUG (P1) + OK | (a) paid 350 → 500: accepted, "paid" jumps to 500 and CBM-111 takes 150 more cash from the drawer, no question asked; (b) 2,000 → 1,500 below paid: 422 "The total cannot be less than what is already paid (2,000.00)."; (c) 1,200 → 200 (= paid): accepted but status stays "approved / To pay" with due 0 |
| Edit date after payment | CHECK (P2) | paid expense moved to 2027-01-01 accepted (restored) |
| Switch method after payment | OK blocked | 422 "already has payments, so it cannot switch between cash and non-cash" |
| Non-cash expenses | OK | bKash 777 / Bank Transfer 5,000 / bKash 2,250.75 → no cashbox movement. Note: property has only "Cash" as payment method, API still accepts "bKash", "Bank Transfer" text |
| Supplier bills tab | OK | empty state at 20:40 "No bills to pay · When goods are received on a purchase order in Inventory, the bill appears here." After agent C received goods: 4 bills (GRN-0001…0004 · PO · Invoice no. · date · due). Pay sheet: Bill total / Already paid / Due / Amount / Paid by / Reference / Note, "This records one expense for the bill (category Supplies, paid to the supplier). Cash comes out of today's Cashbox." |
| Pay supplier bill ×3 | OK | GRN-0001 600 cash full (UI, POST operations/supplier-bills/3/pay 201 → EXP-2026-000034 completed); GRN-0002 1,000 + 1,400 cash (overpay 2,000 → 422 "at most BDT 1,400.00", bKash on a cash bill → 422, pay again → 422 "already paid"); GRN-0003 720 bKash (720.50 → 422, 0 → 422). Drawer 29,730.45 → 26,730.45 = −3,000 cash exactly |
| Unpaid bills in totals | BUG (P1) | GRN-0004 3,150 unpaid (6,870 before my payments) is not in Overview "Due Amount" (14,399.00) or any report; a bill becomes an expense only when first paid |
| Waiting-approval panel | BUG (P1) | EXP-2026-000033: banner "This expense is waiting for approval." + buttons Reject / Edit / Approve AND "Pay part or all"; Change status list Draft / Waiting approval / Approved / Paid / Rejected |
| Payees | OK | created PAYEE-2026-000005; 3 expenses with payee + reference no. (3,300 pay 1,300 · 480 full · 2,250.75 bKash); Inventory supplier "Hamim" offered with "Use as payee" |
| Audit log | PARTLY (P2) | "recorded payment of 1.00 on expense · Kawsar Alam · Expense #24", "created" + "created expense" twice, "updated" without detail |
| Sidebar "accounts" sub-link (?tab=accounts) | BUG (P2) | opens the Overview |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Overview "Expenses (approved + paid)" | Σ approved + completed | 27,001.50 (18:28) / 33,032.25 (20:30) = hand sum | MATCH |
| Paid Amount | Σ paid_amount | 14,602.50 / 18,633.25 | MATCH |
| Due Amount | total − paid | 12,399.00 / 14,399.00 | MATCH |
| Awaiting approval | pending only | 2,500 (owner's) | MATCH |
| Cash paid vs Cashbox | equal | 10,605.50 = Σ 12 expense movements | MATCH |
| "Collected" card | all guest money | 22,387.38 = Reports collections | MATCH |
| "Net (collected − expenses)" | collected − paid | 22,387.38 − 33,032.25 = −10,644.87 (uses approved incl. 14,399 unpaid) | WRONG basis (P1, old D-EXP-P1-02) |
| Payroll | shown in Expenses | E's draft payroll 394,000 not visible here (unpaid, so no money effect yet) | NOT TESTED (no payroll paid) |

### UI/UX vs approved design
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Title | "Expenses" | sidebar/top bar "Expenses", H1 "Operations" | NO |
| Overview | 4 money cards (Spent · To pay · Waiting approval · Left after costs) + payroll | 10 cards + "Operations settings" debug block ("Recent expenses loaded 1 rows", "Account tracking mode") | NO |
| Expense panel | Approve / Reject / Pay buttons | "Change status" dropdown (Draft … Paid … Rejected) + Pay part or all + Mark paid | PARTLY |
| List | search + status/category/payee filters | same | MATCH |
| Tabs | Overview · Expenses · Supplier bills · Payees · Categories & rules · Activity | "Audit log" | PARTLY |
| New expense | — | placeholder "Internet bill, kitchen stock, salary payout..."; Payment method asked at creation | PARTLY |

### Old issues status
| ID | old property | new account |
|---|---|---|
| EXP-P0-01 pay before approval | fixed | REGRESSION-LIKE: no rule → pending expenses are payable while UI says waiting approval (D-EXP-P1-05) |
| EXP-P0-02/03/04, NEW-EXP-P0-01 (cash post, reject/draft/delete paid) | fixed | FIXED (all re-checked 3×) |
| D-EXP-P1-01 status dropdown | open | STILL THERE |
| D-EXP-P1-02 Net deducts unpaid | open | STILL THERE |
| D-EXP-P1-03 refund advice → Cash in has no "refund from payee" reason | open | STILL THERE (reasons: float, owner, bank, change, other) |
| EXP-P1-04 bKash twice | open | NOT REPRODUCIBLE HERE (only Cash configured) |
| EXP-P1-07 no default categories | open | PARTLY: built-in names in the dropdown, Categories tab empty |
| EXP-P1-08 payment method at create | open | STILL THERE |
| D-EXP-P2-01/02/03 (H1, audit rows, placeholder), EXP-P2-07 debug block | open | STILL THERE |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| D-EXP-P1-04 | Raising the amount of a paid cash expense silently takes more cash | EXP-019 paid 350 → edit amount 500 | due 150, status "Partly paid", user records the extra payment | paid = 500, CBM-111 −150 from the drawer, no warning | keep paid_amount; reopen as partly paid |
| D-EXP-P1-05 | "Waiting approval" without an approval rule; payable anyway | rule Off → New expense → pay | status "To pay"; no Needs-approval card | pending / Waiting approval / Approve button; payment API 201; Approved-by empty | status "approved (auto)" when rule off |
| D-EXP-P1-06 | Lowering total to the paid amount leaves "To pay" | EXP-027 1,200 (paid 200) → 200 | Paid / completed | approved, due 0, counted in "Approved Expenses" | recompute status on edit |
| D-EXP-P1-02 | "Net" card deducts unpaid approved bills | Overview | collected − paid | collected − approved | use paid_amount |
| D-EXP-P1-07 | Unpaid supplier bills are in no payable total | receive goods, do not pay | Due includes GRN bills (3,150) | Due 14,399.00 without them | create the payable at goods receipt |
| D-EXP-P2-04 | Categories tab empty while form has built-in categories | Categories & rules | same list both places | "No categories yet" | seed defaults as real rows |
| D-EXP-P2-05 | One expense cannot mix cash and non-cash | pay 1 cash then bKash | allowed (split) | 422 | per-payment method |
| D-EXP-P2-06 | Sidebar "accounts" link opens Overview | Expenses submenu | Accounts tab or hide link | Overview | hide when accounts off |
| D-EXP-P2-07 | Paid expense date can move to a future year; rejected → approved without reason | edit / status | block or ask reason | accepted | rules |
(D-EXP-P1-01, D-EXP-P1-03, D-EXP-P2-01/02/03 from the old list still apply.)

---

## 5. Billing & Subscription (/dashboard/billing-subscription) — view only

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Page | loads | "BinGi Ultra · Active · Monthly billing · Change plan · Next bill · 28 Aug 2027 · Renews 28 Aug 2027 · Nothing due now" |
| Rows | OK | Rooms billed "17 · 5 in use" · Bills go to Kawsar Alam · Booking fees "4% · 0.5% · 0%" · How billing works |
| Bills | CHECK | "November 2026 · SIN-2026-000014 · Cancelled · ৳11,425" and "SIN-2026-000013 · Cancelled · ৳11,425" on a day-old account |
| Change plan / pay / invoice download | NOT CLICKED | out of scope |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Next bill for "Monthly billing" | about one month ahead (28 Dec 2026) or end of paid period | 28 Aug 2027 (API next_billing_date 2027-08-28, current_period_start 2026-11-28, current_period_end 2027-05-28, auto_renew false, activation_paid false, setup_fee waived) — three different dates/meanings | WRONG / unclear (P1) |
| Rooms billed | quota + used | 17 · 5 in use (API billable_rooms 17) | OK (old "—" fixed) |
| Invoice math | 17 rooms × rate | ৳11,425 cancelled twice; per_room_rate null — cannot be verified from the page | CHECK |
| Subscription money in hotel Finance | none | ledger 0, payable 0 | OK |
| Same invoices in Finance tab | listed | blank | P2 |

### UI/UX vs approved design
| Screen | Prototype (settings/billing.tsx) | Live | Match |
|---|---|---|---|
| Plan card | plan, cycle, this month's bill, auto-pay | plan, cycle, next bill, renews | PARTLY |
| Rows | Rooms billed, Bills go to, Booking fees with labels, Auto-pay, How billing works | same minus Auto-pay; fees without labels | PARTLY |
| Bills | list + Pay / overdue banner | list (2 cancelled) | MATCH |

### Old issues status
| ID | old property | new account |
|---|---|---|
| D-BILL-P1-01 next bill in the past | open | DIFFERENT: now 9 months in the future on a monthly plan (D-BILL-P1-03) |
| D-BILL-P1-02 rooms billed "—" | open | FIXED |
| D-BILL-P2-01 fees without labels | open | STILL THERE ("4% · 0.5% · 0%") |
| D-BILL-P2-02 Cancelled vs Void / raw plan code | open | NOT REPRODUCIBLE (Finance tab blank); API plan_code PLAN_ENTERPRISE vs name "BinGi Ultra" |

### Bugs
| ID | What | Expected | Actual | Fix idea |
|---|---|---|---|---|
| D-BILL-P1-03 | Next bill / renew date does not fit "Monthly billing" | 28 Dec 2026, or "Paid until 28 May 2027" | "Next bill 28 Aug 2027 · Renews 28 Aug 2027"; period end 28 May 2027 | one date source; say what is paid until when |
| D-BILL-P2-03 | Two cancelled ৳11,425 bills are the first thing a new owner sees | hide cancelled drafts or explain | 2 × Cancelled | filter / label "replaced" |
| D-BILL-P2-01 | Fees without labels | "Marketplace 4% · Website 0.5% · Walk-in 0%" | "4% · 0.5% · 0%" | labels |

---

## 6. Reports (/dashboard/reports)

API: GET reports/{daily-sales, daily-sales-register, revenue, bookings, occupancy, guests, payments, expenses, meals}?preset=… (+ Master Sales and Dashboard Summary on screen).

### Screens & functions tested
| Report / function | Result | Evidence |
|---|---|---|
| Daily Sales, empty account | BUG (P1) | Expenses BDT 2,500.00 · Net Cash BDT −2,500.00 from one pending expense |
| Daily Sales 20:30 | bases mixed | Gross 32,287.38 · Room 25,650 · Food 3,037.38 · Service 3,600 · Collections 22,387.38 · Refunds 405 · Expenses 36,382.25 · Net Cash −14,399.87 · Outstanding 10,759.25 |
| Master Sales 20:26 | BUG (P1) | Completed Expenses 5,401.50 · Cashbox In 68,342.94 · Out 10,196.49 · net 58,146.45 |
| Sales Register | OK | 2 rows WBK-107 / 108 with total, paid, due, method |
| Dashboard Summary | loads | Today's Revenue 22,937.38 · Bookings 2 · Occupancy 25% · Available 2 · Total Due 5,404.25 |
| Revenue / Booking / Occupancy / Guest | load | see reconciliation; Booking report base 22,000 · VAT 1,100 · service 2,200 · payable 26,850 · paid 16,950 · due 9,900 |
| Payment report | BUG (P1) | methods "Cash 12 · 17,987.38" + "cash 3 · 2,400.00"; buckets advance 5,100 · full 7,526 · other 10,166.38 (Σ 22,792.38 ≠ collected 22,387.38; the walk-in "full now" 4,600 sits in Other) |
| Expense report | BUG (P1) | Total 36,382.25 (15 entries incl. pending + rejected) · Revenue 32,287.38 (booked, not received) · Net Profit −4,094.87 · margin −12.68% |
| Meal report | OK | meal revenue 3,037.38 = meals module; API average_order_value 276.13 = revenue / all 11 orders incl. cancelled (C noted) |
| Presets | OK / P2 | today, yesterday, last 7, this month, last month, custom all 200. API preset=last_30_days answered with 2026-11-28..2026-11-28. Reversed range (29 Nov → 20 Nov) 200 with zeros, no message. date_from=abc → HTTP 500 |
| Empty range | OK | "Nothing for this range. Try another date range."; but "Outstanding Due" stays 10,759.25 for last month, future and empty ranges (it is "as of now", not labelled) |
| Excel | OK / P2 | daily_sales-report.xlsx 8,032 B; header "BINGI HOTEL MANAGEMENT · Daily Sales Summary · Hotel Noorjahan · Date Range 2026-11-28 to 2026-11-28 · Generated At 28 Nov 2026, 08:26 PM · Generated By Kawsar Alam"; values equal the API at that minute (Gross 25,337.38, Collections 20,387.38, Expenses 30,351.50); money as TEXT "BDT 25,337.38" (2 numeric cells) |
| PDF | OK / P2 | daily_sales-report.pdf 917,798 B, 2 pages, dompdf 3.1.5, fonts DejaVuSans / DejaVuSans-Bold / Times-Bold (no Bengali font), ~5 s; text not machine-read (compressed) |
| Print | OK | opens a blob: preview tab (no freeze); content not readable by the tool |
| Per-table CSV | NOT TESTED | time |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Collections = Σ payments | 16,950 + 3,037.38 + 2,805 − 405 = 22,387.38 | 22,387.38 | MATCH |
| Collections = Cashbox guest cash | room 16,950 + food 3,037.38 + service 2,400 | 22,387.38 (service part only via balance, not via rows) | MATCH |
| Refund handling | counted once | collections already net of the 405 refund AND "Refunds 405" subtracted again: Net Cash = 22,387.38 − 405 − 36,382.25; refund_adjusted_revenue 21,982.38 | WRONG −405 (P1) |
| Expenses | paid (18,633.25) or at least approved (33,032.25) | 36,382.25 = all 15 incl. pending 2,500 + rejected 850 | WRONG (P1) |
| Net Cash | cash in − cash out = 22,387.38 − 10,605.50 = 11,781.88 | −14,399.87 | WRONG (P1) |
| Outstanding Due | booking due 9,900 | 10,759.25 = 9,900 + cancelled food orders 454.25 (OFO-017 109.25, OFO-018 299, +1 of 46) + cancelled/refunded service 405 | WRONG +859.25 (P1) |
| Master Sales "Completed Expenses" | paid 14,602.50 (at 20:26) | 5,401.50 (only status completed) | WRONG (P1) |
| Master Sales Cashbox In | today's box 31,032.94 | 68,342.94 (adds boxes of 2026-02-01/02/03 opened today: 36,110 + 1,000 + 200; counts floats + carry-over) | WRONG (P1) |
| Room sales | Σ booking totals 26,850 | 25,650 (−1,200 = airport pickup service on WBK-107, shown under Service 3,600 = 2,400 + 1,200) | OK (explained) |
| VAT / service charge | 5% + 10% of base | base 22,000 → VAT 1,100, service 2,200 | MATCH |
| Occupancy | one number | Occupancy report total_rooms 5 (6 at 18:28), occupied 1, available 2; Dashboard "25% · 1 of 4 rooms · 3 available" | DIFFERENT (P1, B's area) |

### UI/UX vs approved design
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Report list | Daily sales · Sales register · Revenue & profit · Occupancy/ADR/RevPAR · Bookings & sources · Guests · Payments · Expenses · Restaurant & Bar · Other services · Inventory · Staff cost | Master Sales · Daily Sales · Sales Register · Dashboard Summary · Revenue · Booking · Occupancy · Guest · Payment · Expense · Meal | PARTLY (no Services / Inventory / Staff cost, no ADR / RevPAR) |
| Daily sales KPIs | "Expenses paid", Net cash = collections − refunds − expenses paid | all-status expenses | NO (logic) |
| Date range + PDF / Excel / Print | yes | yes | MATCH |
| Money format | ৳ | "BDT 22,387.38" | NO |

### Old issues status
| ID | old property | new account |
|---|---|---|
| D-REP-P1-01 expenses incl. draft/pending/rejected | open | STILL THERE (visible from the first expense) |
| D-REP-P1-02 Net Cash not cash | open | STILL THERE |
| D-REP-P1-03 duplicate Cash row | open | STILL THERE — cause found: service payments stored as "cash", others "Cash" |
| D-REP-P1-04 refund due = advance | open | NOT REPRODUCIBLE HERE (refund_due 0 with advances 5,100) → looks FIXED |
| D-REP-P1-05 outstanding 3 numbers | open | STILL THERE (10,759.25 vs 9,900) — cause found: cancelled orders counted |
| D-REP-P1-06 Master Sales completed expenses | open | STILL THERE (5,401.50 vs 14,602.50) |
| D-REP-P1-07 Meal report ≠ Daily Sales food | open | FIXED (3,037.38 both) |
| D-REP-P1-08 Expense report revenue basis | open | PARTLY (now equals gross booked sales 32,287.38; still not received money) |
| D-REP-P1-09 room sales gap | open | explained here (service on booking) |
| D-REP-P2-02 Excel money as text / generic title | open | PARTLY (hotel name added; money still text) |
| D-REP-P2-03 PDF ~0.9 MB, DejaVu | open | STILL THERE |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| D-REP-P1-01 | Expenses = every expense row | Daily Sales / Expense report | paid 18,633.25 | 36,382.25 | status in (approved, completed) and paid_amount for cash views |
| D-REP-P1-02 | Net Cash is not cash | Daily Sales | 11,781.88 | −14,399.87 | cash collections − cash paid out |
| D-REP-P1-10 | Master Sales cashbox totals mix days and floats | Master Sales today | 31,032.94 in / 10,086.49 out (and separate "float/carry") | 68,342.94 / 10,196.49 | filter by business_date; exclude opening + carry_over |
| D-REP-P1-11 | Outstanding Due counts cancelled food + service orders | cancel an unpaid order | not due | +859.25 | exclude cancelled / refunded |
| D-REP-P1-12 | Refund deducted twice | service 405 paid then refunded | collections 22,792.38 − refunds 405, or 22,387.38 − 0 | 22,387.38 − 405 | pick one basis |
| D-REP-P1-03 | Two "Cash" rows | Payment methods table | one | "Cash" + "cash" | normalise method |
| D-REP-P1-06 | Completed Expenses ignores part payments | Master Sales | Σ paid_amount | status = completed only | use payments |
| D-REP-P2-06 | Payment buckets | Payment report | walk-in "full now" under Full payments; buckets net of refunds | 4,600 and 5,750 under "Other collections"; bucket sum 28,956.38 vs collected 28,551.38 | classify by booking payment type |
| D-REP-P2-04 | preset=last_30_days returns today only; reversed range accepted; bad date → 500 | API | 30 days; 422; 422 | as stated | validation |
| D-REP-P2-05 | Outstanding Due ignores the date range without saying so | Last month | label "as of today" | same number in every range | label |
(D-REP-P2-01/02/03 from the old list still apply.)

---

## Test data created (all 28 Nov 2026, all by agent D, prefix QAN-D)

### Expenses (Operations)
| ID | Title | Total | Paid | Method | Status now | Payments (time → cashbox movement) |
|---|---|---|---|---|---|---|
| EXP-2026-000019 | QAN-D Cash expense 1 soap | 500 (was 350) | 500 | Cash | completed | 350 18:22:39 CBM-091 · +150 auto on edit 18:25:16 CBM-111 |
| EXP-2026-000020 | QAN-D Cash expense 2 tea | 125.50 | 125.50 | Cash | completed | 18:23 |
| EXP-2026-000021 | QAN-D Cash expense 3 laundry | 1,000 | 1,000 | Cash | completed | 18:23 |
| EXP-2026-000022 | QAN-D Part-pay 1 plumber | 2,000 | 2,000 | Cash | completed | 500 + 1,500 18:23 |
| EXP-2026-000023 | QAN-D Part-pay 2 printing | 999 | 999 | Cash | completed | 333 + 666 18:23 |
| EXP-2026-000024 | QAN-D Part-pay 3 generator | 6,000 | 4,001 | Cash | approved, due 1,999 | 1 (CBM-107) + 3,999 (CBM-108) 18:24 · 1 (CBM-117) 18:27 |
| EXP-2026-000025 | QAN-D Reject 1 pending | 400 | 0 | Cash | approved (rejected then re-approved), due 400 | — |
| EXP-2026-000026 | QAN-D Reject 2 approved | 850 | 0 | Cash | rejected | — |
| EXP-2026-000027 | QAN-D Reject 3 partpaid | 200 (was 1,200) | 200 | Cash | approved, due 0 | 200 18:24:58 CBM-109 |
| EXP-2026-000028 | QAN-D bKash expense 1 ads | 777 | 777 | bKash | completed | 18:25, no cash |
| EXP-2026-000029 | QAN-D Bank expense 2 rent | 15,000 | 5,000 | Bank Transfer | approved, due 10,000 | 18:25, no cash |
| EXP-2026-000030 | QAN-D Supplier bill 1 rice (payee, ref QAN-D-INV-1) | 3,300 | 1,300 | Cash | approved, due 2,000 | 20:29:05 CBM-131 |
| EXP-2026-000031 | QAN-D Supplier bill 2 oil (ref QAN-D-INV-2) | 480 | 480 | Cash | completed | 20:29:06 CBM-132 |
| EXP-2026-000032 | QAN-D Supplier bill 3 gas (ref QAN-D-INV-3) | 2,250.75 | 2,250.75 | bKash | completed | 20:29, no cash |
| EXP-2026-000033 | QAN-D Pending view test | 60 | 0 | Cash | pending | — |
| EXP-2026-000034 | Supplier bill GRN-0001 · Hamim (C's goods receipt, paid by me, note "QAN-D bill pay 1 full cash") | 600 | 600 | Cash | completed | ~20:50 |
| EXP-2026-000035 | Supplier bill GRN-0002 · Hamim | 2,400 | 2,400 | Cash | completed | 1,000 + 1,400 ~20:51 |
| EXP-2026-000036 | Supplier bill GRN-0003 · Hamim | 720 | 720 | bKash | completed | ~20:51, no cash |
Totals (mine): 37,662.25 recorded · 22,353.25 paid · cash paid 13,605.50 · non-cash 8,747.75. Not mine: EXP-2026-000018 Internet Bill 2,500 pending (owner) — untouched. GRN-0004 3,150 left unpaid. Note: I paid three supplier bills that came from agent C's goods receipts (the only way to test the bill flow); C's stock records were not changed.
Payee: PAYEE-2026-000005 "QAN-D Supplier Rahman Traders".

### Cashbox
| When | Box | Entry | Amount |
|---|---|---|---|
| 18:23 | CB-2026-000023 (28 Nov) | Cash in · Top up the float · "QAN-D Owner float" | +5,000.00 |
| 18:24 | same | Cash out · Owner withdrawal · CBM-100 | −700.00 |
| 18:24 | same | Cash in · owner_deposit | +1,234.56 |
| 18:24 | same | Cash in · bank_withdrawal | +800.00 |
| 18:24 | same | Cash out · bank_deposit | −450.00 |
| 18:24 | same | Cash out · petty_cash | −99.99 |
| 18:24 | same | Cash in · other CBM-105, reversed by CBM-106 | +11.00 / −11.00 |
| 18:26:10 | same | CLOSE #1 counted 2,600 (short 87.07), deposit 600, kept 2,000 → REOPENED ~18:26:40 (record erased by the system) | — |
| 18:27:23 | CB-2026-000025 (2026-02-01) | opened with float 35,610 (carried from owner's 2026-01-28 close); +500 owner_deposit; −110 petty_cash; CLOSED matched 36,000, deposit 30,000 (QAN-D-SLIP-2), kept 6,000 | — |
| 18:27:45 | CB-2026-000023 (28 Nov) | Carry Over from CB-2026-000025, CBM-120 (automatic) | +6,000.00 |
| 18:28 | CB-2026-000026 (2026-02-02) | float 1,000, CLOSED short 900 (−100), deposit 900 (QAN-D-SLIP-3) | — |
| 18:28 | CB-2026-000027 (2026-02-03) | float 200, CLOSED over 250.75 (+50.75), deposit 250.75 (QAN-D-SLIP-4) | — |
Net effect of my manual cashbox entries on today's drawer: +5,000 +1,234.56 +800 −700 −450 −99.99 +6,000 (carry-over) = **+11,784.57 that is test money, not guest money**; my expense + supplier-bill cash-outs: −13,605.50. Today's box CB-2026-000023 is left OPEN.
Downloads (browser only): payments CSV, daily_sales-report.xlsx, daily_sales-report.pdf.
Settings changed: none. Request payout, Change plan, pay bill, gateways: not touched.

## Not tested (why)
- Online payment → Finance ledger, commission 4% / 0.5%, gateway fee, settlement/payout, refund approval: real gateway / payout forbidden. Finance could only be verified in its all-zero state.
- Next calendar day (29 Nov) opening: only the suggestion (2,000) was read after close #1; real carry-over was proven on past dates (2026-01-28 → 2026-02-01 → today).
- Payroll payment effect on Expenses/Reports: E left payroll as draft (394,000 unpaid).
- Reports per-table CSV, Sales Register / other report exports (only Daily Sales Excel + PDF checked), PDF text content (compressed streams).
- Print on Payments: one freeze, one clean run — inconclusive.
- Roles/permissions (owner login only), narrow-width layout, Bangla UI.
- Prototype comparison done from prototype source labels + the old audit's screen comparison; the live prototype tab was not opened (time).


---

## Appendix — raw working log (kept for evidence)


Expenses (all mine, prefix QAN-D; drawer checked after every step, every step matched to the paisa):
- EXP-019 350 Supplies: UI create -> "Needs approval" -> Approve -> Mark paid (UI) -> cash movement CBM-091 -350 (type "expense"). Later EDIT amount 350->500 on the PAID expense: 200 OK, paid became 500 automatically and CBM-111 -150 "expense_adjustment" left the drawer with no warning.
- EXP-020 125.50 Utilities: paid by API while status "pending" (never approved) -> 201 "fully paid", status completed, approved_by empty. No approval rule exists on this property (sent_for_approval false) but the UI lists every new expense under "Needs approval / Waiting approval".
- EXP-021 1,000 Supplies approve -> pay 1,000. EXP-022 2,000 Maintenance: 500 + 1,500. EXP-023 999 Marketing: 333, overpay 700 -> 422 "at most BDT 666.00", 666, +1 after full -> 422.
- EXP-024 6,000 Maintenance: 1 cash; bKash 2,000 -> 422 "paid by Cash… cash stays cash"; 9,000 -> 422; 3,999; +1 (18:27) => paid 4,001 due 1,999.
- EXP-025 400 Marketing: rejected -> pay 422 "A rejected expense cannot be paid" -> approve again 200 (rejected -> approved allowed). Left approved, unpaid.
- EXP-026 850 Utilities: approved -> rejected (unpaid) OK. EXP-027 1,200 Supplies: pay 200 -> reject/draft/delete all 422; edit total 1,200->200 OK (paid 200, due 0) but status stays "approved" (not completed); ->100 422 "cannot be less than what is already paid".
- EXP-022 edit 2,000->1,500 (< paid) 422. EXP-023 switch method to bKash after cash payments 422. EXP-019 date -> 2027-01-01 on a paid expense accepted (put back to 2026-11-28).
- EXP-028 777 Marketing method bKash: pay bKash 777 -> completed, drawer unchanged (correct). EXP-029 15,000 Utilities "Bank Transfer": pay 5,000 (no approval) -> drawer unchanged; cash 100 on it -> 422.
Cashbox today CB-2026-000023: cash in 5,000 float (UI), cash out 700 owner (UI), cash in 1,234.56 owner_deposit, 800 bank_withdrawal, cash out 450 bank_deposit, 99.99 petty_cash, cash in 11 "other" + reversed (CBM-105/106), idempotent replay OK (second call 200 replayed, counted once). Validation: 0 / negative / unknown category / withdrawal above drawer all 422.
Close #1 (today, UI, 18:26:10): expected 2,687.07, counted 2,600 (shortage -87.07, reason required), bank deposit 600 slip QAN-D-SLIP-1, kept 2,000. While closed: cash expense 409, cash in 422, 29 Nov opening suggestion 2,000. Reopen (API, ~18:26:40): status open, counted/variance/deposit/carry all null again, row gone from Closed days.
Past-date chain: 2026-02-01 CB-025 opened with suggested float 35,610 (from owner's 2026-01-28 close), +500 -110, closed MATCH 36,000, deposit 30,000 slip QAN-D-SLIP-2, kept 6,000 -> the 6,000 was carried into TODAY's already-open box (CBM-120 carry_over +6,000 at 18:27:45, today's opening_balance changed 0 -> 6,000). 2026-02-02 CB-026 float 1,000 closed SHORT 900 (-100) all deposited. 2026-02-03 CB-027 float 200 closed EXCESS 250.75 (+50.75) all deposited. Reopen of a past day -> 422 "Only the current business date can be reopened".

T1 snapshot 18:28 (API): bookings 2, meal orders 7 (5 paid, 2 cancelled), collections 6,624 = room 4,600 (WBK-107 cash) + food 2,024; Finance summary ALL 0 and ledger 0 rows (desk cash is NOT in Finance; no commission rows for meal cash). Operations: total 27,001.50 (approved+paid), paid 14,602.50, due 12,399, awaiting 2,500. Reports Daily Sales: expenses 30,351.50 (= ALL 12 expenses incl. pending 2,500 and rejected 850), net cash -23,727.50, outstanding 16,858.25 (bookings due 16,450 -> +408.25 unexplained yet). Expense report net profit -7,277.50, margin -31.54%. Payment report: advance 100, full 176, other collections 6,348 (room cash 4,600 sits in "other"). Occupancy total_rooms 6, occupied 1, available 2.
Cashbox UI 18:29: drawer 12,583.07; cards "Opening float 6,000.00" + "Cash in (includes float) 22,669.56" + "Cash out 10,086.49" (22,669.56 - 10,086.49 = 12,583.07 OK; float is inside cash in). Opening float changed from 0 to 6,000 at 18:27 because of the carry-over from the 2026-02-01 close. Closed days tab lists 2026-02-03 Over +50.75, 2026-02-02 Short -100, 2026-02-01 Matched, 2026-01-28 Over +35,610 (owner). Today's first close (shortage -87.07) is NOT in the list after reopen. Movements tab now has a business-day date picker (old D-CASH-P1-02 fixed). Breadcrumb still "Dashboard > Movements"; dates still US format 11/28/2026.
(Session paused here by usage limit ~18:30; resumed about 2 hours later.)

RESUMED 20:18. T2 snapshot 20:18 (API): bookings paid 7,600 (WBK-107 4,600 + WBK-108 3,000), meals paid 2,024, reports collections 9,624 = cashbox room 7,600 + food 2,024 (MATCH). Drawer 12,583.07 = 9,624 guest cash + 6,000 carry + 5,000 + 1,234.56 + 800 + 11 - expenses cash 8,825.50 - 700 - 450 - 99.99 - 11 (MATCH to the paisa). Finance all 0, ledger 0. Reports expenses 30,351.50 vs paid 14,602.50 vs cash paid 8,825.50. Outstanding 14,111.25 vs booking due 13,450 + FO-088 253 = 13,703 -> +408.25 = the two CANCELLED food orders OFO-017 (109.25) + OFO-018 (299.00).
20:24–20:33 notes:
- Payments page: Total Revenue 21,050 · collected 7,600 · due 13,450 · avg 3,800 (no decimals now). Rows still one per booking; meals/services not on this page. To collect dates "2026-11-27 to 2026-11-29" for stays 28–30 Nov (UTC, one day early) STILL. CSV 395 bytes, no BOM, one row per booking. Refunds text "BinGi reviews and processes each request" STILL.
- NEW: opening Payments or Finance with ?tab=… in the URL (sidebar/deep link, e.g. /payments?tab=refunds, /finance?tab=settlements) locks the tab bar: clicking other tabs does nothing until the page is opened without the parameter.
- A renderer freeze (45 s, extension unreachable ~1 min) happened right after clicking Print on Payments; a second Print click later did not freeze. Not cleanly reproduced.
- Finance: Overview all 0.00; Payouts "No valid bank or mobile wallet account configured"; Statement all 0; Refunds empty; Subscription invoices tab completely blank (no empty text) while Billing lists SIN-2026-000013/14. Commissions tab: Gross 17,987.38, commission 0.00 (0%), but shows "Hotel payable Tk. 17,987.38" = every desk cash payment (12 snapshots) while Overview Hotel payable = 0.00.
- Billing: BinGi Ultra · Active · Monthly billing · Next bill 28 Aug 2027 · Renews 28 Aug 2027 (API current_period_end 2027-05-28, next_billing_date 2027-08-28) · Rooms billed "17 · 5 in use" · fees "4% · 0.5% · 0%" (no labels) · Bills: SIN-2026-000014 Cancelled ৳11,425, SIN-2026-000013 Cancelled ৳11,425.
- Dashboard: Room revenue today BDT 19,900 (= booked totals 9,550 + 10,350), Occupancy 25% 1 of 4 rooms.
- Reports Master Sales (today, 20:26): Room collections 14,950 · Food 3,037.38 · Total 17,987.38 · Completed Expenses 5,401.50 (only fully-paid; real paid 14,602.50) · Net Sales 12,585.88 · Cashbox In 68,342.94 · Out 10,196.49 · net 58,146.45 (today's box in was 31,032.94: the report adds the 2026-02-01/02/03 test boxes opened today 36,110 + 1,000 + 200, i.e. counts by posting time and counts opening floats / carry-over as income).
- Excel daily_sales-report.xlsx 8,032 B: "BINGI HOTEL MANAGEMENT / Daily Sales Summary / Hotel Noorjahan / Date Range 2026-11-28 to 2026-11-28 / Generated At 28 Nov 2026, 08:26 PM / Generated By Kawsar Alam"; money cells are text "BDT 25,337.38" (2 numeric cells in the whole sheet).
- 20:26 agent C sold services for cash: OSO-TGHFFVLZZR 405 + OSO-YX4PPOSKHA 2,400 = 2,805. Reports: collections 20,792.38, payment methods table shows TWO "Cash" rows (12 tx 17,987.38 and 2 tx 2,805.00). Cashbox current_balance 23,751.45 but the movement log has 33 rows, in 31,032.94 - out 10,086.49 = 20,946.45: the 2,805 service cash is in the balance and has NO movement row.
