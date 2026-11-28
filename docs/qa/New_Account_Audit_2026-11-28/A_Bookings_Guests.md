# A Bookings, Guests, Payments (booking side) — module audit 28 Nov 2026 (new account)

Site hms.bingi.app (testing). Property **Hotel Noorjahan** (BinGi Ultra · active), owner login Kawsar Alam. Business date Sat 28 Nov 2026. Two sessions: 18:19–18:30 and 20:18–20:45 Asia/Dhaka. Width 1568 px in session 1; in session 2 the shared Chrome window was 500 px wide (another agent resized it), so session 2 also covers the narrow layout.
Units at start: Deluxe Room 101201 (৳3,500, 2 guests), Family Room 101301 (৳4,000, 4), Single Room 101308 (৳2,000, 2), Standard Double 101304 (৳5,000, 4). Tax 5% + service 10% (4,000 → 4,600; 5,000 → 5,750; 2,000 → 2,300).
Evidence = on-screen text + read-only API (`api.bingi.app/api/...`). All bookings were made through the UI.

## Summary
- Works: Walk-in (today, 1 unit, cash) end to end; money maths is right in every case tested (5 bookings, 5 cash payments, 1 charge, 1 discount, 1 extend, 1 date move, 1 cancel); check-out is blocked while a balance is due; overpay is blocked; invoice PDF numbers equal the screen; overlap, back-to-back, past date, 0 guests and over-capacity rules are right; Room board now shows in-house rooms correctly; duplicate phone is blocked in guest edit.
- Worst: (1) **New booking page crashes** the moment a unit is picked (5/5 tries, also from Calendar) — no future, multi-room, meal, discount or source booking can be made; only Walk-in works. (2) **A room that needs cleaning is unsellable on every date** (tonight and next week), and three screens give three different answers for it. (3) Cancelled booking money is inconsistent in 5 places and the fee still due cannot be collected. (4) A discounted stay cannot change dates and the drawer gets stuck. (5) Payments "To collect" shows stay dates one day early; Payments revenue counts the cancelled booking in full.
- First-use problems on a new account: only "Cash" as method (no bKash / bank, no hint where to add), booking and guest numbers continue from another property (first booking = WBK-2026-000107, first guest of mine GST-00000106), 3 of 4 rooms started dirty so only 1 room could be sold.
- Counts: **P0 × 2 | P1 × 19 | P2 × 17** (Bookings 2/14/12, Payments 0/3/2, Guests 0/2/3).
- Could not be done: multi-room booking, discount at creation, bKash / bank payment, future booking from New booking (see "Not tested").

## Bookings

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| List empty state (new account) | OK | "No bookings yet · New booking"; KPIs 0; "Booking status, payment and room cleaning are kept separate. Housekeeping · Payments" |
| List KPIs (20:36) | PARTLY | "All bookings 5 · Arrivals today 2 · In house today 2 · 1 room free tonight · Outstanding BDT 13,050 (2 bookings)". Outstanding = 6,900 + 6,150 OK. Arrivals 2 is wrong (see logic) |
| List tabs | PARTLY | All (5) · Arrivals (2) · In House (2) · Departures (0) · Payment Due (2). Arrivals wrong |
| List rows | PARTLY | Cancelled WBK-109 row shows "Cancelled · Paid" (paid 2,000 of 5,750, fee due 3,000). Desktop rows show money without currency ("11,500 3,000 8,500") |
| Status / source filters | OK / P2 | Status: Confirmed, Pending, In house, Checked out, Cancelled. Sources list Hotel Website, BinGi Marketplace, Booking.com, Agoda, Airbnb, Agent / Corporate on a property with none connected |
| New booking — step 1 | **BUG P0** | Pick dates → unit list OK ("Family Room · 1 free · MAIN-F3-101301") → tap the unit → white page "This page couldn't load · Reload / Back". Console: `ReferenceError: Cannot access 'sh' before initialization` (`bookings/new/page-92fbbe44f7e01dae.js`). 5/5: 18:19 ×2, 18:26, 18:27 (from Calendar), 20:20 |
| New booking — first load text | P2 | Tonight: heading "WHOLE UNITS · COTTAGE, VILLA, APARTMENT" and "Price comes from the stay calendar"; after a date change: "ROOMS & UNITS" and "From ৳3,500 a night · stay calendar applies" |
| Walk-in page | OK | Unit chips, nights, adults / children, phone lookup, ID type, Pay later / Full now / Part now, "Save & check in". Total ৳4,600 "Price for these nights, VAT and service included" |
| Walk-in validation | OK / P2 | Empty: "Enter the guest name." / "Enter the guest phone number." inline. 4 adults + 1 child in Family Room (up to 4): "The selected units cannot accommodate this party." and Total "৳0" |
| Walk-in phone lookup | OK / P1 | Typing 01711000102 shows "QAN-A Karim Paylater · 01711000102 · 1 stays · Use". Typing another name instead and saving links silently (see Guests) |
| Booking page (7 tabs) | OK | Overview, Stay & room, Guest, Meals & services, Bill & payments, Documents & messages, Activity. Strip Total / Paid / Balance right in all 5 bookings |
| Check-in | OK / P1 | Panel: "All units assigned, clean and ready — Ready", "ID document — Not on file — Review", tick "Guest details checked" → Check in. Works with no ID (107, 108, 110) |
| Add charge | OK | 107: Minibar 350 → preview "4,600 + 350 = 4,950, New balance due BDT 350" → applied, "Partly paid". Two steps (Review adjustment → tick → Apply adjustment). Description * placeholder "Late checkout requested" for a Minibar |
| Discount | OK | 108: fixed 1,150, reason pre-filled "Guest negotiated rate"; preview "New base 9,000 · New tax 450 · New service charge 900 · New total 10,350 · New balance due 7,350"; applied; bill line "Discount −BDT 1,150" |
| Extend | OK | 107: 28→29 to 28→30 Nov: "Accommodation base 4,000.00 → 8,000.00, Tax 200.00 → 400.00, Service charge 400.00 → 800.00, total 4,600.00 → 9,200.00"; applied → Total 9,550 / Balance 4,950 |
| Shorten / change dates after a discount | **BUG P1** | 108: "This stay has a direct folio discount. Review direct discount removal in Charges & Folio before changing dates." Fields go disabled; X, Cancel and Esc do not close the drawer; leaving raises the browser "Leave site?" dialog |
| Move dates of a Confirmed booking | OK | 111: 28–30 Nov → 3–6 Dec: "4,600.00 → 6,900.00, Difference 2,300.00, New balance due 6,900.00"; applied. Past dates: "A confirmed stay cannot be moved into the past." Check-out before check-in: browser tooltip "Value must be 28/11/2026 or later." |
| Take payment | OK / P1 | Amount, chips "Full · BDT 11,500 / Half · BDT 5,750", Method only "Cash" ("Goes into the open Cashbox."), Cash received, Change to return. 3,000 with 5,000 received → "Change to return BDT 2,000". Empty cash received (grey "3000.00") → "Cash received must be at least the amount." Amount 9,000 on balance 7,350 → "Enter an amount up to BDT 7,350." |
| Check-out with balance | OK | 108: "BDT 7,350 is still due. Collect it to check out." + "Collect BDT 7,350"; Check out button disabled |
| Early check-out | P1 | 108 left on 28 Nov (stay to 30 Nov): full 2 nights charged, no price question, header stays "28 Nov → 30 Nov · 2 nights" after check-out |
| Check-out after payment | OK | "Checked out · Paid"; room goes dirty and a cleaning task is opened (auto-assigned to Jhony Depp) |
| Cancel with advance | PARTLY | 109 (paid 2,000 of 5,750): Request approval → same owner "Approve request" → "Cancel booking". "Cancellation fee BDT 5,000 · Fee still to collect BDT 3,000 · From the policy saved when this booking was made." Room is free and clean again at once (API). Money display: see logic |
| No-show | NOT RUN | The "No-show" tab is offered at 20:29 on the arrival day for 109; not executed |
| Documents | OK / P1 | Booking confirmation, Registration card, Stay agreement, Invoice ("Not issued yet · issue it to print or send"), Receipt ৳7,350 (Cash · 28 Nov 2026, 8:24 PM), Receipt ৳3,000 (6:28 PM); links Contract letter · Confirmation letter · Invoice page |
| Invoice page (108) | OK numbers / P1 text | PDF "Invoice INV-2026-000216", Issued 28 Nov 2026: base 10,000.00, discount −1,000.00, net 9,000.00, VAT 450.00, service 900.00, Total 10,350.00, Paid 10,350.00, Balance due BDT 0.00 = screen. Wrong: "Source: Online" (walk-in); has a number and "Issued" date while the booking says not issued; one "Transaction ID TXN-2026-000111" for two payments; Check-Out 30 Nov |
| Calendar | PARTLY | Grouped by category, "Free" row per day, bars, legend (In house 2, Booked 1, Arriving today 0, Payment due, Needs cleaning). Free cell → bar "1 unit · 3 Dec → 4 Dec · 1 night · ৳5,000 before VAT & service · Book unit …" → crashing New booking page. Deluxe Room (dirty) is "Full" on all 14 days |
| Room board | PARTLY | "All rooms 5 · Free 3 · In house 2"; 101301 "In house · QAN-A Rahim Walkin · Until 30 Nov · BDT 6,150 due"; 101304 "In house · QAN-A Farid Inhouse · Until 29 Nov · Paid"; 101308 "Free · Ready to sell · Next: 3 Dec". Dirty 101201 "Free · Ready to sell". Free room tap → Walk-in page with the unit preselected (OK) |
| Narrow width (500 px) | BUG P1 | Booking header "⋯" menu opens at x = −144…70 px (off screen): Change dates / Move unit / Cancel booking cannot be tapped. Pending Activity widget covers the Calendar legend |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Price 1 night Family Room | 4,000 + 5% + 10% = 4,600 | UI ৳4,600; API pricing_snapshot room_subtotal 4000, tax_amount 200, service_charge_amount 400, grand_total 4600 | OK |
| Price 2 nights Standard Double | 5,000 × 2 × 1.15 = 11,500 | ৳11,500 | OK |
| Charge | 4,600 + 350 | 4,950, balance 350, "Partly paid" | OK (no VAT / service on the charge) |
| Extend +1 night (107) | 9,200 + 350 = 9,550; balance 4,950 | 9,550 / 4,600 / 4,950 | OK |
| Discount 1,150 (108) | 11,500 − 1,150 = 10,350; split 9,000 / 450 / 900 | same on screen and on invoice | OK |
| Advance + final (108) | 3,000 + 7,350 = 10,350, balance 0 | Paid 10,350 · Balance 0 · "Paid" | OK |
| Date move (111) | 2,000 × 3 × 1.15 = 6,900 | 6,900, Confirmed · Due | OK |
| Cancel with advance (109) | one clear result: fee 5,000, paid 2,000, fee due 3,000 (or refund) everywhere | Header: Total 5,750 · Paid 2,000 · Balance 3,000. Overview bill: "Booking charges 5,750 · Cancellation / no-show fee 5,000 · Balance 3,000". Bill & payments tab: Total 5,750 · Balance **3,750**. List row: "Cancelled · **Paid**". API: total_amount 5750, payment_status "Partial Paid". Payments: counted Tk. 5,750 in Total Revenue, not in To collect. No Payment button to take the 3,000 | **BUG** |
| Cancellation fee basis | policy shown to staff before cancel | Same-day cancel fee = 5,000 (first night without VAT / service); default policy "free until 48 h, late fee first night, no-show 100%" on a new account nobody set | note |
| Booking vs payment vs room status | separate | Booking Confirmed / In house / Checked out / Cancelled; payment Due / Partly paid / Paid; room clean / dirty / occupied kept apart | OK (except cancelled label above) |
| Dirty room vs future sale | dirty blocks nothing in the future; tonight warns only | `bookings/accommodation-availability` = 0 for dirty units for 28–29 Nov AND 3–5 Dec; New booking "Full"; Calendar "Full" 27 Nov–10 Dec. After the cleaning task of 101304 was approved (18:25) the same call returned 1 for both ranges | **BUG P0** |
| Same dirty room on 3 screens | one answer | Room / Accommodation page: "Out of order" (API `accommodations/tonight` ooo 0). Room board: "Free · Ready to sell". New booking / Calendar: "Full". List: "1 room free tonight" while board says Free 3 | **BUG** |
| Arrivals today | Confirmed with check-in today, not yet in house | 20:18: 2 in house, 0 arriving → "Arrivals today 2". 20:36: 2 in house + 1 arriving 3 Dec → "Arrivals today 2 / Arrivals (2)"; Calendar legend "Arriving today 0" | **BUG** |
| Same room, same dates | blocked | quote 29–30 Nov on in-house 101301 → 409 "Inventory is unavailable for the entire stay."; Single Room 3–4, 5–6, 2–4 Dec (111 holds 3–6 Dec) → 0 available | OK |
| Back-to-back | allowed | 101301 30 Nov–1 Dec → 200 total 4,600; Single Room 2–3 Dec = 1, 6–7 Dec = 1 | OK |
| Past date | blocked | 422 "The check in field must be a date after or equal to today."; UI "A confirmed stay cannot be moved into the past." | OK |
| Check-out ≤ check-in | blocked | 422 "The check out field must be a date after check in." | OK |
| 0 guests / over capacity | blocked | 422 "The adults field must be at least 1." / "The selected units cannot accommodate this party." (UI caps adults at 4) | OK |
| Calendar counts vs bookings | Family 28, 29 Full; Std Double 28 Full; Single 3, 4, 5 Dec Full | exactly that; bars 107 (28–30), 110 (28–29), 111 (3–6 Dec) | OK |
| Room board vs bookings | 2 in house | In house 2 with guest, until-date and due | OK (old P0 fixed) |
| Overpay | blocked | "Enter an amount up to BDT 7,350." | OK |
| Overdue checkout / no-show | — | NOT TESTED (no booking past its date on a same-day account; day close not run) | — |

### UI/UX vs approved design (prototype `src/components/hms/bookings/*`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| List | KPI tiles All bookings / Arrivals today / In house today / Outstanding, Walk-in button, tabs Arrivals / Departures / Payment due | same tiles, Walk-in button present now, "x room free tonight" line present | MATCH (counts wrong for Arrivals) |
| Booking page | 7 tabs: Overview, Stay & room, Guest, Meals & services, Bill & payments, Documents & messages, Activity; inline panels | same 7 tabs, inline Check in / Check out / Take payment / Cancel panels | MATCH (was 9 tabs + side drawers this morning) |
| Charge / discount / date change | simple inline forms | long right drawers with numbered steps 1–6, "Financial impact (preview)", tick box "I confirm … comply with the configured policy", raw dates | PARTLY |
| Room board | chips All rooms / Free / Arriving / In house / Leaving / Out of order; "Ready to sell", "No upcoming booking" | chips All rooms / Free / In house only; same card words; no Dirty state | PARTLY |
| Calendar | grouped rows, free count per day, bars, legend with Needs cleaning / Out of order | same; "Full" for a dirty room on every day | PARTLY |
| New booking | 4 steps, summary card | same 4 steps and summary, crashes at step 1 | NO (unusable) |
| Walk-in | short one-page form | matches; clean and quick | MATCH |
| Statuses | "No-show", "Refund due", "On hold" | no Refund due / fee due label on a cancelled booking | PARTLY |
| Payment methods | Cash, Bank, Card | Cash only | PARTLY |
| Money format | one formatter (prototype itself uses both "BDT 4,600" and "৳4,600") | booking page "BDT 4,600", walk-in and receipts "৳4,600", Payments and invoice "Tk. 5,000.00", drawers "BDT 4,000.00", desktop list rows no currency | NO |

### Old issues status (A-BKG-* from Module_Audit_2026-11-28, old property)
| ID | Morning 28 Nov (old property) | Evening 28 Nov (new account) |
|---|---|---|
| A-BKG-P0-01 Room board shows occupied rooms as Free | open | FIXED for in-house rooms (2/2 right). Dirty room still "Free · Ready to sell" |
| A-BKG-P0-02 Calendar "left" counts disagree with engine | open | FIXED — Calendar and engine agree; but both are wrong for dirty rooms (new P0-02) |
| NEW-BKG-P0-01 future availability hangs | fixed | availability loads in ~3 s; New booking now crashes instead (new P0-01) |
| A-BKG-P1-01 source always Walk-in | open | NOT REPRODUCIBLE HERE (New booking unusable). New: invoice says "Source: Online" for a walk-in |
| A-BKG-P1-02 check-in into dirty room says clean | open | NOT REPRODUCIBLE HERE — a dirty room cannot be booked at all |
| A-BKG-P1-03 cancel leaves meal / service orders | open | NOT TESTED (no orders of mine on the cancelled booking) |
| A-BKG-P1-04 no-show before arrival, saved as Cancelled | open | STILL OFFERED (No-show tab on arrival day 20:29); not executed |
| A-BKG-P1-05 cancelled / overpaid labels | open | STILL THERE (109 "Partial Paid" / list "Paid"). Overpay itself is now blocked |
| A-BKG-P1-06 cancelled booking two balances | open | STILL THERE (header 3,000 / Bill tab 3,750) |
| A-BKG-P1-07 refund needs Super Admin, credit 0 | open | NOT TESTED (fee > paid, so no refund due); Refunds tab text: "BinGi reviews and processes each request." |
| A-BKG-P1-08 mixed payment shown as one row | open | STILL THERE (one row per booking) |
| A-BKG-P1-09 bKash without reference | open | NOT REPRODUCIBLE HERE (Cash only) |
| A-BKG-P1-10 cash received placeholder | open | STILL THERE |
| A-BKG-P1-11 check-in without ID | open | STILL THERE (3/3) |
| A-BKG-P1-12 Departures misses overdue | open | NOT REPRODUCIBLE HERE (no overdue stay) |
| A-BKG-P1-13 past Confirmed never closed | open | NOT REPRODUCIBLE HERE |
| A-BKG-P1-14 move room list incomplete | open | NOT TESTED |
| A-BKG-P1-15 errors out of view | open | PARTLY — Walk-in and Take payment errors are inline; guest-edit duplicate error is at the top while Save is at the bottom |
| A-BKG-P2-01 raw UTC in Activity | open | NOT RE-CHECKED; raw ISO dates now in date-change drawer and Payments "To collect" |
| A-BKG-P2-02 reason text concatenated | open | STILL THERE ("Guest requested cancellationQAN-A cancel test") |
| A-BKG-P2-03 "Room Type: Room / Twin / Occupied" | open | FIXED (category name shown); new: badge "Reserved" on an in-house stay |
| A-BKG-P2-04 duplicate bKash method | open | NOT REPRODUCIBLE HERE |
| A-BKG-P2-05 currency format mixed | open | STILL THERE (BDT / ৳ / Tk. / none) |
| A-BKG-P2-09 "1 Nights", "CONFIRMED · Unpaid" | open | FIXED ("1 night", "Confirmed · Due"); new "1 night(s)", "1 stays" |
| A-BKG-P2-10 discount netted silently | open | FIXED (Subtotal, Discount −BDT 1,150, Total) |
| A-BKG-P2-11 Messages tab not the chat | open | FIXED ("Documents & messages" has a "Chat with guest" link) |
| Old P1-11 actual check-in time | open | FIXED ("Checked in 28 Nov 2026, 18:22") |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| A-BKG-P0-01 | New booking page crashes when a unit is picked | Bookings → New booking → any date → tap a unit chip; or Calendar → free cell → "Book unit" | step 2 Guest opens | "This page couldn't load"; `ReferenceError: Cannot access 'sh' before initialization` in `bookings/new/page-…js`; 5/5 | Variable used before its declaration in the selected-units map; add an e2e test "pick unit → Next" before deploy |
| A-BKG-P0-02 | A dirty room cannot be sold on any date | Leave a cleaning task Pending → New booking or Calendar for next week | dirty affects tonight only (warn), never future dates | available_count 0 for all dates; "Full" 14 days; 3 of 4 rooms unsellable on a new account | Availability = bookings + out-of-order blocks only; housekeeping is a check-in warning |
| A-BKG-P1-01 | Dirty room: three screens, three answers | Compare Room / Accommodation, Room board, New booking, list KPI | one state "Free · needs cleaning" | "Out of order" / "Free · Ready to sell" / "Full" / "1 room free tonight" vs board "Free 3" | One room-state service; add a Dirty chip on the board |
| A-BKG-P1-02 | "Arrivals today" counts guests already in house | Check in two walk-ins, open list | 0 | "Arrivals today 2 · Arrivals (2)"; Calendar "Arriving today 0" | Arrivals = Confirmed with check-in = business date |
| A-BKG-P1-03 | Discounted stay cannot change dates; drawer gets stuck | Apply a discount → Extend / shorten → Review | re-price with the discount, or a clear "remove the discount first" link | error names a tab that does not exist ("Charges & Folio"); X / Cancel / Esc dead; "Leave site?" on exit | Re-apply the discount proportionally; always allow closing |
| A-BKG-P1-04 | Early check-out charges the full stay silently | In house to 30 Nov, check out 28 Nov | question "Charge 1 night or the full stay?" and real check-out date shown | full amount due, header and invoice keep 30 Nov | Early-departure step in check-out; store actual check-out |
| A-BKG-P1-05 | Cancelled booking money shown 5 different ways; fee due cannot be collected | Cancel 109 (paid 2,000, fee 5,000) | Total = fee 5,000, Paid 2,000, "Fee due 3,000" everywhere + Take payment | header Balance 3,000 with Total 5,750; Bill tab Balance 3,750; list "Paid"; API "Partial Paid"; no Payment button; not in To collect | One settlement calc; status "Cancelled · fee due / refund due" |
| A-BKG-P1-06 | Invoice text wrong | 108 → Documents → Invoice page | Source Walk-in; "Draft" until issued; all payments listed; real check-out date | "Source: Online"; INV number + "Issued 28 Nov 2026" while booking says "Not issued yet"; one TXN of two; Check-Out 30 Nov | Map source; draft watermark; payments table |
| A-BKG-P1-07 | Bill screen has no VAT / service lines | Bill & payments | Room 4,000 · Service 400 · VAT 200 · Total 4,600 | "Accommodation · 1 night BDT 4,600 · Total (tax inclusive)" only | Show the split that the invoice already has |
| A-BKG-P1-08 | Check-in without any ID (old) | Walk-in → Check in | block or a property policy | allowed after one tick; guest list then says "In house without ID" | Policy "ID required at check-in", default on |
| A-BKG-P1-09 | Cash received placeholder looks filled (old) | Take payment 3,000, leave Cash received | prefilled = amount | grey "3000.00" → "Cash received must be at least the amount." | Prefill the value |
| A-BKG-P1-10 | New property has only "Cash" | Walk-in / Take payment | bKash / bank manual methods or an "Add a payment method" link | one chip "Cash" | Default manual methods + link to Settings → Payments |
| A-BKG-P1-11 | Header "⋯" menu off screen at 500 px | Booking page on a phone-width window → "⋯" | menu inside the viewport | menu at x −144…70 px; Cancel booking / Change dates / Move unit unreachable | Align the popover to the viewport |
| A-BKG-P1-12 | No-show offered on the arrival day before day close (old) | Cancel booking panel → "No-show" tab at 20:29 | only after day close | tab available (not executed) | Gate by business date |
| A-BKG-P1-13 | Owner approves his own cancellation request | Request approval → Approve request (same user) | one step for an owner, or a second person | two extra clicks by the same user | Skip approval when the requester may approve |
| A-BKG-P1-14 | Stay & room room total ignores the discount; in-house unit badge "Reserved" | 108 → Stay & room | Room total 10,350; badge "In house" | "Room total BDT 11,500"; "Reserved" | Use folio values; state from booking status |
| A-BKG-P2-01 | Currency format mixed | all screens | one format | "BDT 4,600", "৳4,600", "Tk. 5,000.00", "BDT 4,000.00", list rows no currency | One formatter |
| A-BKG-P2-02 | Raw dates and "(s)" | date-change drawer | "28 Nov → 30 Nov · 2 nights" | "2026-11-28 → 2026-11-30 · 2 night(s)" | Formatter + plural |
| A-BKG-P2-03 | Reason default text is a value, not a placeholder (old) | Cancel reason | typed text only | "Guest requested cancellationQAN-A cancel test" | Use placeholder |
| A-BKG-P2-04 | New booking heading / price text changes after a date change | New booking | same words | "WHOLE UNITS · COTTAGE, VILLA, APARTMENT" + "Price comes from the stay calendar" vs "ROOMS & UNITS" + "From ৳3,500 a night" | One label set; "Rooms" for a hotel |
| A-BKG-P2-05 | Walk-in total "৳0" on over capacity | 5 guests in a 4-guest room | keep price, show the error | "Total ৳0" | Keep last valid quote |
| A-BKG-P2-06 | Developer words in "More unit tools" | Stay & room → "⋯" | hotel words or hidden | "Allocation reconciliation", "Cross-booking conflicts", "Claim repair & history", "Reuse stay plan" | Hide behind an admin flag |
| A-BKG-P2-07 | Confirmation message after check-out | 108 → Documents & messages | thank-you / receipt text | "your booking … is confirmed … Check-in from 12:00" | Template by status |
| A-BKG-P2-08 | Discount / Add service / Edit rate offered on a cancelled booking | 109 → Bill & payments | read-only | buttons active | Lock the folio after cancel |
| A-BKG-P2-09 | Numbers continue from another property | first booking / guest | per-property sequence (or explain) | WBK-2026-000107, GST-00000106, INV-2026-000216, TXN-2026-000101 | Per-property sequence or prefix |
| A-BKG-P2-10 | Charge drawer placeholder / default | Add charge Minibar | neutral hint | Description "Late checkout requested", Reason "Guest request" pre-filled | Hint per charge type |
| A-BKG-P2-11 | Source filter lists channels that are not connected | list → All sources | only used sources | Booking.com, Agoda, Airbnb, … | Filter by connected channels |
| A-BKG-P2-12 | Pending Activity widget covers content | Calendar at 500 px; booking page at 1568 px | docked, not on top | covers the legend / summary until collapsed, reopens on every page | Remember collapsed state |

## Payments (booking side)

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| KPI tiles (20:38) | PARTLY | "Total Revenue Tk. 39,500 (5 bookings) · Total collected Tk. 22,700 (4 with a payment) · Balance due Tk. 13,050 · Average Transaction Tk. 5,675 (Per paid booking)" |
| By method | OK | "Cash Tk. 22,700 · Cash is counted in Cashbox" |
| Transactions tab | BUG | one row per booking: 111 "Tk. 0 of Tk. 6,900 Unpaid", 110 "5,750 Fully Paid", 109 "2,000 of 5,750 Partial Paid", 108 "10,350 Fully Paid", 107 "4,600 … Partial Paid"; counter "Transactions 5" |
| To collect tab | BUG | "QAN-A Rahim Walkin · WBK-2026-000107 · 2026-11-27 to 2026-11-29 · bill Tk. 10,750 · Tk. 6,150 · Take payment"; "QAN-A Nadia Unpaid · WBK-2026-000111 · 2026-12-02 to 2026-12-05 · bill Tk. 6,900 · Tk. 6,900" |
| Refunds due tab | OK (empty) | "Requested and approved refunds. BinGi reviews and processes each request. · No refunds waiting" |
| Take payment in booking | OK | see Bookings |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Collected = my payments | 4,600 + 3,000 + 7,350 + 2,000 + 5,750 = 22,700 | Tk. 22,700 | OK |
| Balance due = open bookings | 6,150 (107) + 6,900 (111) = 13,050 | Tk. 13,050 = Bookings "Outstanding BDT 13,050" | OK |
| Total revenue | 10,750 + 10,350 + 6,900 + 5,750 (110) + cancelled fee 5,000 = 38,750 (or without the cancelled one) | Tk. 39,500 — the cancelled 109 is counted at its full 5,750 | BUG |
| Rows = transactions | 5 cash transactions | 5 booking rows; the 3,000 advance and the 7,350 final of 108 are one row; an Unpaid booking is a row | BUG (old A-BKG-P1-08) |
| To collect dates | 28 → 30 Nov; 3 → 6 Dec | 27 → 29 Nov; 2 → 5 Dec (API stores 18:00 UTC of the day before) | BUG |
| 107 bill | my part 9,550 | Tk. 10,750 — 1,200 was added by another agent's order on my in-house booking (not mine) | note |

### UI/UX vs approved design (`payments/page.tsx`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Payments | tabs Transactions / To collect / Refunds due, By method, KPI tiles | same structure | MATCH |
| Money | ৳ / BDT | "Tk." everywhere, chart axis "0K … 20K" | PARTLY |

### Old issues status
| ID | Morning 28 Nov | Evening 28 Nov (new account) |
|---|---|---|
| A-BKG-P1-08 payments shown per booking | open | STILL THERE (= A-PAY-P1-01) |
| Morning note "Tk. 2007K", "Tk. 28,117.037" | open | NOT REPRODUCIBLE HERE (small numbers); still "Tk." |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| A-PAY-P1-01 | Transactions list is per booking, not per payment (old) | Payments → Transactions | one row per TXN with time and receipt | one row per booking with the last TXN; unpaid booking listed | List payment records |
| A-PAY-P1-02 | "To collect" shows stay dates one day early | Payments → To collect | 28 Nov – 30 Nov | "2026-11-27 to 2026-11-29", "2026-12-02 to 2026-12-05" | Convert to property time zone; format dates |
| A-PAY-P1-03 | Total Revenue counts a cancelled booking in full | cancel 109 → Payments | fee 5,000 or excluded | +5,750 | Revenue = non-cancelled totals + kept fees |
| A-PAY-P2-01 | "Average Transaction · Per paid booking" | KPI tile | "Average per paid booking" | label says transaction | Rename |
| A-PAY-P2-02 | "Tk." format differs from the rest of the HMS | Payments | same as Bookings | "Tk. 22,700" | One formatter |

## Guests

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| List + KPIs (20:40) | OK | "Guests 5 · In house now 2 · Arriving 1 · Returning guests 0 · Average rating — · 0 reviews"; chips All 5 / In house 2 / Arriving 1 / Returning 0 / VIP 1 / ID missing 4 / Blocked 0 |
| Profile created from booking | OK | 107 → GST-00000106, 108 → GST-00000107, 110 and 111 → new profiles; tags "In house without ID", "ID missing" |
| Search | OK | "karim" → 1 row (case-insensitive) |
| Profile | OK | GST-00000107: Stays 1 · Nights 2 · Paid so far BDT 10,350; stay row "WBK-2026-000108 · Hms · Standard Double · 28 Nov – 30 Nov · 2 nights · Checked out · Paid · BDT 10,350"; Contact & ID, Preferences & notes, Team notes, Mark as VIP / Block guest / Delete (disabled: "Guests with stays are kept for your records.") |
| Edit | OK | email saved → toast "Guest updated." |
| Duplicate phone in edit | OK | phone of another guest → "QAN-A Rahim Walkin is already a guest with this number. Open profile"; save blocked (text shown twice) |
| Same phone, other name in Walk-in | BUG | 109 saved as "QAN-A Selim Cancel" with 01711000102 → linked to GST-00000107 Karim without a question; booking shows "Returning Guest", "Stays here 2" |
| Cancelled booking in history | BUG | GST-00000107 does not list WBK-2026-000109 (2,000 kept) |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Paid so far = payments | Karim 10,350 (+2,000 kept on 109); Rahim 4,600 | 10,350; 4,600 | OK for stays; cancelled money missing |
| Stays count | profile = booking page | profile "Stays 1", booking page "Stays here 2" | BUG (P2) |
| In house now | 2 | 2 | OK |
| Arriving | 1 (111, 3 Dec) | 1 "Upcoming" | OK |
| Last stay date | real check-out 28 Nov | "30 Nov 2026" | P2 (old) |

### UI/UX vs approved design (`guests/list.tsx`, `profile.tsx`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| List | KPIs In house now / Arriving / Returning guests, chips In house / Arriving / Returning / VIP / ID missing / Blocked | same | MATCH |
| Profile | Stays / Nights / Paid so far / Rating given, stays table, Add ID, VIP, Block | same | MATCH |
| Narrow width | — | cards stack well, bottom tab bar | OK |

### Old issues status
| ID | Morning 28 Nov | Evening 28 Nov (new account) |
|---|---|---|
| A-GST-P1-01 cancelled / no-show bookings missing from history | open | STILL THERE |
| A-GST-P1-02 duplicate profiles by phone | open | FIXED for edit (blocked with link); booking flow links to the existing profile |
| A-GST-P1-03 silent merge of a different name | open | STILL THERE (Walk-in) |
| A-GST-P2-01 raw source "Hms" | open | STILL THERE |
| A-GST-P2-02 last stay = planned date; Returning badge on first stay | open | STILL THERE (30 Nov; "Returning Guest" on 109) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| A-GST-P1-01 | Cancelled booking with kept money missing from guest history (old) | Guests → GST-00000107 | 109 listed as Cancelled with fee | only 108; Paid so far excludes 2,000 | History = all bookings of the guest |
| A-GST-P1-02 | Different name on an existing phone is linked silently (old) | Walk-in: phone of Karim, name "QAN-A Selim Cancel", do not press Use | ask "This number belongs to QAN-A Karim Paylater — use that guest or a new one?" | booking under the new name, profile is Karim, badge "Returning Guest" | Force a choice when name ≠ profile name |
| A-GST-P2-01 | Wrong small texts | list / profile | — | "1 stays"; "1 stay" for a guest with only an upcoming booking; "ID needed before check-in" on a checked-out guest; source "Hms"; Last stay 30 Nov | Label fixes |
| A-GST-P2-02 | Duplicate-phone message twice and out of view | edit guest with a used phone, Save at the bottom | one message, scrolled into view | two lines at the top | scrollIntoView, one line |
| A-GST-P2-03 | Phone placeholder is a real-looking number of an existing guest | Edit guest → Mobile number | "01XXXXXXXXX" | "01711-204518" (= phone of GST-00000105) | Neutral placeholder |

## Test data created
| Record | Details | Payments (amount · method · time · ID) | Final state |
|---|---|---|---|
| WBK-2026-000107 | QAN-A Rahim Walkin, 01711000101 (GST-00000106), unit 101301 Family Room, 28 → 30 Nov (extended from 29), 3 adults; charge "Minibar · QAN-A minibar test" 350 | ৳4,600 · Cash · 28 Nov 18:22 · TXN-2026-000101 (PAY-2026-000272) | **IN HOUSE**. My total 9,550; now shows 10,750 / paid 4,600 / due 6,150 (1,200 added by another agent's order) |
| WBK-2026-000108 | QAN-A Karim Paylater, 01711000102 (GST-00000107, email qan-a-karim@example.com added), unit 101304, 28 → 30 Nov, 2 adults; discount 1,150 "Guest negotiated rate" | ৳3,000 · Cash · 18:28 (received 5,000, change 2,000; TXN id not noted); ৳7,350 · Cash · 20:24 · TXN-2026-000111 (received 8,000, change 650) (PAY-2026-000279) | CHECKED OUT 20:25, Paid 10,350, invoice preview INV-2026-000216 |
| WBK-2026-000109 | "QAN-A Selim Cancel" with phone 01711000102 (linked to GST-00000107), unit 101304, 28 → 29 Nov, 1 adult | ৳2,000 · Cash · 20:29 · TXN-2026-000116 | CANCELLED 20:31, fee 5,000, 2,000 kept, "fee still to collect 3,000", no refund |
| WBK-2026-000110 | QAN-A Farid Inhouse, 01711000105, unit 101304, 28 → 29 Nov, 1 adult | ৳5,750 · Cash · 20:33 (TXN id not noted) | **IN HOUSE**, Paid |
| WBK-2026-000111 | QAN-A Nadia Unpaid, 01711000106, unit 101308 Single Room, made as walk-in 28 → 30 Nov, moved to 3 → 6 Dec | none | **FUTURE · Confirmed · UNPAID**, due 6,900 |

Cash recorded by me: 4,600 + 3,000 + 7,350 + 2,000 + 5,750 = **৳22,700** (all Cash, all into the open cashbox). Change given: 2,000 + 650.
Left for other agents: in house WBK-2026-000107 (101301, until 30 Nov, due 6,150) and WBK-2026-000110 (101304, until 29 Nov, paid); future unpaid WBK-2026-000111 (101308, 3–6 Dec, due 6,900).
Shared state I changed: finished housekeeping cleaning tasks for 101304 (18:25 and 20:27) and 101308 (20:28), assigned to Jhony Depp — needed because dirty rooms cannot be sold. 101201 left dirty. No settings changed.

## Not tested (why)
- Future booking from New booking, multi-room booking, discount / meals / services / source / coupon at creation: New booking crashes (A-BKG-P0-01). Creating bookings straight through the API was not permitted in this run, so only quote calls (read-only) were used for the rule checks. The one future booking was made by Walk-in + Change dates.
- bKash / bank manual payment: only "Cash" exists on this property; adding a method is a shared setting.
- Refund flow: the cancel fee (5,000) was higher than the advance (2,000), so no refund was due. A cancel with a refund needs a booking more than 48 h ahead with money on it.
- No-show, overdue check-out, day close: no booking is past its date on a same-day account; day close changes shared business data.
- Move unit, Change units: not run (time).
- Issue invoice, Send (SMS / email / WhatsApp), Registration card, Stay agreement, Contract letter: only the invoice page was opened; sending / issuing was not done.
- Activity tab, Waitlist, Booking reports, Guest Reviews tab, Block / VIP: not opened (time).
- Live prototype tab was not opened; the comparison uses the prototype source in `/home/claude/wt/preview/src/components/hms/{bookings,guests,payments}`.
- Width 1568 px for Guests, Payments and the cancel flow: session 2 ran at 500 px.
