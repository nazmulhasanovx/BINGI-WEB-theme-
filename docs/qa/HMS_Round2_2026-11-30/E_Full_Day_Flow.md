# E. Full hotel day flow: setup + test, 30 Nov 2026

Property: Bingi By (HTL-000053), https://hms.bingi.app, owner NAZMUL. Tested 12:50–13:10 Dhaka time in my own tab, which is now closed.

## Summary
- **Set up:** walk-in WBK-53-2026-0003 on RB309 for tonight (30 Nov to 1 Dec), 2 adults, pay later. Room service FO-53-2026-0003 (৳260) charged to the room. Service OSO-2026-000005 (2× Shirt wash, ৳160) charged to the booking. Cash payment TXN-2026-000124 (৳12,920). Checked in, checked out, invoice INV-53-2026-0003 issued, room cleaned.
- **Works:** the whole day runs end to end.
  - The folio adds up (12,500 + 260 + 160 = ৳12,920). Cash reaches the Cashbox (drawer ৳1,750 to ৳14,670) and the Payments page.
  - The room service charge settles through the folio.
  - Checkout makes the room dirty and opens a cleaning task. After cleaning, the counts go back to the morning baseline.
  - Check-in without an ID works through an owner override, and the reason is logged.
  - The round 1 "dates one day early" bug was not seen on any screen I opened.
- **Worst problems:**
  - The invoice stays "Invoice (Draft) · NOT ISSUED" after checkout and full payment. Issuing it takes 3 buttons on 3 different panels.
  - Reports "Today" counts room sales by booking creation date. Today's ৳37,500 room sales include a 20 Dec stay.
  - Checkout is blocked until the laundry order is marked done, which can only be done in another module.
- **Counts:** P0 0 · P1 2 · P2 17

## Setup done
| Item | ID / name | Notes |
|---|---|---|
| Walk-in booking | **WBK-53-2026-0003**, room MAIN-B3-RB309 (Standard Double), 30 Nov → 1 Dec, 2 adults, Pay later | Guest profile **"QA 30Nov Guest"** (GST-53-000002), phone +12025550130. The name "QA 30Nov Walkin" could not be used: the phone already belonged to "QA 30Nov Guest" and the form offers only "Use" (see bug 5). |
| Check-in | owner override, reason "QA 30Nov test - no ID upload in QA" | API `guest_info.id_check_override` saved with `by_name:"NAZMUL"` |
| Room service | **FO-53-2026-0003**: 1× QA 30Nov Mineral Water ৳40 + 1× QA 30Nov Vegetable Soup ৳220 = ৳260 | `billing_type:"room_bill"`, `settlement_source:"booking_folio"` |
| Service order | **OSO-2026-000005**: 2× QA 30Nov Shirt wash ৳80 = ৳160, note "QA 30Nov Laundry", Charge to booking | There is no service called "QA 30Nov Laundry". I used Shirt wash and put that name in the order note. |
| Payment | **TXN-2026-000124**, Cash ৳12,920, note "QA 30Nov cash test" | Recorded in HMS only. No gateway. |
| Invoice | **INV-53-2026-0003**, issued 30 Nov 2026, 1:03 PM | |
| Housekeeping | RB309 check-out cleaning task, 8/8 checklist, inspection approved | |

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 0 | Baseline before the test | — | Dashboard: "1 Arriving today · Occupancy 1 of 10 · 9 Available rooms · ৳12,580 Room revenue tonight". Cashbox drawer ৳1,750 | info | Page text |
| 1a | Walk-in form | Free Standard Double rooms, US phone | 9 rooms offered (RB305 is taken). The phone field is a search box with placeholder "01XXXXXXXXX" and **no country-code picker**. Typing "+12025550130" was accepted. Nationality defaults to "Bangladesh". | PASS / P2 | Screenshot |
| 1b | Save walk-in | Booking created, unpaid | "QA 30Nov Guest already has this phone number. Link this booking to that guest, or create a new guest profile." There is no "create new" control; I had to press Use. Then "Save & check in" made **WBK-53-2026-0003**: badges "Walk-in · Confirmed · Due", Total ৳12,500, Paid ৳0, Balance ৳12,500. | PASS / P2 | API `bookings`: `status:"CONFIRMED"`→`CHECKED_IN`, `payment_status:"Unpaid"`, `total_amount:"12500.00"` |
| 1c | Booking Details dates (round 1: one day early) | 30 Nov → 1 Dec | Header "Mon, 30 Nov 2026 → Tue, 1 Dec 2026". Stay card "30 Nov 2026 → 1 Dec 2026". Stay & room "Check-in Mon, 30 Nov 2026 · from 12:00 / Check-out Tue, 1 Dec 2026 · by 12:00". List "Mon 30 Nov 2026 – Tue 1 Dec 2026". Invoice "Check-In 30 Nov 2026". No "29 Nov" or "2026-11-29" anywhere on the bookings page. API stores `check_in:"2026-11-29T18:00:00Z"` (= 30 Nov 00:00 Dhaka). | **NOT REPRODUCED** (denied on these screens) | Page text; regex check for "29 Nov / 2026-11-29" = false |
| 2a | Check-in, skipping the ID | Possible without an upload | The checklist shows "Primary guest ID · Needed". "Check in without ID (owner override)" with a Reason box enables Check in. Badge changes to "In house". | PASS | API `status:"CHECKED_IN"`, `actual_arrival:"2026-11-30T12:53:17+06:00"` |
| 2b | Room status after check-in | RB309 occupied | Unit numbers: "RB309 · Booked Tonight · Guest in room". | PASS | `accommodations/tonight`: `{"available":8,"booked":2}`, RB309 unit `state:"booked", housekeeping:"occupied"` |
| 2c | Dashboard "in-house" | In-house count 1 | **The Dashboard has no in-house tile.** It shows "1 Arriving today" (NAZMUL, not checked in), "Occupancy 2 of 10 · 8 Available · ৳25,080 Room revenue tonight · 2 stays tonight". 25,080 = 12,500 + 12,580, and the 12,580 includes an ৳80 service. | PARTLY (P2) | Page text |
| 2d | Accommodation "booked tonight" | 2 | "8 Available tonight · 2 Booked tonight" | PASS | Page text |
| 2e | Housekeeping | Agrees | "Pending 0 · Ready rooms 9". This counts RB305 (reserved for an arriving guest) as ready, while Accommodation says 8 available. | PASS (labels differ, P2) | Page text |
| 3a | POS › Room Service › room picker | Only in-house rooms | Only "Room MAIN-B3-RB309 · QA 30Nov Guest · WBK-53-2026-0003". The guest fills in by itself. "Room service goes on the guest room bill." | PASS | Screenshot |
| 3b | Order Water ৳40 + Soup ৳220 | Total ৳260 | "Subtotal ৳260 · Total ৳260" → "Order sent for approval." → **FO-53-2026-0003** | PASS | API `subtotal:260, vat_amount:0, service_charge_amount:0, grand_total:260` |
| 3c | Approve → Kitchen → Ready → Handover | Served | Approve → "sent to the kitchen" → Start preparing → Mark as ready → View handover → Confirm handover. Status `delivered`, `payment_method:"room_charge"`, `payment_status:"unpaid"` until the folio payment. That is 6 clicks for an owner's own POS order. | PASS / UX P2 | API order |
| 3d | Stock | Only items with recipes change | Water and Soup have no recipe. Inventory has only "QA 30Nov Lemon -1.000" (still negative from round 1). No stock change. | N/A (no recipe linked) | `/api/inventory` |
| 4 | Service order Shirt wash ×2, Charge to booking | ৳160 on the folio | "Order Total ৳160 · Charge to booking · WBK-53-2026-0003" → "Service charged to booking." → **OSO-2026-000005** "On booking ৳160". Services header "Charged to bookings ৳240" (80 NAZMUL + 160). | PASS | Orders tab text |
| 5 | Folio | Room + F&B + laundry reconcile | Charges: Accommodation 1 night ৳12,500 + Mineral Water ৳40 + Vegetable Soup ৳220 + 2× Shirt wash ৳160 = **Subtotal ৳12,920 · Total (tax inclusive) ৳12,920**, Paid ৳0, Balance ৳12,920. **12,500 + 40 + 220 + 160 = 12,920 ✓.** VAT and service charge are ৳0 and there is no VAT/SC line; the property has no tax set. | PASS | API booking `total_amount:"12920.00"`, `pricing.tax_amount:0, sc_amount:0`; `settings` `tax_rate:null, taxable:false` |
| 6a | Take payment, Cash, full due | Paid in full | The panel has Amount 12920.00, Full/Half buttons and one method, "Cash · Goes into the open Cashbox". After saving: "In house · Paid", Paid ৳12,920, Balance ৳0. Row: "QA 30Nov cash test · Cash · 30 Nov 2026, 12:59 PM · NAZMUL · TXN-2026-000124 · ৳12,920". | PASS | API `payment_status:"Fully Paid", amount_paid:"12920.00"` |
| 6b | Cashbox | +12,920 | "30 Nov 2026, 12:59 PM · Cash received · Room Payment · WBK-53-2026-0003 · +৳12,920 · ৳14,670". Drawer **৳1,750 + ৳12,920 = ৳14,670 ✓**. "Where cash came from: Room Payment ৳12,920" covers F&B and laundry too (P2). | PASS | Cashbox text |
| 6c | Payments page | Row present | The row is there as "Room · WBK-53-2026-0003 · TXN-2026-000124 · Cash · ৳12,920". Total collected ৳14,170 = 12,920 + 540 + 630 + 80 ✓. "By method: Cash ৳14,090 · cash ৳80" shows the same method twice (P2). | PASS / P2 | Page text |
| 6d | Finance | Cash not in the online balance | Every figure is ৳0. "Cash, card and your own bKash/bank payments stay with you and are not part of this balance." Walk-in fee 0%. | PASS | Page text |
| 6e | Restaurant settled by the folio | Order paid | FO-53-2026-0003 → `payment_status:"paid"`, `paid_amount:260`, `settlement_source:"booking_folio"`. Restaurant "Collected ৳1,430 · Not paid yet ৳0". | PASS | API order |
| 7a | Check out | Allowed when balance is ৳0 | The "Check out early" panel opens (booked check-out is 1 Dec). Check out stays disabled: "Finish or cancel 1 open meal / service order before check-out. Review orders". Review orders goes to Meals & services, where the laundry shows "Needs Time" with only "Set time". I had to go to Services › Today › Start → Done. | PASS (guard works) / UX P2 | Screenshot |
| 7b | Check out, "Charge the remaining nights" | Checked out | The modal says "Check-out moves from 1 Dec 2026 to today. All 1 night stay charged: total ৳12,920." After confirming: "Checked out · Paid". But the API still has `check_out:"2026-11-30T18:00:00Z"` (1 Dec), the header still says "30 Nov → 1 Dec · 1 night", and the Stay card has no checked-out time. Only `guest_info.actual_departure:"2026-11-30T13:01:18+06:00"` was saved. | PASS / P2 (wording vs data) | API booking |
| 7c | Invoice view | Issued invoice | Bill › Invoice opens /bookings/WBK-53-2026-0003/invoice as an embedded PDF. **No print dialog** opened. The header says "**Invoice (Draft)** · Invoice No. NOT ISSUED · Issued: Not issued yet", although the booking is checked out and fully paid and the API already has `invoice_id:"INV-53-2026-0003"`. | **FAIL (P1)** | PDF zoom |
| 7d | Issue invoice | 1 action | Documents & messages › "Issue invoice" → a documents drawer with "Issue" → a third panel with "Issue invoice" → "Invoice issued and saved." That is 3 buttons on 3 panels. The panel behind still said "Not issued yet". | PASS / UX P2 | Screenshots |
| 7e | Invoice content | All lines, one format | "Invoice No. INV-53-2026-0003 · Issued 30 Nov 2026 · Booking reference WBK-53-2026-0003". Lines: Standard Double "Tk. 12,500.00", Mineral Water "Tk. 40.00", Vegetable Soup "Tk. 220.00", Shirt wash Qty 2 "Tk. 160.00". Totals "Net accommodation base 12,500.00 · Total 12,920.00 · Paid 12,920.00 · Balance due BDT 0.00". Payment "30 Nov 2026 · Cash · TXN-2026-000124 12,920.00 · Fully Paid". **All lines are present and the arithmetic is right.** Problems: 3 money styles (Tk. / bare / BDT); "Check-Out 01 Dec 2026" although the guest left on 30 Nov; the room line says "before tax/service charges" while the note says "Room rates include VAT and service charges"; page 2 of 2 is blank. | PARTLY (P2) | PDF zoom |
| 8a | After checkout: dirty + task | Needs cleaning, task created | Housekeeping "Pending 1 · Room RB309 · Check-out cleaning · Pending · Due 1:31 PM · 0/8". | PASS | `accommodations/tonight`: RB309 `state:"available", housekeeping:"dirty"`, summary `{"available":9,"booked":1}` |
| 8b | Clean the room | Room clean | Start cleaning → 8/8 → Submit for inspection → Approve inspection. Then "Ready rooms 10", no tasks. | PASS | API: all units clean except RB305 booked |
| 8c | Dashboard back to normal | Same as baseline | "1 Arriving today · 10% · 1 of 10 · 9 Available · ৳12,580 Room revenue tonight". Accommodation "9 Available · 1 Booked". The same as the baseline. The night I charged (৳12,500) no longer shows on the Dashboard. | PASS / P2 | Page text |
| 9 | Close day (inspect only) | Pre-close checks | Cashbox › Close day opens "Close 30 Nov 2026 · Expected ৳14,670". "Before closing" shows Unpaid arrivals or departures 0, Pending refunds 0, Open food orders 0, Open maintenance 0. It asks for a count, a variance reason and a bank deposit. "After closing, this day's entries are locked." **I pressed Cancel and the drawer is still open.** "Unpaid arrivals 0" is wrong: NAZMUL arrives today with ৳12,580 due, and a ৳1,500 Collect later service is still open. No separate night audit or shift close exists. | PARTLY (P2) | Panel text |
| 10a | Reports › Today | Today's revenue matches | "Gross Sales BDT 40,750 · Room 37,500 · Food 1,430 · Service 1,820 · Collections 14,170 · Net Cash 14,170 · Outstanding Due 26,580". My stay is inside: room 12,500, F&B 260 (in 1,430), laundry 160 (in 1,820). **Collections 14,170 = Cashbox cash in 14,670 − float 500 ✓**, and it includes my 12,920. But Room Sales 37,500 = 3 × 12,500, and one of those is WBK-53-2026-0002 for **20–21 Dec**. The report counts by booking date, not stay date. | **FAIL (P1)** | Reports text |
| 10b | Payments page vs Reports | Same outstanding | Payments "Balance due ৳25,080 (open bookings)" vs Reports "Outstanding Due ৳26,580". The gap is the ৳1,500 Collect later service. Neither label explains this. | P2 | Both pages |

## R3 items retest
| R3 / round 1 item | Before | Now | Evidence |
|---|---|---|---|
| R3 #8 (#5) restaurant → room bill | NOT TESTED (no one in-house) | **FIXED.** POS Room Service lists only the in-house room. ৳260 posted to the WBK-53-2026-0003 folio and was settled by the folio payment (`settlement_source:"booking_folio"`, order paid). | Tests 3a, 3b, 5, 6e |
| R3 #9 (#6) cash → Cashbox | FIXED (service + restaurant) | **FIXED** for the booking payment too: +৳12,920, drawer ৳14,670 | Test 6b |
| R3 #2 cleaning room shown "Full" | FIXED | **FIXED** (checked by API only): after checkout RB309 is `available / dirty`, not booked. I did not open New booking while it was dirty. | Test 8a |
| R3 #24 / #44 check-in without ID check | NOT TESTED | **FIXED (by design).** An ID is needed. The owner override needs a reason, and the reason is saved (`id_check_override`). The "Guest details checked · …and ID have been reviewed" tick must still be ticked when no ID exists (P2 wording). | Test 2a |
| R3 #14 one date format | PARTLY | **PARTLY.** Screens use "30 Nov 2026". The invoice uses "01 Dec 2026" (leading zero). Reports use "2026-11-30 to 2026-11-30" and "Nov 30". The service order booking search uses "2026-11-30 to 2026-12-01". | Tests 4, 7e, 10a |
| R3 #15 one money format | PARTLY | **PARTLY / NOT FIXED** on the invoice: "Tk. 12,500.00", "12,920.00", "BDT 0.00" in one document. Screens use ৳. Reports use "BDT 40,750.00". | Test 7e |
| R3 #16 one number format | NOT FIXED | **NOT FIXED.** WBK-53-2026-0003, FO-53-2026-0003 and INV-53-2026-0003 vs OSO-2026-000005 and TXN-2026-000124 | Tests 4, 6a |
| R3 #73 recipe stock below zero | NOT FIXED | **NOT TESTED:** the ordered items have no recipe. Lemon is still -1.000. | Test 3d |
| R3 #84 take payment opens refund | risk | **Seen:** after payment, "Request refund" is enabled on the booking. A completed, paid service order still offers "Cancel this order". | Bill tab; OSO-2026-000005 details |
| Round 1 P1: Booking Details dates one day early | FAIL | **NOT REPRODUCED.** Every bookings screen and the invoice show 30 Nov → 1 Dec. The API still stores UTC midnight-minus-6h (`2026-11-29T18:00Z`). If round 1's screen was a different view, it was not reachable from this flow. | Test 1c |
| Round 1 A10: booking `room_ids` empty | FAIL | **NOT FIXED.** API `room_ids:[]`, `room_id:null` for WBK-53-2026-0003. The Dashboard arrivals Room column is still "—" for NAZMUL. | API booking |

## Bugs
1. **P1: The invoice stays "Draft · NOT ISSUED" after checkout and full payment.**
   - Steps: check out the paid booking WBK-53-2026-0003, then open Bill › Invoice.
   - Evidence: the PDF header says "Invoice (Draft) · Invoice No. NOT ISSUED · Issued Not issued yet", while the API already has `invoice_id:"INV-53-2026-0003"`. A receptionist will print or hand over a Draft.
   - Fix: issue the invoice automatically on checkout, or when the balance reaches ৳0. At minimum, put one "Issue invoice" button on the invoice page.
2. **P1: Reports "Today" counts room sales by booking creation date, not stay date.**
   - Steps: Reports › Today.
   - Evidence: "Room Sales BDT 37,500" = WBK-…0001 (30 Nov) + WBK-…0002 (**20–21 Dec**) + WBK-…0003 (30 Nov). "Today's Booked Revenue BDT 40,750". Today's revenue is overstated by ৳12,500.
   - Fix: report room revenue per night of stay (business date), or label the figure as "bookings made today".
3. **P2: Checkout is blocked by an open service order, and the booking page cannot finish it.**
   - Evidence: "Finish or cancel 1 open meal / service order before check-out. Review orders" → the Meals & services tab offers only "Set time" for the laundry. I had to go to Services › Today › Start → Done.
   - The same order is labelled "New request", "scheduled · Time needs confirmation", "Needs Time", "Immediate" and finally "Completed".
   - Fix: add "Mark done / Cancel" on the booking's Meals & services row and in the checkout warning. Use one status word.
4. **P2: Issuing the invoice takes 3 panels, and the old panel goes stale.**
   - Evidence: "Issue invoice" → drawer "Issue" → panel "Issue invoice". The Documents card still said "Not issued yet" afterwards.
   - Fix: one confirm step, then refresh the card.
5. **P2: Walk-in with a known phone forces you onto the old profile.**
   - Evidence: "…Link this booking to that guest, or create a new guest profile." has no create control. Pressing "Use" replaced the typed name "QA 30Nov Walkin" with "QA 30Nov Guest".
   - Fix: add a "New profile with this phone" button, or explain that a phone can belong to one profile only.
6. **P2: The walk-in phone field has no country code.**
   - Evidence: placeholder "01XXXXXXXXX", no country picker, and Nationality is prefilled "Bangladesh" for a +1 number.
   - Fix: add a country-code select with BD as the default.
7. **P2: The Dashboard has no in-house or departures count, and room revenue is mixed.**
   - Evidence: with my guest in-house, the Dashboard showed only "1 Arriving today" (another guest). "Room revenue tonight ৳25,080" includes an ৳80 laundry on the NAZMUL booking. After the early checkout, my charged night (৳12,500) disappears from it.
   - Fix: add In-house and Departures tiles, and count room charges only.
8. **P2: The early checkout text and the data do not match.**
   - Evidence: the modal says "Check-out moves from 1 Dec 2026 to today". The API `check_out` stays 1 Dec, the header still reads "30 Nov → 1 Dec · 1 night", and the invoice says "Check-Out 01 Dec 2026". Only `actual_departure` changes. The Stay card shows no checked-out time.
   - Fix: show the actual departure on the header, the Stay card and the invoice, or change the wording.
9. **P2: VAT/service wording contradicts itself.**
   - Evidence: the invoice room line says "before tax/service charges", but the pricing note says "Room rates include VAT and service charges". Accommodation says "৳12,500 with service + VAT", while settings have `tax_rate:null, taxable:false` and no VAT line anywhere.
   - Fix: when no tax is set, say "No VAT/service charge applied". When tax is set, show the VAT line.
10. **P2: The invoice money and date formats are mixed, and the PDF has a blank page.**
    - Evidence: "Tk. 12,500.00", "12,920.00", "BDT 0.00", "01 Dec 2026". Page 2 of 2 is empty.
    - Fix: use the shared ৳ formatter and the "1 Dec 2026" style, and remove the trailing page break.
11. **P2: Number formats are not unified (R3 #16).**
    - Evidence: OSO-2026-000005 and TXN-2026-000124 next to WBK-53-2026-0003, FO-53-2026-0003 and INV-53-2026-0003.
    - Fix: put the hotel number in every prefix.
12. **P2: A folio payment is booked as "Room Payment" for its full amount.**
    - Evidence: Cashbox shows "Room Payment ৳12,920" and Payments shows "Room · ৳12,920", although ৳260 is F&B and ৳160 is laundry. Department cash totals are wrong in those two pages (Reports sales are split correctly).
    - Fix: split the folio payment by charge source, or label it "Booking folio".
13. **P2: The Payments page lists the same payment method twice.**
    - Evidence: "By method: Cash ৳14,090 · cash ৳80".
    - Fix: normalise the method code.
14. **P2: Two different "due" figures.**
    - Evidence: Payments "Balance due ৳25,080 (open bookings)" vs Reports "Outstanding Due ৳26,580". The gap is the ৳1,500 Collect later service.
    - Fix: use the same definition, or name both parts.
15. **P2: The Close day pre-check misses money that is due.**
    - Evidence: "Unpaid arrivals or departures 0" while NAZMUL (arriving today) has ৳12,580 due and OSO-2026-000004 has ৳1,500 to collect.
    - Fix: include today's unpaid arrivals and Collect later sales.
16. **P2: A completed, paid service order can still be cancelled after checkout.**
    - Evidence: the OSO-2026-000005 details show "Completed · On the booking bill, paid at checkout · **Cancel this order**".
    - Fix: hide Cancel once the order is paid or the booking is closed, or route it through a refund.
17. **P2: Smaller receptionist UX problems.**
    - "Ready rooms" in Housekeeping (9, then 10) counts a room reserved for an arriving guest, while Accommodation shows "Available" (8, then 9). Neither label says what it counts.
    - The owner's own POS order still needs Send for approval → Approve → Start → Ready → View handover → Confirm, which is 6 clicks for water and soup.
    - Check-in requires ticking "Guest details and ID have been reviewed" even under the "without ID" override.
    - `meals?tab=approvals` opens Overview.
    - Fix: label what each count means, add a "Serve now" shortcut for staff POS, change the override wording, and honour the tab URL.

## QA data to clean later
WBK-53-2026-0003 (checked out, paid ৳12,920), FO-53-2026-0003, OSO-2026-000005, TXN-2026-000124, INV-53-2026-0003 (issued), Cashbox movement +৳12,920 (the drawer is still open and now expects ৳14,670), RB309 cleaning task (approved). Guest profile GST-53-000002 "QA 30Nov Guest" now shows 2 stays.
