# Services + Cashbox + Messaging + Settings/global text — setup + test 30 Nov 2026

Property "Bingi By" (HTL-000053) on https://hms.bingi.app, owner NAZMUL, Ultra trial. Tested 12:15–12:35 in my own browser tab, which is now closed.

## Summary
- **Set up:** 4 service categories, 4 catalog services, 3 service orders (cash, charged to a booking, collect later), the cashbox opened with a ৳500 float, and 1 draft discount campaign.
- **Works:** A cash service sale posts to the Cashbox straight away (drawer went ৳500 → ৳580). "Charge to booking" adds to the booking total (৳12,500 → ৳12,580). "Collect later" now exists and works. A campaign saved as draft stays Draft after a reload. All 20 sidebar labels now match the page headers. Message credits match Finance (৳0).
- **Worst problems:**
  - Booking Details shows check-in and check-out dates one day off (P1).
  - Messages are skipped as "turned off in Communication Center" while the page says "34 of 34 automatic messages on" (P1).
  - Number formats are still mixed: OSO-2026-000002 vs WBK-53-2026-0001 vs FO-53-2026-0001.
  - The browser tab title never names the page, and it switches between "BINGI" and "BINGI | Hotel Management".
- **Counts:** P0 0 · P1 2 · P2 9.

## Setup done
| What | Name / ID | Details |
|---|---|---|
| Category | QA 30Nov Laundry | dept Housekeeping |
| Category | QA 30Nov Airport pickup | dept Transport |
| Category | QA 30Nov Spa | dept Wellness |
| Category | QA 30Nov Tour | dept Tours |
| Service (id 14) | QA 30Nov Shirt wash | ৳80 per item. There is no "per piece" unit, so "per item" was used. |
| Service (id 15) | QA 30Nov Airport pickup | ৳1,500 per trip |
| Service (id 16) | QA 30Nov 60 min massage | ৳3,000 per service, 60 minutes |
| Service (id 17) | QA 30Nov Half-day city tour | ৳2,500 per service, 4 hours |
| Cashbox | Main Cashbox 30 Nov 2026 | opened 12:21 PM, float ৳500, ref CB-2026-000029. **Left open, not closed.** |
| Service order | OSO-2026-000002 | cash sale ৳80, guest "QA 30Nov Walkin" |
| Service order | OSO-2026-000003 | ৳80 charged to booking WBK-53-2026-0001 (NAZMUL, RB305). This changes that booking's total for other agents. |
| Service order | OSO-2026-000004 | Airport pickup ৳1,500, Collect later, guest "QA 30Nov Collect later" |
| Campaign | QA 30Nov draft | Automatic deal, 10% off, all rooms, 10–20 Dec 2026, Draft, **not published** |

What the service form needs:
- **Required:** only Service Name ("Enter the service name.") and Unit price ("Enter a unit price of 0 or more.").
- **Optional:** Category (default "No category"), Duration, Description, Image, Department, Resource, Vendor.
- **Price units:** per service / per hour / per person / per trip / per day / per item.
- **Duration units:** minutes / hours / days.
- **Tax:** the "Add service charge and VAT" checkbox is ticked by default and shows "Now 0% service charge and 0% VAT". The rates are set in Setup › Charges & roles, where all three fields are 0.

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Add 4 categories (Setup › Add Category) | Saved | All 4 listed with their department and "0 active" | PASS | Toast "Service category saved." |
| 2 | Save an empty Add Service form | Field errors | "Enter the service name." and "Enter a unit price of 0 or more." | PASS | Form errors |
| 3 | Add 4 services | Listed with the right price, unit and duration | Catalog: "৳80 per item", "৳1,500 per trip", "60 minutes ৳3,000 per service", "4 hours ৳2,500 per service", "4 active services" | PASS | Catalog page text |
| 4 | Duration field width | Readable | The duration number box is about 20 px wide, so the typed "60" can't be seen | FAIL (P2) | Zoom screenshot of the Price block |
| 5 | Cash sale with the cashbox not open | Blocked, with a clear reason | Save gives "Order not confirmed · Open today's cashbox before recording a cash service payment." But before saving, the form says "Cash posts to today's open Cashbox." with no warning that it is closed | PASS, UX P2 | Dialog text |
| 6 | Open cashbox with ৳500 float | Open | "Main Cashbox is open for 30 Nov 2026 · opened 30 Nov 2026, 12:21 PM", ৳500 | PASS | Cashbox Today |
| 7 | Cash sale of ৳80 (Pay now, Cash) | Movement appears and drawer goes up by ৳80 | Drawer "৳580". Movement "30 Nov 2026, 12:22 PM · Other service cash sale · OSO-2026-000002 · Cash +৳80 · ৳580" | PASS | Cashbox Today + Movements |
| 8 | Order number of the first order | OSO-…000001 | The first saved order is **OSO-2026-000002**. There is no 000001, so the cash sale rejected in step 5 probably used up a number | FAIL (P2) | Orders list: 000002, 000003, 000004 only |
| 9 | Charge to booking (WBK-53-2026-0001) | Added to the booking bill | Booking total ৳12,500 → **৳12,580**, due ৳12,580. Orders shows "On booking ৳80". Booking Details has no line breakdown, and I did not open the invoice PDF (it is a download) | PASS (total). Line item NOT TESTED | Bookings list + Booking Details "TOTAL AMOUNT ৳12,580" |
| 10 | Booking search in the order form | Same date format as other screens | "01798119729 · 2026-11-30 to 2026-12-01" (ISO dates) | FAIL (P2) | Search dropdown |
| 11 | "Collect later" option | Present and working | Present. OSO-2026-000004 shows "To collect ৳1,500" and the banner "1 desk sale saved as Collect later · ৳1,500 owed" | PASS | Orders page |
| 12 | Booking Details stay dates | Same dates in both places | "CHECK-IN 30 Nov 2026 / **2026-11-29**", "CHECK-OUT 1 Dec 2026 / **2026-11-30**". The second date is one day early (timezone bug) | FAIL (P1) | Booking Details text |
| 13 | Booking source label | One label | List says "Walk-in", Details says "SOURCE Manual · HMS / Reception" | FAIL (P2) | Bookings list vs Details |
| 14 | Cashbox date and money format | One format | Today and Movements both show "30 Nov 2026, 12:21 PM" and "৳" amounts. I read the page twice, about 4 s apart, and nothing changed. The date picker shows "30/11/2026" (native input) | PASS (mostly) | Cashbox pages |
| 15 | Cashbox open/close shift | Inspect only | Buttons "Cash in / Cash out / Close day" are shown. **Close day was not clicked** | NOT TESTED: rules say don't close | — |
| 16 | Messaging credits vs Finance | Same numbers | Messaging: "SMS credits 498 · 498/500 from plan", "2 SMS sent · all within free credits", "Deducted in Finance (all time): ৳0". Finance: "SMS & email cost (all time) ৳0", "No ledger entries yet" | PASS | Messaging Overview/Credits, Finance Overview |
| 17 | Credit overage charge | ৳0.20 email / ৳0.50 SMS charged only after the credits run out | Can't reach that state (3,000 email and 500 SMS free credits) | NOT TESTED: credits not exhausted | Credits tab text |
| 18 | Messages "on" vs skipped | Consistent | Overview: "34 of 34 automatic messages on". History: 12 skipped (restaurant team alerts Order Received / Preparing / Food Ready / Delivered) with "This SMS/email is turned off in Communication Center." The Automatic messages tab lists only the "to guest" versions of these, so there is no control for the team versions | FAIL (P1) | History tab |
| 19 | Owner email | Delivers | 2 failed: "550 … could not deliver mail to nazmul2@gmal.com". The owner's email has a typo ("gmal") | Data issue (owner to fix) | History tab |
| 20 | Campaign Save draft (future dates) | Stays Draft | "QA 30Nov draft · Draft · 10% off · Dec 10 – Dec 20". Still Draft after a reload. Scheduled 0 | PASS | Rates & Discounts › Discounts |
| 21 | Campaign dates format | "10 Dec 2026" style | "Dec 10 – Dec 20" (month first, no year) | FAIL (P2) | Campaign card |
| 22 | Campaign price preview | Only sellable types | Includes "QA 30Nov Deluxe Suite: ৳8,000 → ৳7,200" (0 rooms, "Waiting for BinGi approval") | Minor (P2) | New campaign drawer |
| 23 | Sidebar label vs page header (20 pages, first read and again ~4–5 s later) | Same, no change | All 20 match, and none changed during load (table below) | PASS | Header zoom captures |
| 24 | Browser tab title | Names the page | Always generic. "BINGI | Hotel Management" after a full load, "BINGI" after moving inside the app (e.g. Services, Plan & Billing, Settings › channels) | FAIL (P2) | tabs_context titles |
| 25 | Settings › Website & channels | No raw keys or debug text, honest status | Honest: "Not published", Marketplace "Paused", OTAs "Request to BinGi … BinGi does not exchange data with OTAs". iCal lists internal codes "Room MAIN-B3-RB301", "MAIN-F1-R101" instead of the unit numbers staff use (RB301) | PASS, P2 for raw codes | Page text |
| 26 | Plan & Billing | Correct plan and maths | "BinGi Ultra · Free trial · 7 days left · ৳116 per room / month · 12 months · Trial ends 7 Dec 2026 · ৳13,920 every 12 months · Rooms billed 10 · 10 in use · Booking fees Marketplace 4% · Website 0.5% · Walk-in 0%". 116 × 10 × 12 = 13,920 ✓ | PASS | Page text |
| 27 | Settings checklist vs Plan & Billing | Consistent | Checklist: "Who gets BinGi bills — not set up". Plan & Billing: "Bills go to NAZMUL" | FAIL (P2) | Settings Overview vs Plan & Billing |
| 28 | Old module name in text | New names | Cashbox source label "Other Service". Skip reason "turned off in Communication Center". Page is "Messaging" | FAIL (P2) | Cashbox Today, Messaging History |
| 29 | Services Setup ↔ Messaging tabs | Tab click switches | On Messaging, opening the URL `?tab=automatic` shows Overview, and clicking "Automatic messages" then did nothing. From a clean URL the click works (`?tab=auto`) | Minor (P2) | Screenshots |

Sidebar label | page header | browser title (step 23–24):
| Sidebar | Header | Browser title |
|---|---|---|
| Dashboard | Good afternoon, NAZMUL (breadcrumb "Dashboard") | BINGI | Hotel Management |
| Bookings | Bookings | BINGI | Hotel Management |
| Accommodation | Accommodation | BINGI | Hotel Management |
| Housekeeping | Housekeeping | BINGI | Hotel Management |
| Guests | Guests | BINGI | Hotel Management |
| Chat | Chat | BINGI | Hotel Management |
| Restaurant & Bar | Restaurant & Bar | BINGI | Hotel Management |
| Team & HR | Team & HR | BINGI | Hotel Management |
| Inventory | Inventory | BINGI | Hotel Management |
| Services | Services | BINGI (BINGI | Hotel Management on a full load) |
| Rates & Discounts | Rates & Discounts | BINGI / BINGI | Hotel Management |
| Payments | Payments | BINGI | Hotel Management |
| Cashbox | Cashbox | BINGI | Hotel Management |
| Finance | Finance | BINGI | Hotel Management |
| Expenses | Expenses | BINGI | Hotel Management |
| Plan & Billing | Plan & Billing | BINGI | Hotel Management (BINGI when reached from Settings) |
| Reports | Reports | BINGI | Hotel Management |
| Messaging | Messaging | BINGI | Hotel Management |
| Website | Website (breadcrumb "Website › Overview") | BINGI | Hotel Management |
| Settings | Settings | BINGI | Hotel Management |

Number formats (step 6 of the task):
- Booking: `WBK-53-2026-0001`, `WBK-53-2026-0002` (property id in the number, 4 digits)
- Restaurant: `FO-53-2026-0001` (from Settings › Recent changes)
- Service: `OSO-2026-000002`… (old format: no property id, 6 digits)
- Cashbox: `CB-2026-000029`. Old format. This is a new property, but the first cashbox entry is already 000029, so the counter looks global or shared.

## R3 items retest
| R3 # | Item | Status | Evidence |
|---|---|---|---|
| 7 | Campaign "Save draft" stays Draft | FIXED | "QA 30Nov draft · Draft", still Draft after a reload, Scheduled 0 |
| 9 | Service cash sale goes to the cashbox | FIXED | ৳500 → ৳580, movement OSO-2026-000002 +৳80 |
| 10 | Email/SMS credit vs Finance charge | FIXED for the free-credit case | SMS 498/500 after 2 sent, Finance ৳0, "all within free credits". The overage path is NOT TESTED |
| 11 | Service "Collect later" (#69) | FIXED | Option is there. OSO-2026-000004 "To collect ৳1,500" |
| 12 | Sidebar names vs old names (#98/#133) | PARTLY | All 20 page headers now match the sidebar. Old names remain in body text: "Other Service" (Cashbox), "Communication Center" (Messaging skip reason) |
| 13 | Page header vs title (#133) | PARTLY | Headers fixed (Restaurant & Bar header = sidebar, Services header = "Services"). The browser title is still generic ("BINGI" / "BINGI | Hotel Management") and changes with the type of navigation |
| 14 | One date format (#95/#212) | PARTLY | Cashbox is consistent now ("30 Nov 2026, 12:21 PM"; no jump seen in two reads ~4 s apart). Elsewhere: ISO "2026-11-30 to 2026-12-01" (order booking search, Booking Details), "Dec 10 – Dec 20" (campaigns), and Booking Details shows dates one day early |
| 15 | One money format (#185/#211) | FIXED in my area | Cashbox, Services, Bookings, Messaging, Finance and Plan all use "৳12,580" style. No "Tk." or "BDT" seen |
| 16 | One number format (#106/#135) | NOT FIXED | Bookings and restaurant use `XX-53-2026-0001`. Service orders `OSO-2026-000002` and cashbox `CB-2026-000029` still use the old format |
| 17 | Settings › Website & channels | FIXED (still OK) | Page loads, honest OTA text |

## Bugs
1. **P1: Booking Details stay dates are one day early.**
   - Steps: Bookings › WBK-53-2026-0001 › View details › Stay details.
   - Evidence: "CHECK-IN 30 Nov 2026 / 2026-11-29", "CHECK-OUT 1 Dec 2026 / 2026-11-30". The unit line says "2026-11-30 – 2026-12-01".
   - Fix: format the date-only string without converting it to UTC (treat it as a local Asia/Dhaka date).
2. **P1: Automatic messages are skipped while the page says all are on.**
   - Steps: Messaging › Overview shows "34 of 34 automatic messages on". Then History.
   - Evidence: 12 restaurant team alerts were "Skipped · This SMS/email is turned off in Communication Center." The Automatic messages tab has no row for these team versions.
   - Fix: either list the team restaurant alerts in Automatic messages with toggles, or leave them out of the "skipped" count and the "34 of 34" claim.
3. **P2: Service order number skipped after a rejected save.**
   - Steps: Pay now / Cash with the cashbox closed → "Order not confirmed". Open the cashbox, then save.
   - Evidence: the first order is OSO-2026-000002, and 000001 does not exist.
   - Fix: give the number out only after the order is committed.
4. **P2: Mixed number formats.**
   - Evidence: OSO-2026-000002 and CB-2026-000029 vs WBK-53-2026-0001 and FO-53-2026-0001. The cashbox counter starts at 000029 on a new property.
   - Fix: move OSO and CB to the per-property `XX-<property>-<year>-<seq>` format.
5. **P2: Cash-sale form doesn't warn that the cashbox is closed.**
   - Evidence: the info box says "Cash posts to today's open Cashbox." even when none is open. You only see the error after Save.
   - Fix: when it is closed, show "Cashbox is not open — open it first" with a link to it.
6. **P2: Duration input in Add Service is too narrow.** The number can't be seen (about 20 px box).
   - Fix: give the input a minimum width of about 64 px.
7. **P2: Browser tab title is generic and changes.**
   - Evidence: "BINGI" vs "BINGI | Hotel Management" on every page.
   - Fix: set `<title>` to "<Sidebar label> · BinGi HMS" on every route.
8. **P2: Date formats still mixed outside Cashbox.**
   - Evidence: "2026-11-30 to 2026-12-01" (service order booking search, Booking Details unit line) and "Dec 10 – Dec 20" (campaign card).
   - Fix: use the shared "10 Dec 2026" formatter.
9. **P2: Old module names in body text.**
   - Evidence: Cashbox "Other Service" and "Other service cash sale". Messaging History "turned off in Communication Center".
   - Fix: rename them to "Services" and "Messaging".
10. **P2: Booking source label differs.** The list says "Walk-in", Details says "Manual · HMS / Reception".
    - Fix: use one source label.
11. **P2: Settings checklist contradicts Plan & Billing.**
    - Evidence: "Who gets BinGi bills — not set up" vs "Bills go to NAZMUL".
    - Fix: base the checklist item on the same billing-contact field.
12. **P2 (minor): Settings › Website & channels iCal shows internal unit codes** ("Room MAIN-B3-RB301").
    - Fix: show the unit number (RB301) and put the code in a tooltip.

Note for the owner (not a bug): the owner email is stored as "nazmul2@gmal.com" (typo). Every email to it fails with 550.
