# Accommodation + bookings — setup + test 30 Nov 2026

Property "Bingi By" (HTL-000053), hms.bingi.app, owner NAZMUL, Ultra trial. Tested 12:15–12:35 (Asia/Dhaka) in my own tab.

## Summary
- **What I set up:** room type "QA 30Nov Deluxe Suite" (PENDING approval, 0 units). Booking WBK-53-2026-0002 for "QA 30Nov Guest" on 20–21 Dec 2026, R101, ৳12,500, unpaid. One cleaning task on R103 and one maintenance block on R102 for 10–11 Jan 2027. I **set both back** afterwards.
- **What works:** New booking and Walk-in now list rooms. `bookings/accommodation-options` returns `selling_enabled: true`, and a room type waiting for approval no longer stops selling. Booking status and payment status are shown separately. Add maintenance now lists rooms and has a start and an end date. The block really takes R102 off sale for those nights.
- **Worst problems:** (1) With the package full (10/10), the editor says **"Not saved"** but the server still **creates the room type**. (2) A new type can't be saved without units, and there is no upgrade link. (3) A booking confirmation SMS goes out automatically and staff cannot switch it off on the form. (4) Dashboard "Available rooms" does not match Accommodation and New booking when a room needs cleaning.
- **Counts:** P0 0 · P1 3 · P2 10.

## Setup done
| What | ID / name | State at the end |
|---|---|---|
| Room type | "QA 30Nov Deluxe Suite", id `1eb58f97-2db4-4b35-adb8-a3f91d6fbce9`. Suite, 3 adults, 1 King bed, ৳8,000/night, 5 amenities (AC, Wi-Fi, Smart TV, Hot Water, Private Bathroom), description added, no photos, no meals | `approval_status: PENDING`, `lifecycle_status: draft`, `has_units: false`. Left in place for the Super Admin agent |
| Booking | **WBK-53-2026-0002**, "QA 30Nov Guest", Phone source, MAIN-F1-R101 (Standard Double), Sun 20 Dec → Mon 21 Dec 2026, 2 adults, ৳12,500 | Confirmed · Due ৳12,500 · paid ৳0. Not checked in |
| Guest phone | **+12025550130**, not 01700000030 (reason: bug A5). 555-01xx is a reserved fictional US number range | On guest profile |
| Cleaning task | R103 "Check-out cleaning", note "QA 30Nov test - needs cleaning check" | Done: all 8 checklist items ticked, submitted, inspection approved. R103 is clean again (`accommodations/tonight`: no unit left not clean) |
| Maintenance | `mnt_vvohshknvm`, R102 "QA 30Nov test block - AC check", blocked from 10 Jan 2027 to 11 Jan 2027 | Started, then "Mark fixed" with "Put the room back in service". R102 can be sold on 10 Jan again |
| Browser-only draft | "Unfinished additions: QA 30Nov Deluxe Suite · 0 numbers picked · kept in this browser" on Unit numbers | Left as is. Local only, can be discarded |

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Accommodation before the test | 1 type, 10 units, 0 left | "Rooms in use: 10 · Package limit: 10 · 0 left"; 10 total, 9 available, 1 booked tonight | PASS | Page text, /dashboard/rooms |
| 2 | Setup tab | Clear status | "Same setup as onboarding · version 2 · draft". Platform status: "Adding inventory: off · Selling: on · Public stays: off". "Nothing left to finish in your saved setup." | PASS (selling on) / P2 wording | /dashboard/rooms/configuration. API `accommodations/configuration`: `setup_status:"draft", version:2, authoring_enabled:false, selling_enabled:true` |
| 3 | Setup capacity card | Same numbers as the rest | "Total used 10 · Existing Rooms 0 · New units 10 · Remaining 0" | P2 | The labels are confusing: the 10 rooms people already use are counted as "New units" |
| 4 | Unit numbers tab | Lists all units | 10 units: RB301–RB305, RB309, RB310, R101–R103. RB305 "Booked Tonight", the rest "Free · Ready". Filters are there (published/draft, status, location) | PASS | /dashboard/rooms/numbers |
| 5 | Add type → pick 1 unit (R201) with the package full | Blocked, with a clear way forward | In the picker: "1 picked here · 49 free numbers · **1 more than your package allows**", but you can still pick it. On Save: "**Not saved:** Your package has no rooms left (limit 10, 10 in use). You chose 1. Archive a draft room or upgrade the package." There is no upgrade link and no draft room to archive. No payment page opened | PARTLY | Alert text (ref_449). Stopped here; did not open any upgrade or payment page |
| 6 | Same save, check the server | Nothing saved, as the message says | The server **did create** the category (PENDING, draft, 0 units). After "Not saved" the dialog title changed to "Edit QA 30Nov Deluxe Suite" and the list showed "Unsaved changes" | **FAIL (P1)** | `GET accommodations/categories` → 2 categories, the second is "QA 30Nov Deluxe Suite" `approval_status:"PENDING"` |
| 7 | Remove the unit, save as a draft with 0 rooms | Type saved as a draft | Blocked: "Select at least one number." The old "Not saved" error stays on screen too. You cannot save a type without units | FAIL (P1) | Alert ref_472. The type exists anyway because of step 6 |
| 8 | Photos | Upload | The only way in is a file picker ("Add photos · PNG·JPG·WEBP · 0/20") that needs a local file | NOT TESTED: needs a local file | The left menu shows a green tick on "Photos & description" with 0 photos (P2) |
| 9 | Category default "Suite" | Sensible defaults | Sets 1 King bed and 2 adults. I raised adults to 3 by hand | INFO | Screenshot |
| 10 | HMS side of approval | Shows "awaiting approval" | Card: "Waiting for approval · ROOM · DRAFT · QA 30Nov Deluxe Suite · 0 rooms · Waiting for BinGi approval · BinGi reviews new room types, usually within 24 hours. You do not need to do anything. Until then its rooms stay drafts and cannot be booked." | PASS | /dashboard/rooms |
| 11 | Pending type vs selling | Selling stays on | After the pending type was created, `selling_enabled:true` and New booking shows only "Standard Double" | PASS | `GET bookings/accommodation-options` → `{"selling_enabled":true,"categories":[{"name":"Standard Double",...}]}` |
| 12 | New booking (Bookings › New booking) | Rooms listed | "Standard Double · up to 2 guests · From ৳12,500 · 10 free", with chips MAIN-B3-RB301 … MAIN-F1-R103. For tonight RB305 is left out (booked) | PASS | /dashboard/bookings/new |
| 13 | Walk-in | Rooms listed | "Free room tonight": 9 units (RB305 left out) | PASS | /dashboard/bookings/walkin |
| 14 | Create booking 20–21 Dec, Phone, pay later | Booking created, no payment | WBK-53-2026-0002 "Confirmed" + "Due". Total ৳12,500, Paid ৳0, Balance ৳12,500. A "Take payment" panel opened by itself; I pressed Cancel, so no payment was recorded | PASS | Booking page. API `bookings`: `status:"CONFIRMED"`, `payment_status:"Unp…"` (Unpaid), `total_amount:"12500.00"` |
| 15 | Booking vs payment status shown separately | Two separate badges | "Confirmed" and "Due" badges. List columns: Status / Total / Paid / Due. Footer: "Booking status, payment and room cleaning are kept separate." | PASS | /dashboard/bookings |
| 16 | Confirmation SMS on the review step | Staff can choose | "When I confirm, send the confirmation by: SMS 01700000030 · automatic". The checkbox is ticked and **disabled**, so it can't be turned off. Messaging shows "34 of 34 automatic messages on", and History shows SMS really being sent ("Kyc Approved … Sent") | P1 | Checkbox ref_368 `disabled`. Because of this I changed the phone (see Setup) |
| 17 | Same unit on overlapping dates | R101 not offered on 20 Dec | On 20 Dec: "9 free", R101 not listed. On 22 Dec: "10 free" | PASS | New booking page |
| 18 | Check-in flow | Not allowed before the arrival date | On WBK-53-2026-0002: "Check-in opens on 20 Dec 2026" (disabled). I did not click "Check in" on the walk-in booking WBK-53-2026-0001, which another agent made: it may change status straight away without an ID check (R3 #24) | PARTLY | Button ref_469 |
| 19 | Housekeeping: R103 set to needs cleaning (cleaning task) | Room shown as needing cleaning; future dates still bookable | API: R103 `state:"available", housekeeping:"dirty"`. Accommodation: "8 Available tonight · +1 free after cleaning". New booking tonight: "8 free" (R103 hidden, not shown as "Full"). On 22 Dec: R103 listed | PASS (no "Full" label) | `accommodations/tonight` summary `{"available":9,"booked":1,...}`. Note: the summary still counts 9 |
| 20 | Dashboard while R103 is dirty | Matches Accommodation | Dashboard: "9 Available rooms", "1 rooms need cleaning". Accommodation: 8 + 1 after cleaning. New booking: 8 | FAIL (P2) | Dashboard counts the dirty room as available |
| 21 | Put R103 back to clean | Clean | Start cleaning → 8/8 checklist → Submit for inspection → Approve inspection. API: all units clean | PASS | The Housekeeping "Ready rooms" box stayed at 9 until I reloaded the page (then 10). P2 |
| 22 | Add maintenance: room picker | Lists units | 10 options: RB301–RB305, RB309, RB310, R101–R103 "• Standard Double" | PASS | `[role=option]` list |
| 23 | Add maintenance: dates | Start and end | "Off sale from" + "Off sale until (last night)" + optional "Back in service by". Hint: "Leave the start empty to block from today…" | PASS | Form screenshot |
| 24 | Draft units in the picker | Draft units not offered | Can't be tested: this property has 0 draft units (the new type has no units) | NOT TESTED: no draft units | — |
| 25 | Block R102 10–11 Jan 2027 | R102 not sold on those nights | Made `mnt_vvohshknvm` "Open · Starts 10 Jan · 10 Jan – 11 Jan". New booking on 10 Jan and on 11 Jan: "9 free", R102 missing | PASS | New booking page |
| 26 | Remove the block | Cancel or resolve | No Cancel or Delete. Only "Start work" → "Mark fixed" (needs "What was done?"). After that R102 is sold again on 10 Jan ("10 free", R102 listed) | PASS / P2 | Detail panel |
| 27 | Unit drawer › Out of order (Unit numbers) | Same as Add maintenance | It still has only "Reason" + "Expected back (optional)". No start date ("Starts now"). This is a second form, not the same one | P2 (R3 #3/#5 partly) | Drawer for R103 |
| 28 | Dashboard vs Accommodation (clean state) | Same numbers | Dashboard: Arriving today 1, Occupancy 1 of 10, Available 9. Accommodation: Available 9, Booked tonight 1. Bookings: Arrivals today 1, "9 rooms free tonight" | PASS | Page text |
| 29 | Dashboard "Arriving today" table | Shows the room | NAZMUL row: Room "—", even though the booking is on RB305 | FAIL (P2) | Dashboard. API bookings: `room_ids:[]`, `room_id:null` (the unit is kept in the new model only) |
| 30 | Dashboard "Room revenue tonight" | Room rate | "৳12,580 · Nightly rate · 1 stay tonight". This is the booking total including ৳80 of extras another agent added; the room rate is ৳12,500 | P2 | Dashboard vs Bookings list (৳12,580 total) |
| 31 | Unit code names | Same everywhere | Booking screens say "MAIN-F1-R101" or "MAIN-B3-RB301". Accommodation and Housekeeping say "R101" / "RB301" | P2 | New booking, Walk-in, booking page |
| 32 | Standard Double "Dinner included" | Visible in the booking | Type card says "Dinner included", but the booking Meals step and review show "No meals or services" | P2 (check) | New booking step 3/4 |

## R3 items retest (from R3_Dev_Fix_Verify_2026-11-29.md)
| R3 # | Item | 30 Nov result | Evidence |
|---|---|---|---|
| 1 (P0 #1) | New booking: "No rooms are set up yet", `selling_enabled:false` | **FIXED** (on this property) | `accommodation-options` → `selling_enabled:true`. New booking: 10 free; Walk-in: 9 free; booking WBK-53-2026-0002 created |
| 2 (new P0) | Setup "Version · draft · Selling: off" + "Nothing left to finish" | **FIXED** for selling: "Version 2 · draft · Selling: on". A pending room type did not turn selling off. The "draft" label with "Nothing left to finish" is still confusing (P2) | Setup tab + configuration API |
| 3 (P0 #2) | Room with cleaning pending shows "Full" | **FIXED**: not shown as "Full". The dirty room is left out for tonight only, the type still shows 8 free, and Accommodation says "+1 free after cleaning". Dashboard count does not match (bug A6) | Tests 19–20 |
| 4 (P0 #3) | Add maintenance room picker empty | **FIXED**: 10 rooms listed | Test 22 |
| 5 (#3 part) | Out-of-order start + end date | **PARTLY**: Add maintenance has "Off sale from / until". The unit drawer "Out of order" still has only "Expected back" | Tests 23, 27 |
| 6 (#3 part) | Draft units can be picked for maintenance | **NOT TESTED**: no draft units on this property | Test 24 |
| 8 (P0 #5) | Dashboard vs Rooms stay count mismatch | **FIXED** in the clean state (1 booked / 9 available everywhere). New mismatch only while a room needs cleaning (A6) | Tests 20, 28 |
| 24 (risk) | Check-in without ID check | **NOT TESTED**: I did not check in another agent's booking; mine opens on 20 Dec | Test 18 |

## Bugs
1. **A1 — P1 — "Not saved" message, but the room type is created on the server.**
   - Steps: Accommodation › Add accommodation type › Rooms. Fill the type and pick 1 number while the package is 10/10. Save.
   - Evidence: the UI says "Not saved: Your package has no rooms left (limit 10, 10 in use). You chose 1…", but `GET accommodations/categories` returns "QA 30Nov Deluxe Suite" `PENDING / draft / has_units:false`. The type also appears on the Accommodation list as "Waiting for approval" and goes to Super Admin review.
   - Fix: save the type and its units in one transaction (roll back the category if the units fail), or tell the owner honestly: "Type saved as a draft, rooms not added".
2. **A2 — P1 — With the package full, a new type cannot be saved without rooms, and there is no upgrade path.**
   - Steps: as in A1, then remove the unit and save. You get "Select at least one number."
   - The error says "Archive a draft room or upgrade the package", but there is no draft room and no upgrade button.
   - Fix: allow saving a type with 0 units as a draft, and add an "Add rooms to package" link to Plan & Billing.
3. **A3 — P2 — The number picker lets you choose more than the package allows.** It only warns "1 more than your package allows" and lets you continue; the error comes later, at Save.
   - Fix: disable extra chips once 0 rooms are left, and show the limit with the upgrade link right there.
4. **A4 — P2 — Photos section shows a green tick with 0 photos.** The left menu marks "Photos & description" done with no photos.
   - Fix: tick only once photos are added, or mark the section "optional".
5. **A5 — P1 — The booking confirmation SMS is forced on.** On Review, "SMS <phone> · automatic" is a ticked, disabled checkbox. Staff can't stop the SMS per booking (wrong number, test booking, guest said no). Messaging shows "34 of 34 automatic messages on".
   - Fix: let staff untick it per booking, or respect an SMS consent flag. Show the number of credits it will use.
6. **A6 — P2 — "Available" counts differ while a room needs cleaning.**
   - Dashboard: "9 Available rooms". Accommodation: "8 Available tonight · +1 free after cleaning". New booking: "8 free". API `accommodations/tonight` summary: `available: 9`.
   - Fix: use one rule everywhere, either "available = clean and free" or "free incl. dirty", with the same label.
7. **A7 — P2 — The Housekeeping "Ready rooms" box doesn't refresh** after a task is approved (it stayed 9 until reload, then 10).
   - Fix: refetch the summary after task status changes.
8. **A8 — P2 — A maintenance record can't be cancelled.** The only path is Start work → Mark fixed with a "What was done?" note. A request made by mistake becomes fake "fixed" history.
   - Fix: add "Cancel request" for Open records (the Cancelled filter already exists).
9. **A9 — P2 — Unit drawer "Out of order" form has no start date.** It has only Reason + "Expected back". There are still two maintenance forms with different fields (R3 #3/#5).
   - Fix: reuse the Add maintenance form (from / until) in the unit drawer.
10. **A10 — P2 — Dashboard: "Arriving today" shows Room "—", and "Room revenue tonight" uses the booking total.**
    - The NAZMUL booking is on RB305, but API bookings have `room_ids:[]`, `room_id:null`.
    - Revenue shows ৳12,580 labelled "Nightly rate"; the rate is ৳12,500.
    - Fix: read the unit from the accommodation assignment, and use the room charge only.
11. **A11 — P2 — Unit names differ between screens.** "MAIN-F1-R101" on New booking, Walk-in and the booking page; "R101" on Accommodation and Housekeeping.
    - Fix: show the door number (R101) and keep the location code as a small secondary label.
12. **A12 — P2 (check) — "Dinner included" on Standard Double is not shown in the booking.** The Meals step and Review show "No meals or services".
    - Fix: show included meals on the booking summary, so staff and guest know dinner is part of the rate.
13. **A13 — P2 — Setup capacity labels and "draft" wording.**
    - The capacity card counts the 10 existing rooms as "Existing Rooms 0 · New units 10".
    - "version 2 · draft" sits next to "Nothing left to finish" and "Selling: on", which reads like something is unfinished.
    - Fix: label the 10 rooms as rooms in use, and replace "draft" with "Live".

Counts: P1 = A1, A2, A5 (3). P2 = A3, A4, A6–A13 (10). No P0 found in this area.
