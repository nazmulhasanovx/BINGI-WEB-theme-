# Super Admin — setup + test 30 Nov 2026

Agent D. https://superadmin.bingi.app, 12:16–12:41 Dhaka time. Read-only except for one allowed approval. I did not use "Open HMS as this hotel" and changed no plan, module, price or setting.
I read the HMS sidebar, Plan & Billing and Messaging in my own tab with the owner session, read-only, to compare them with Super Admin.
API calls with the page token were blocked by the tool's permission check, so the evidence below is on-screen text plus API names from `performance` entries.

## Summary
- **Set up:** I approved category **"QA 30Nov Deluxe Suite"** for Bingi By (HTL-000053) at about 12:33. This is the only change I made.
- **What works:** Bingi By has HMS selling **On** and its accommodation setup is clean: 10/10 units published, no draft. Adding the QA category did **not** turn selling off. All 39 modules are on for both hotels. Change history is readable and shows when selling changed and who changed it.
- **R3 P0 "Selling: off" cause found:** in Hotel Noorjahan's Change history, **Version 3 (29/11 11:32, actor 178 = hotel side)** added the whole-unit type "Villa" and switched **Selling from Enabled to Disabled** in the same save. Selling is still Off now: "Selling is paused. Resume it to accept new bookings." 2 categories there are still "To approve".
- **Worst problems:**
  - Pending accommodation categories do **not** appear in the global queues. Approvals › Accommodation reviews shows 0 and Rooms › Room approvals shows "0 waiting", even while Noorjahan has 2 pending and Bingi By had 1.
  - Super Admin shows Bingi By's SMS as **"-2 credits"**, while HMS shows 498/500.
  - The KYC page says "Verified / all required documents verified", but trade licence and business registration are "Not Provided".
  - The Super Admin home page needs about **24 s** to load, because `super-admin/hotels` is slow.
- **Counts:** P0 1 · P1 6 · P2 9

## Setup done
| What | Hotel | Result |
|---|---|---|
| Approved category "QA 30Nov Deluxe Suite" (Room · 0 units · 3 guests · BDT 8,000/night) through the hotel's Rooms tab, then the "Approve category" dialog | Bingi By HTL-000053 | Status changed "To approve" → "Approved"; header "0 To approve · Nothing waiting". HMS selling stayed On. |

I rejected and deleted nothing. I did not touch Noorjahan's 2 pending items (they belong to another hotel).

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Find Bingi By in Hotels | Listed | "Bingi By · HTL-000053 · Resort · Faridpur City · Ultra · On trial · Ends 07 Dec 2026 · 10 · Verified · Not requested · 6/6" | PASS | /hotels list |
| 2 | Bingi By plan and trial | Ultra trial | "Ultra · On trial · ends 07 Dec 2026"; Subscription SUB-2026-000023; "Billing type Yearly"; "Setup fee status Pending"; "Monthly fee —" | PASS (labels: see bug 11) | Overview, Plan & billing |
| 3 | Bingi By room package | Shown | Plan tab: "Room package 10 rooms · up to 10 rooms"; Rooms tab: "10 / 10 Room capacity · 0 left on plan" | PASS | Plan & billing, Rooms tab |
| 4 | Bingi By modules | Ultra = all | "Modules · 39 of 39 on" plus "Full access"; DOM shows 39 switches, 39 on | PASS | Modules tab |
| 5 | Bingi By KYC | Verified with documents | "KYC Verified · All required documents have been verified". Owner identity "Submitted"; Trade licence, Business registration and TIN/VAT "Not Provided"; "Reviewed by: Not available in current record" | FAIL (bug 4) | KYC tab |
| 6 | Bingi By marketplace and website | Status shown | Marketplace "Not Requested"; Website /bingi-by; Domain "Not Configured"; Booking website, Visibility and Online booking "Unavailable"; channels "No channel data"; OTA "Coming soon" | PASS (data) | Website & channels |
| 7 | Bingi By selling | Selling on | Rooms tab: "HMS bookings On · Website bookings Off · Staff can book 10 published units." History V2 12:05:40 "HMS selling enabled · Category approved by Superadmin. Selling Before: Disabled After: Enabled" | PASS | Rooms tab › Change history |
| 8 | Hotel Noorjahan HTL-000052 record | Shown | "Ultra · Paying · renews 28 Aug 2027 · KYC verified · Marketplace: not requested"; SUB-2026-000022 "Active"; Billing type "Monthly"; Setup fee "Waived"; Billed rooms 17; Rooms tab "4 published · 9 in draft · 4 / 17 capacity · 13 left"; 6 categories, 2 "To approve" (Private Villa 8 units, QAN-B Test Suite 1 unit); 39/39 modules on; Website /hotel-noorjahan, Domain Not Configured, Booking website Unavailable | INFO (bugs 6, 9) | Hotel 360 tabs |
| 9 | Noorjahan selling | — | "HMS bookings Off · Website bookings Off · Selling is paused. Resume it to accept new bookings." | FAIL (P0, bug 1) | Rooms tab |
| 10 | Approval queue at start (12:21) | Bingi By item visible if pending | Accommodation reviews: "0 matching requests", all statuses 0. Room approvals: "Review 0 waiting", 33 room types, all Approved (legacy list, no Bingi By or Noorjahan rows). Bingi By Rooms tab: "0 To approve". Noorjahan Rooms tab: "2 To approve" | FAIL (bug 2) | /accommodation-reviews, /rooms, hotel tabs |
| 11 | Approval queue recheck (12:31) | QA item visible in queue | Bingi By Rooms tab: "QA 30Nov Deluxe Suite · Room · 0 units · 3 guests · BDT 8,000 / night · To approve". Global Accommodation reviews: "0 matching requests"; Room approvals: "0 waiting", no "QA 30Nov" text | FAIL (bug 2) | same pages |
| 12 | Approve QA item (allowed) | Approved, selling not broken | Dialog "Approve QA 30Nov Deluxe Suite? Published units in this category go on sale automatically once safety checks pass. Unpublished units stay in draft." → "Approve category" → "Approved", HMS bookings still On, no new config version | PASS | Rooms tab |
| 13 | Final recheck (12:40) | — | Bingi By: 2 categories, 0 to approve, 10/10 units, selling On. No other new item | PASS | Rooms tab |
| 14 | HMS sidebar vs Super Admin modules (Bingi By) | Match | HMS sidebar: Dashboard, Bookings, Accommodation, Housekeeping, Guests, Chat, Restaurant & Bar, Team & HR, Inventory, Services, Rates & Discounts, Payments, Cashbox, Finance, Expenses, Plan & Billing, Reports, Messaging, Website, Settings. Every gated item maps to a Super Admin module that is on (Meals/POS/Kitchen/Tables → Restaurant & Bar; Other Services → Services; Staff Management → Team & HR; Operations/Expenses → Expenses; Public Website → Website). **Messaging has no Super Admin module** (no "Communication/Messaging" among the 39). Names differ (Meals vs Restaurant & Bar, Other Services vs Services, Staff Management vs Team & HR) | PARTLY (bug 13) | SA Modules tab, HMS nav links |
| 15 | Restaurant & Bar, Services, Messaging on Ultra trial | Enabled | Restaurant group (Meals, POS, Kitchen, Restaurant Tables & QR) on; Other Services on; Messaging is not a module but appears in the HMS sidebar | PASS / see 14 | Modules tab |
| 16 | Bingi By credits | Same in SA and HMS | SA Website & channels › "Guest payment connectivity": "Sms -2 credits". HMS Messaging: "Email credits 3,000 · 3,000/3,000 from plan", "SMS credits 498 · 498/500 from plan", "Cost this month ৳0", "Deducted in Finance (all time): ৳0" | FAIL (bug 3) | SA channels tab, HMS /dashboard/communication |
| 17 | Bingi By charges | None on trial | Plan › Invoices: "No invoice records loaded." Outstanding "Not available". HMS: "No bills yet. The first one comes on 7 Dec 2026", "৳13,920 every 12 months" | PASS | Plan & billing |
| 18 | Delivery log for Bingi By | Sends logged | /communication-history: SMS "Kyc Submitted" 11:50:59 Sent BDT 0.00; SMS "Kyc Approved" 12:03:56 Sent BDT 0.00; both emails **Failed**: "550 … could not deliver mail to nazmul2@gmal.com. The account or domain may not exist"; Restaurant Order Received/Preparing emails and SMS "Skipped · This SMS/email is turned off in Communication Center" | INFO (bugs 5, 12) | Communication › History |
| 19 | Noorjahan charges (R3 #10 BDT 0.20) | Visible | Invoices: SIN-2026-000014 and SIN-2026-000013, "Subscription Period BDT 11,425 Void 28 Nov 2026". Channels tab: "Communication credits · No credit activity". The BDT 0.20 email charge does **not** appear in Super Admin. The log search box did not filter on Enter (still showed several hotels) | NOT TESTED fully: log filter did not apply | Plan & billing, channels tab |
| 20 | SA Home load | < 3 s | "Loading the platform queues" with every KPI "—" after 8 s. `super-admin/hotels` 200 in **23,967 ms**. When it loaded: "Hotels on BinGi 47" (Hotels page says "37 hotels"); "MRR (this month) BDT 18,66,526.14 · Confirmed bookings" | FAIL (bugs 7, 8) | performance entries, Home text |

## R3 items retest (Super Admin side)
| R3 item | Status | Evidence |
|---|---|---|
| New P0 "Version 4 · draft · Selling: off" (Noorjahan) | **NOT FIXED**, cause found | Change history: V3 29/11 11:32 actor 178, "Whole-unit types Room → Room, Villa" **and** "Selling Before: Enabled After: Disabled". V4 18:08 added Apartment; selling stayed off. Rooms tab today: "HMS bookings Off … Selling is paused". The flag is per hotel (Rooms tab › Selling, "Resume selling"). The only Super Admin approvals pending are Private Villa and QAN-B Test Suite, both "To approve". **No pending version or accommodation review request exists** (Accommodation reviews = 0). So the block is the per-hotel selling flag, which turns off automatically when a new whole-unit type is added and is not turned back on afterwards. Approving the 2 categories may not turn it back on (on Bingi By, V2 "HMS selling enabled · Category approved by Superadmin" happened only for the first approval). I did not press "Resume selling" (another hotel; not allowed) |
| Same pattern on Bingi By today? | **Not triggered** | Adding "QA 30Nov Deluxe Suite" under the existing type Room created no new version, and selling stayed On before and after approval |
| #1 New booking blocked (`selling_enabled: false`) | Noorjahan **NOT FIXED** (selling Off). Bingi By selling On | as above |
| #7/#10 Email/SMS credit and BDT 0.20 charge | **NOT FIXED / unclear** | Noorjahan in Super Admin: "No credit activity", and no 0.20 charge is visible. Bingi By: Super Admin "-2 credits" vs HMS 498/500 |
| Truth: "Paying" label | **New issue** | Noorjahan is listed as "Paying", but both subscription invoices are "Void" and no payment record exists |

## Bugs
1. **P0 — Adding a new accommodation type turns selling off for the whole property, and it stays off.**
   - **Steps:** Super Admin › Hotels › Hotel Noorjahan › Rooms › Change history.
   - **Evidence:** V3 "Room → Room, Villa" with "Selling Enabled → Disabled" (actor 178, 29/11 11:32). The Selling card now says "HMS bookings Off … Selling is paused". The 4 published, approved units cannot be sold.
   - **Fix:** a new type or category should only stay unsellable itself; never switch off property-wide selling for published, approved units.
2. **P1 — Pending accommodation categories are missing from the global approval queues.**
   - **Steps:** While Bingi By showed "QA 30Nov Deluxe Suite · To approve" and Noorjahan showed 2 "To approve", open Approvals › Accommodation reviews ("0 matching requests", all statuses 0) and Rooms › Room approvals ("Review 0 waiting").
   - **Why it matters:** a platform admin will never find these items unless they open each hotel.
   - **Fix:** list category approvals (new accommodation model) in Room approvals or Accommodation reviews, and add them to the Home "Open approvals" count.
3. **P1 — The SMS credit figure in Super Admin is wrong and in the wrong place.**
   - **Evidence:** Bingi By › Website & channels › "Guest payment connectivity" shows "Sms -2 credits". HMS shows "SMS credits 498 · 498/500 from plan". The 2 sent SMS show cost BDT 0.00.
   - **Fix:** show the plan balance (498/500) plus used (2) under a "Communication credits" heading, not under payment connectivity. "Sms" is a raw label.
4. **P1 — The KYC status contradicts the documents.**
   - **Evidence:** Bingi By KYC says "KYC Verified · All required documents have been verified", but Trade licence and Business registration are "Not Provided". The same page says "Approval requires verified identity, trade-license, and business-registration information." "Reviewed by: Not available in current record."
   - **Fix:** block approval or show "Verified (partial)", and always record the reviewer.
5. **P1 — Owner emails fail silently.**
   - **Evidence:** every Bingi By owner email failed: "550 … nazmul2@gmal.com … domain may not exist" (KYC Submitted and KYC Approved). Nothing on the hotel page warns about it.
   - **Fix:** check the email domain at sign-up and show a "bounced email" alert on Hotel Overview.
6. **P1 — Noorjahan's "Paying" label has no payment behind it.**
   - **Evidence:** Hotels list and header say "Paying · renews 28 Aug 2027". Billing type is "Monthly", but the next bill is 9 months away. Both invoices SIN-2026-000013/14 are "Void", and there is no payment record.
   - **Fix:** derive "Paying" from a paid invoice, or label it "Active (manual)".
7. **P1 — Super Admin Home is slow.**
   - **Evidence:** every KPI shows "—" ("Loading the platform queues") for more than 8 s. `api/super-admin/hotels` took 23,967 ms (200).
   - **Fix:** use a lightweight counts endpoint, or paginate.
8. **P2 — Home numbers do not match other pages.**
   - "Hotels on BinGi 47" vs Hotels page "37 hotels".
   - "KYC review 10" vs 12 items "To review" in the KYC queue.
   - "MRR (this month) BDT 18,66,526.14" is subtitled "Confirmed bookings". That is booking value, not subscription MRR, and only 1 hotel is paying.
   - **Fix:** rename the tile and use one source for counts.
9. **P2 — Billing labels on Bingi By contradict each other.** "Billing type Yearly" but "Monthly renewal 07 Dec 2026" and "Monthly fee —". **Fix:** use "Renewal" and show "৳13,920 / year" (the HMS figure).
10. **P2 — Plan mismatch inside one page.** Bingi By › Usage & health › Platform identifiers says "Plan **Starter**", while the header and subscription say Ultra. **Fix:** read the plan from the subscription.
11. **P2 — Raw JSON on Usage & health.** Owner Info, Hotel Profile, Location, Contact, Onboarding Profile, Accommodation Setup Preferences and Policies are shown as raw `{"mobile_number":…}` JSON. **Fix:** show them as label/value rows.
12. **P2 — Inconsistent message state.** HMS says "34 of 34 automatic messages on", but the log shows Restaurant Order Received/Preparing as "Skipped · turned off in Communication Center". **Fix:** count every trigger, or show which ones are off.
13. **P2 — Module names differ between Super Admin and HMS.**
    - Super Admin "Meals / Other Services / Staff Management / Operations" vs HMS "Restaurant & Bar / Services / Team & HR / Expenses".
    - Messaging has no module switch, so it cannot be turned on or off per hotel.
    - **Fix:** use the same names in both, and add a Messaging module or label it "always on".
14. **P2 — Date formats are mixed in Super Admin.** "11/30/2026, 12:23:54 PM" (Delivery log), "30/11/2026, 12:05:40" (Change history), "30 Nov 2026" (elsewhere). **Fix:** use one format, "30 Nov 2026, 12:23".
15. **P2 — Raw enums.** Email templates show category tags "authentication", "check_in", "check_out", "booking", plus "Bookings" with a capital, so there are two names for one group. Events are shown as "Kyc Approved" / "Kyc Submitted" (should be "KYC"). **Fix:** use display labels.
16. **P2 — Unclear actor and search.**
    - Bingi By history shows **Actor 194** both for "Configuration created" and for "Category approved by Superadmin". For Noorjahan the Super Admin approval was Actor 7. Please check whether owner and approver are being recorded wrongly.
    - The Delivery log search box did not filter on Enter.
    - **Fix:** show actor names, and apply the search on Enter.

## Notes for lead
- **Capacity:** Bingi By is at **10/10 room capacity, 0 left**. "QA 30Nov Deluxe Suite" has 0 units. Adding units to it will probably need a bigger room package: "BLOCKED: needs payment" for the other agents, unless they reuse existing units.
- **Owner email:** the owner email on record is `nazmul2@gmal.com` (probably a typo of gmail). All owner emails bounce.
- **Map location:** Bingi By's map coordinates are 23.781, 90.405 (Dhaka), while the address is "Kolatoli" and the city is Faridpur. This is a data quality issue.
