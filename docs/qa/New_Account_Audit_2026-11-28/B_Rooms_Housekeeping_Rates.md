# B Rooms, Housekeeping, Rates — module audit 28 Nov 2026 (new account)

Tester: QA agent B · https://hms.bingi.app · HTL-000052 "Hotel Noorjahan" · plan BinGi Ultra (active) · owner "Kawsar Alam" · business date 2026-11-28 · Chrome 1568 px.
STATUS: FINAL (2 sessions: 18:15-18:50 and 20:15-20:30 Dhaka time).

## Summary
- Works: one-page Add/Edit room type (Edit now prefilled), own unit codes, server quota guard (422 QUOTA_EXCEEDED), publish guard (409 CATEGORY_NOT_APPROVED) with a clear banner, archive draft (quota 6 -> 5), staff note, rate calendar custom night + min-stay + weekend default, campaign pause, duplicate-task guard, iCal sync list.
- Worst: (1) a DIRTY room is unsellable for every future date — proven 3 times, incl. before/after on Standard Double (1 free -> 0 right after check-out) for 3 Dec, 15 Dec and 10 Jan; right now the hotel can sell 1 of 4 rooms on any future night; (2) "Save draft" on a campaign creates a live Scheduled campaign (server ignores status "draft"); (3) "Add maintenance" room picker is empty on a new account; (4) campaigns cannot be limited to a room type ("No room types found", /api/discounts/rooms/available = []); (5) a new room type is dead (not sellable / cleanable / blockable) until BinGi approves, with no ETA or action.
- Count: P0 3 · P1 10 · P2 14.
- Blocked: everything needing a sellable own unit (OOO dates, 3 housekeeping life cycles, bookings, discount/coupon price maths, expired/overlap campaigns). My type stayed PENDING for 2+ hours; I did not change status or price of the 4 original units. No money recorded.
- Tester note (unintended result): my "Save draft" click on an all-rooms 10% deal for 1-7 Feb 2027 was saved by the server as SCHEDULED (this is bug B-RATE-P0-01). I paused it at once; it is Paused now, used 0. An explicit "Schedule" click had been refused by my safety check because all-rooms scope is outside my brief.

## Room / Accommodation

Start state: GET /api/accommodations/units = 4 published units (101201 Deluxe Room ৳3,500 · 101301 Family Room ৳4,000 · 101304 Standard Double ৳5,000 · 101308 Single Room ৳2,000). room_quota {max_rooms 17, used 4, remaining 13}. GET /api/rooms rooms.data = [] (new account is fully on the accommodations engine, no legacy rooms). VAT 5% + service 10% (guest pays = price x 1.15: 3,500 -> 4,025 OK, 4,000 -> 4,600 OK, 2,000 -> 2,300 OK, 5,000 -> 5,750 OK).

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Room types tab KPIs (first load 18:19): Total 4 · Available tonight 1 · Booked 0 · Out of order 0 | PARTLY | tonight API summary {available 4, booked 0, ooo 0}; 3 units housekeeping "dirty". Screen "available 1" = clean only; the 3 dirty rooms are in no tile (1+0+0 = 1 of 4) |
| Type card badge "Out of order" on Deluxe Room, Single Room, Standard Double | BUG (P1) | those units are available/dirty (pending check-out cleaning), maintenance null, "Out of order" KPI = 0 on the same page |
| Banner "Rooms in use: 4 · Package limit: 17 · 13 left" | OK | room_quota matches |
| Card price line "৳3,500 /night · ৳4,025 with service + VAT" | OK (old ROOM-P1-04 fixed here, VAT/service are set) | 3,500 x 1.15 |
| Add room type page (/rooms/new) first paint | BUG (P2) | ~3 s empty white panel with only "Done" before the list loads (no skeleton) |
| Add room type list | OK | 4 types "Approved", photos, amenities, floor + number, "Guest pays" |
| New room form (one page, 6 sections) | OK | Category presets fill bed/guests; Name, Bed, Adults/Children, Size, Price, Fri-Sat, Room numbers, Photos, Description, YouTube, Amenities, Meals |
| Fri-Sat toggle default | CHECK (P2) | turning it on prefilled 6,900 for base 6,000 = exactly the "guest pays" figure (base x 1.15). Looks like the tax-inclusive number leaked into a pre-tax field; the list then shows "Guest pays ৳6,900 / Fri-Sat ৳6,900" side by side (one is with tax, one without) |
| Fee table in form | CHECK | "Walk-in · you get ৳6,900 · Website −0.5% ৳6,866 · Marketplace −4% ৳6,624". 6,900 x 0.995 = 6,865.5 OK; 6,900 x 0.96 = 6,624 OK. "You get" includes the guest's VAT + service (not the hotel's income). Rates differ from the old-property dashboard (5% / 1% / 0.01%) |
| Number picker | OK / P2 | floors Ground-4 with "50 available" each although the package has 13 left; own code "QANB1" accepted; "+5 / +10 in a row" |
| Number picker click target shift | P2 | after adding an own code the chip grid re-flows under the cursor, the next click selected 101401 by accident |
| Section nav scroll-spy | P2 | left nav stays on "Photos & description" while Amenities and Meals are on screen |
| Save new type | OK | POST /api/accommodations/categories 201 (id 9ac0660f-…), POST /api/accommodations/units/batch 201 (QANB1 1790e66e-…, QANB2 24053f18-…), lifecycle draft |
| After save | PARTLY | card "Saved · waiting for BinGi approval" + "No photos yet"; text "New room types wait for BinGi approval. Until then their rooms stay as drafts and can't be booked." No ETA, no "request / contact" action, no notification promise |
| "Meals included" chip | P2 | shown although only breakfast is included (lunch/dinner "Not offered") |
| Edit type | OK (old ROOM-P1-02 FIXED) | "Edit QAN-B Test Suite" opens the same form fully prefilled |
| Room numbers tab | OK | strip Available 1 · Booked 0 · Needs cleaning 3 · OOO 0; "6 rooms in use · 2 draft (not bookable) · Package limit: 17"; drafts shown "Draft · not bookable" |
| Publish all drafts (2) | BLOCKED (expected) | confirm dialog, then POST /api/accommodations/units/{id}/publish 409 {"code":"CATEGORY_NOT_APPROVED"} x2; banner "0 published · 2 blocked — 2 blocked because its room type is waiting for BinGi approval: MAIN-F4-QANB1, MAIN-F4-QANB2" (clear) |
| Draft unit panel | PARTLY | Status, Tonight, Unit code, Door number, Location, Category, Sold as, Price ৳6,000 / ৳6,900 with service + VAT, staff note, Readiness / Unit history / Reservation schedule, Archive draft, Manage in Setup, Publish. Hint says "When published, it can go on sale automatically if your property is ready" — does not say the type is waiting for approval; "Publish" is offered although it can only fail. No Out-of-order control on a draft |
| Readiness details panel | BUG (P2, old ROOM-P1-09) | developer copy: "Canonical accommodation workflow — This unit and category are not legacy mapped", "draft · available · Version 1", "Saved lifecycle: draft" |
| Reservation schedule button (draft) | BUG (P2) | click does nothing while Readiness panel is open |
| Status filter on Room numbers | BUG (P2, old ROOM-P2-02) | 11 raw lowercase states: available, reserved, occupied, dirty, cleaning, inspection, maintenance, out of order, out of service, blocked, hold |
| Unsaved edit | CHECK (P2) | after a failed save + Close the card shows "Unsaved changes · Continue" (browser draft with 17 numbers kept) — good, but there is no "discard" on the card |
| Category API lifecycle | P2 | approved, sold types have lifecycle_status "draft" in GET /api/accommodations/categories (Deluxe Room: approval APPROVED, has_published_units true, lifecycle draft) |

### Quota (17)
| Step | Result | Evidence |
|---|---|---|
| Add 15 more numbers to my type (17 in type, 21 in property) | no client warning | picker "17 picked here · 35 available"; button "Save · 17 rooms" enabled |
| Save | server blocks | PUT category 200 then POST units/batch 422 {"code":"QUOTA_EXCEEDED", preview {can_create false, quota_exceeded true, requested_units 15, quota {max_units 17 …}}} |
| Message | OK / P2 | "Not saved: Your package does not allow this many rooms. Remove some numbers or choose a bigger package." — does not say how many are left (11) and has no link |
| Side effects | none | used_rooms stays 6; nothing extra created |
| Drafts count against the package | CHECK (P1 for product decision) | 2 unsellable drafts of an unapproved type use 2 of 17 ("6 rooms in use") |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Guest pays | price x 1.15 | 4,025 / 4,600 / 2,300 / 5,750 / 6,900 | MATCH |
| New type sellable after owner publishes | sellable, or clear approval path | PENDING; publish 409; not in New booking; not in HK task / maintenance pickers | BLOCKED by Super Admin approval |
| Old bug: price edit puts an approved type back to PENDING | must stay live | NOT TESTABLE: my type never got approved, and I must not change the 4 original prices | NOT TESTED |
| Quota | cannot exceed 17 | 422 QUOTA_EXCEEDED | MATCH (server); no client hint |
| Dirty vs out of order | separate | Room types card says "Out of order" for dirty rooms | WRONG |
| Available tonight | one definition | Rooms page 1 (clean only) vs tonight API 4 (incl. dirty) | PARTLY (old ROOM-P2-03) |

### UI/UX vs approved design
| Screen | Prototype | Live | Result |
|---|---|---|---|
| Room types | header, tabs, 4 KPI, search + filters, photo cards named by type | same; cards now named by type (old ROOM-P1-01 fixed on this account); wrong "Out of order" badge | PARTLY |
| Room numbers | status strip, floor groups, two-line chips | same; dirty unit shows "Not Ready · Cleaning / Needs cleaning" (occupancy line replaced); raw status filter | PARTLY |
| Add / Edit room type | one-page panel, Edit prefilled | one-page dialog with section nav + live summary; Edit prefilled | MATCH |
| Unit panel | status, code, location, price, OOO with Release | matches for published; draft has no approval explanation | PARTLY |

### Old issues status (old property -> this new account)
| ID | 28 Nov old property | New account |
|---|---|---|
| B-ROOM-P0-01 / NEW-ROOM-P0-01 price edit -> PENDING but still sold | open | NOT TESTABLE (see above). New here: PENDING type is correctly NOT sold and units stay drafts |
| B-ROOM-P1-01 phantom booked room | open | NOT REPRODUCIBLE HERE (no legacy rooms) |
| B-ROOM-P1-02 card "Out of order" on a dirty room | open | STILL THERE (3 cards) |
| B-ROOM-P2-01 legacy states flash | open | NOT REPRODUCIBLE HERE |
| B-ROOM-P2-02 dirty room in no KPI tile | open | STILL THERE (Room types tab) |
| B-ROOM-P2-03 units API lifecycle all draft | open | FIXED for units (published / draft correct); categories still "draft" |
| ROOM-P1-01 titles by bed type | open | FIXED |
| ROOM-P1-02 Edit opens add wizard | open | FIXED |
| ROOM-P1-03 "waiting approval" on live types | open | FIXED (4 Approved) |
| ROOM-P1-04 "with service + VAT" same price | open | FIXED (rates set) |
| ROOM-P1-09 developer copy | open | STILL THERE (Readiness details) |
| ROOM-P1-10 drafts in "rooms in use" | open | STILL THERE (6 in use incl. 2 drafts) |
| ROOM-P2-02 raw status filter | open | STILL THERE |
| ROOM-P2-05 "No photos yet" on types with photos | open | FIXED (shown only on my photo-less type) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| B-ROOM-P1-01 | New room type is dead until BinGi approves: cannot be sold, cleaned, blocked, or used in any picker; no ETA / request / status tracking | Add room type -> Save -> Publish all drafts | owner knows who approves, by when, and can chase; or auto-approve for paid plans | "Saved · waiting for BinGi approval"; publish 409 CATEGORY_NOT_APPROVED | show approval SLA + "Message BinGi" action + notify on approval; consider auto-approve |
| B-ROOM-P1-02 | Type card badge "Out of order" for rooms that only need cleaning | Rooms > Room types with a dirty unit | "Needs cleaning" | "Out of order" on 3 cards, while OOO KPI = 0 | badge from tonight.maintenance / block_reason, not from "not ready" |
| B-ROOM-P1-03 | Draft units of an unapproved type consume the package quota | create type with 2 units | pending drafts not counted, or said clearly | used_rooms 4 -> 6 | count published only, or explain |
| B-ROOM-P2-01 | Fri-Sat price pre-fills with the tax-inclusive figure (6,900 for base 6,000) | New room > toggle Fri-Sat | empty or = base | 6,900 | prefill base |
| B-ROOM-P2-02 | No client-side quota hint in number picker ("50 available" per floor, Save · 17 rooms) | Edit type > Change numbers | "11 left in your package", disable over-limit | only fails on save | pass room_quota to picker |
| B-ROOM-P2-03 | Draft unit panel offers "Publish" and says "can go on sale automatically" while type is PENDING | Room numbers > QANB2 | "Waiting for BinGi approval" | misleading hint | read category approval_status |
| B-ROOM-P2-04 | Developer copy in Readiness details | unit panel > Readiness details | staff wording | "Canonical accommodation workflow", "legacy mapped", "Version 1" | copy |
| B-ROOM-P2-05 | Raw lowercase status filter (11 states) | Room numbers | 4-5 human states | raw | copy |
| B-ROOM-P2-06 | Add room type page blank ~3 s; scroll-spy wrong; chip grid shifts under cursor; "Meals included" for breakfast only | /rooms/new | — | — | FE polish |

## Housekeeping

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Tasks tab KPIs (18:23): Pending 3 · Cleaning 0 · Awaiting inspection 0 · Ready rooms 0 | PARTLY | GET /api/housekeeping/tasks total 3 (101304 custom, 101308 check-out, 101201 check-out), all Pending/High. "Ready rooms 0" while 101301 was clean + free (Rooms said "Available tonight 1") |
| Sidebar badge | CHECK (P2) | "Housekeeping 3" at first; later no badge at all while 2 pending + 1 awaiting inspection; the badge also disappears in the collapsed-group sidebar mode |
| Task card title | P2 | "Unit MAIN-F3-101304" (full code) instead of the door number 101304 |
| Team now | OK | Jhony Depp "Free", QAN-E Rina Housekeeper "Free"; later "MAIN-F3-101304 waiting in…" (truncated) |
| Filters | OK | floors = Floor 2, Floor 3 only (real floors — old ghost floors NOT here); staff = Not assigned + 2 staff; Cards/List; History |
| Add cleaning task — room picker | BLOCKED for me | lists only the 4 published units; draft units QANB1/QANB2 are not offered |
| Duplicate guard | OK / P2 | choosing 101304: "Unit MAIN-F3-101304 already has an active check-out cleaning task. View existing task tsk_t0tk2gg8 · Awaiting inspection by Jhony Depp." Create disabled. Wording says "check-out cleaning" but the existing task is "Custom cleaning"; dev id shown |
| Cancel with data | OK / P2 | "Discard unsaved changes?" drawer; copy mentions "Images already uploaded" (generic) |
| Task drawer (101308, view only) | OK / P2 | steps 1 Assign… 2 Cleani… 3 Inspec… 4 Ready (labels truncated at 1568 px); Pending, Started "Not yet", Target 2:00 PM; Assigned to; priority greyed; Checklist 8 items; "Assign someone, then start cleaning."; Start disabled until assigned. No cancel/delete task action |
| Checklist tab | OK (view only) | template per type (Check-out / Stay-over / Custom), "Applies to All room types", 8 required items, Inspection required toggle, Add / Discard / Save. Not saved (shared setting) |
| Maintenance tab | OK empty state | Open 0 · In progress 0 · Rooms blocked 0; "No open maintenance." |
| **Add maintenance — Room picker** | **BUG (P0/P1)** | dropdown shows only a search box and "No options matched your search." — zero rooms on a new account (form reads legacy rooms; GET /api/rooms rooms.data = []). "Add maintenance" stays disabled => the main maintenance form cannot be used at all |
| "Unit maintenance" (second form) | WORKS as picker / UX BUG | lists the 4 published units (MAIN-F2-101201 · Deluxe Room …); fields differ from the first form: "Availability block: Out of service / Out of order" select, free-text "Assigned to", "Target completion". Two different forms for the same job; drafts not offered |
| OOO dates | GAP (P1) | both forms have only an end ("Back in service by" / "Target completion"); no start date => a future-dated block (e.g. renovation 10-12 Dec) cannot be entered |
| Full task life cycle x3 on own units | NOT TESTED | my units are drafts (type PENDING) and are in no picker; brief forbids changing status of the 4 original units; another agent was running the existing tasks at the same time (101304 went Pending -> Awaiting inspection -> done while I watched) |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| **Housekeeping status separate from sellability** | a dirty room is still bookable for future dates | GET /api/bookings/accommodation-availability (Deluxe, 2026-12-03 -> 12-04) = available_count 0; Single Room = 0; both units have ZERO bookings (GET /api/bookings total 2: WBK-2026-000107 on 101301, WBK-2026-000108 on 101304) and are only "dirty" with a pending check-out cleaning task. New booking 3-4 Dec shows Deluxe Room "Full", Single Room "Full". Standard Double (cleaned at 18:25) = 1 free | **WRONG (P0)** |
| Same in rate calendar | availability from bookings | GET /api/rate-calendar: Deluxe + Single available 0 / total 1 for every night 28 Nov - 5 Dec | WRONG (same root cause) |
| Check-out opens a cleaning task | yes | 2 "Check-out cleaning" tasks exist with due times; footer "Check-out in Bookings makes the room dirty and opens a cleaning task." | MATCH |
| Duplicate active task per room | blocked | blocked with link | MATCH |
| Ready rooms KPI | clean + free rooms | 0 while 101301 clean/free | CHECK |

### UI/UX vs approved design
| Screen | Prototype (housekeeping/page.tsx) | Live | Result |
|---|---|---|---|
| Tasks | 4-status strip, Team now, search + filters, cards/list, History | same | MATCH |
| Task drawer | steps, checklist, Activity | same; step labels truncated; no cancel | PARTLY |
| Maintenance | one table + one add form with block toggle | two add forms (one empty) | NO MATCH |
| Checklist | template editor + Inspection required | same | MATCH |

### Old issues status
| ID | Old property | New account |
|---|---|---|
| B-HK-P1-01 OOO but list says Sellable | open | NOT TESTED (no maintenance could be created on own units) |
| B-HK-P1-02 several "ready" numbers | open | STILL THERE (HK Ready 0 vs Rooms Available 1) |
| B-HK-P2-02 no send-back in inspection | open | NOT TESTED |
| B-HK-P2-03 ghost floors / rooms | open | NOT REPRODUCIBLE HERE (Floor 2, Floor 3 only) |
| HK-P2-02 dev IDs | open | STILL THERE (tsk_t0tk2gg8 in the duplicate message) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| B-HK-P0-01 | A dirty room cannot be sold for ANY future date | check out a guest (room dirty, cleaning task Pending) -> New booking for 3-4 Dec | room bookable (cleaning is today's job) | Deluxe Room / Single Room "Full"; accommodation-availability available_count 0; rate calendar "Sold out" on all nights | availability = bookings + maintenance blocks only; housekeeping affects check-in readiness, at most same-day arrival |
| B-HK-P0-02 | "Add maintenance" has no rooms on a new account | Housekeeping > Maintenance > Add maintenance > Room | 4 units | "No options matched your search."; form unusable | read /api/housekeeping/accommodation-options (units), or remove this form and keep "Unit maintenance" |
| B-HK-P1-01 | Two maintenance forms with different fields | Maintenance tab header: "Unit maintenance" + "Add maintenance" | one form | two | merge |
| B-HK-P1-02 | Out-of-order has no start date | either form | from - to | only "back in service by" | add start date; block only those nights |
| B-HK-P2-01 | Duplicate-task message names the wrong task type + shows dev id | Add task on 101304 | "already has an active Custom cleaning task" | "check-out cleaning task … tsk_t0tk2gg8" | copy |
| B-HK-P2-02 | Step labels truncated; card titles use full unit code; no cancel-task action; sidebar badge unstable | Tasks | — | — | FE |

## Discounts & Rates (session 1 part)

### Screens & functions tested
| Screen/function | Result | Evidence |
|---|---|---|
| Rates & Availability (Easy · by type) | OK layout | type list (base, tonight price, availability), month grid, default prices panel, month stats, legend |
| "Sold out tonight" on Deluxe Room and Single Room | BUG (P0 root cause B-HK-P0-01) | no booking on 101201 / 101308; they are dirty. Calendar cells 28, 29, 30 Nov "Sold out" with struck-through price |
| Month stats Deluxe: "Occupancy (booked nights) 100%", "Room-nights left 0", "If every room sells ৳10,500" | BUG (P1) | zero booked nights on that room; 10,500 = 3 nights x 3,500 while "left" = 0 |
| My PENDING type in the list | P2 | "QAN-B Test Suite · Room · 0 rooms · base ৳6,000" — 2 draft units shown as 0 rooms, no "waiting for approval" label; prices can be edited |
| Weekend auto price | OK | Sat 28 Nov ৳6,900 "tonight · weekend"; Fri/Sat cells tinted; rate-calendar source "weekend"; weekend_days [5,6] |
| Night editor (10 Dec) | OK | price, −10/−5/+5/+10 %, "Base ৳6,000", Open for sale, Minimum stay, "With 10% service charge + 5% VAT the guest pays about ৳8,625 a night" (7,500 x 1.15 = 8,625 OK) |
| Save custom night | OK | PUT /api/rate-calendar/days 200 "QAN-B Test Suite · 1 night updated." {price 7500, source custom, min_stay 2}; cell 10 Dec ৳7,500 with blue dot; Custom nights 1. Min-stay is not visible on the cell |
| Save weekend default | OK | PUT /api/rate-calendar/defaults 200 {weekend_price 7000}; all Fri/Sat cells ৳7,000 |
| Price 0 on a night | OK | Save button disabled with price 0 (11 Dec) |
| December header | P2 | type list still says "tonight" / "Sold out tonight" while viewing December |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Custom price beats weekend/base | 7,500 on 10 Dec (Thu) | source custom 7,500 | MATCH |
| Weekend price Fri + Sat | 7,000 | 7,000 on 4,5,11,12,18,19,25,26 Dec | MATCH |
| Guest-pays preview | x 1.15 | 8,625 | MATCH |
| Price in New booking for those dates | 7,500 / 7,000 | NOT TESTABLE (type not sellable) | BLOCKED |

### Session 2 additions (20:15-20:30)
| Screen/function | Result | Evidence |
|---|---|---|
| Deep link /dashboard/discounts?tab=discounts | P2 | opens Rates & Availability; real route is /dashboard/discounts/campaigns |
| Discounts tab empty state | OK | Active 0 · Scheduled 0 · All 0 · Times used 0; "No campaigns yet" + New campaign |
| New campaign form | OK | Automatic deal / Coupon code; Name (English) + নাম (বাংলা); Message guests see; Percentage / Fixed ৳ per night; Applies to All rooms / Room types; Starts / Ends / Use limit; Cancel / Save draft / Publish (button becomes "Schedule" for a future start) |
| **Applies to: Room types** | **BUG (P1)** | "No room types found. Add rooms in Room / Accommodation first." although 5 types exist. GET /api/discounts/rooms/available = {"rooms":[]} (legacy rooms). Publish then says "Pick at least one room type" => a discount can only be given to ALL rooms on a new account |
| Live price preview in form | MISSING (P2) | old property showed "Standard Room: ৳5,555 -> ৳5,545 a night"; nothing here (no rooms loaded) |
| **Save draft** | **BUG (P0)** | clicked "Save draft" (All rooms, 10%, 1-7 Feb 2027): POST /api/discounts 201, request body status "draft", response {"id":"dsc_Wc3Adld5CW","status":"scheduled"}; card shows "Scheduled", Draft tab stays 0. With today's dates a "draft" would go live at once and change every price |
| Pause | OK | PATCH /api/discounts/dsc_Wc3Adld5CW/status 200 {"status":"paused"}; Scheduled 1 -> 0, Paused 1; button becomes Resume |
| Resume, edit, delete, expired, overlap priority, coupon, use limit | NOT TESTED | only all-rooms scope is possible, which would change prices for the other agents; left Paused |
| Calendar sync tab | OK | "Rooms linked 0 of 4 · Calendars added 0 · errors 0 · Double bookings 0"; one row per published room with Link; my draft is not listed. Not linked (external) |

### UI/UX vs approved design
| Screen | Prototype (rates/pages.tsx) | Live | Result |
|---|---|---|---|
| Rates page | "Rates & Discounts", one calendar | "Discounts & Rates" with 3 tabs, Easy / Advanced | PARTLY |
| Night editor | price + minimum stay nights | same, dark card, quick % buttons | MATCH |
| Campaign sheet | "New campaign · Set up an offer to fill rooms." + Save draft | same title and fields; room-type scope empty; Save draft does not make a draft | PARTLY |
| Campaign list | status tabs + cards | All / Active / Scheduled / Paused / Expired / Draft + cards (Pause, Edit, Delete) | MATCH |

### Old issues status
| ID | Old property | New account |
|---|---|---|
| B-RATE-P1-01 "tonight x of y left" ignores real state | open | CHANGED: now wrong the other way — dirty rooms shown "Sold out" |
| B-RATE-P2-01 month stats basis mismatch | open | STILL THERE ("If every room sells ৳10,500" with "Room-nights left 0", "Occupancy 100%" with no booking) |
| B-RATE-P2-02 draft type "0 rooms" | open | STILL THERE (QAN-B Test Suite "0 rooms") |
| Coupon scope picker (two "Suite" chips) | open | WORSE: no chips at all |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| B-RATE-P0-01 | "Save draft" creates a Scheduled / live campaign | Discounts > New campaign > fill > Save draft | status draft, no price effect | POST /api/discounts body status "draft" -> response status "scheduled" | BE: honour status draft; never derive live status for a draft |
| B-RATE-P1-01 | Campaign cannot be limited to a room type on a new account | New campaign > Applies to > Room types | 5 types as chips | "No room types found"; /api/discounts/rooms/available {"rooms":[]} | read accommodation categories |
| B-RATE-P1-02 | Rate calendar shows "Sold out" / "Occupancy 100%" for unbooked dirty rooms | Discounts & Rates, Deluxe Room | free nights, occupancy 0% | all nights sold out | same fix as B-HK-P0-01 |
| B-RATE-P2-01 | Month stats use different bases | Deluxe stats | consistent | "If every room sells ৳10,500" vs "Room-nights left 0" | compute on left nights |
| B-RATE-P2-02 | Pending type listed as "0 rooms", editable, no approval label; min-stay not shown on the cell; "tonight" labels while another month is open; ?tab=discounts ignored; no price preview | Discounts & Rates | — | — | FE |

## Room / Accommodation — session 2 additions
| Screen/function | Result | Evidence |
|---|---|---|
| Staff note on QANB2 | OK | "Save note" appears after typing; PUT /api/accommodations/units/{id}/staff-note 200; "Saved 28 Nov 2026 by Kawsar Alam." |
| Archive draft QANB2 | OK | inline confirm "Archive draft QANB2? It frees one room from your limit; the code stays reserved."; POST …/archive 200 lifecycle "archived"; quota used 6 -> 5, remaining 12; header "5 rooms in use · 1 draft" |
| Archived units view / restore | MISSING (P2) | filter has only Published & drafts / Published / Draft; prototype has "Archived — history only"; the code QANB2 stays reserved with no way to see or reuse it |
| Room numbers strip at 20:25 | BUG (same as B-HK-P0-01) | "Available tonight 0 · Booked tonight 1 · Needs cleaning 3 · Out of order 0": 3 unbooked rooms, 0 available |
| Setup tab | PARTLY (P2) | "Your property · Same setup as onboarding · version 2 · draft"; Hotel / Rooms / Main building · 4 floors + ground; live drawing. Developer block: "Platform status — Adding inventory: off · Selling: on · Public stays: off", "Existing Rooms 0 · New units 6", "This is inventory capacity, not a billing quote." "Adding inventory: off" although I could add a type |
| Out of order with reason + dates on my unit, calendar/room board effect | NOT TESTED | drafts have no OOO control and are in no maintenance picker |
| Type still PENDING after 2 h | BLOCKED | GET /api/accommodations/categories approval_status PENDING at 20:17 |

## Housekeeping — session 2 re-check of B-HK-P0-01 (bar bar test)
| Time | Unit state (GET /api/accommodations/tonight) | Bookings on unit | accommodation-availability 3-4 Dec | 15-17 Dec | 10-11 Jan 2027 |
|---|---|---|---|---|---|
| 18:47 | Standard Double 101304 clean (task approved 18:25) | none in future | 1 | — | — |
| 18:47 | Deluxe 101201 dirty, Single 101308 dirty | none | 0 / 0 | — | — |
| 20:27 | Standard Double 101304 dirty (WBK-2026-000108 CHECKED_OUT, new Pending task) | none in future | **0** | **0** | **0** |
| 20:27 | Deluxe dirty, Single dirty | none | 0 / 0 | 0 / 0 | 0 / 0 |
| 20:27 | Family 101301 occupied (WBK-2026-000107 CHECKED_IN, out 29 Nov) | none in future | 1 | 1 | 1 |
Result: availability follows housekeeping status, not bookings. One check-out removes the room from sale for all future dates until someone finishes the cleaning task (2 tasks here were Pending for 5+ hours).

## Cross-module check (20:27)
| Source | Available | Booked | Needs cleaning | Note |
|---|---|---|---|---|
| Truth (bookings) | 3 free tonight (101201, 101304, 101308) | 1 (101301) | 3 dirty | — |
| GET /api/accommodations/tonight | available 3 | booked 1 | housekeeping dirty x3 | correct |
| Room numbers strip | 0 | 1 | 3 | dirty not counted as available |
| Room types cards | "Out of order" badge | — | — | wrong word |
| Rate calendar | "Sold out" all nights | — | — | wrong |
| New booking (any future date) | Full | — | — | wrong (P0) |
| Housekeeping | Ready rooms 0 | — | Pending 3 | — |

## Test data created
| Record | Detail | State now |
|---|---|---|
| Room type "QAN-B Test Suite" (category 9ac0660f-afcc-466a-8688-d6748a6a8890) | base 6,000, weekend 7,000 (created as 6,900), 2 adults, King bed, 5 amenities, breakfast included, no photos | PENDING approval — needs Super Admin |
| Unit QANB1 (1790e66e-1db7-4724-adaf-9d6118640dd8), Floor 4 | draft | draft, not bookable |
| Unit QANB2 (24053f18-2d79-46f0-b0fd-c097ca25766a), Floor 4 | staff note "QAN-B test note" | ARCHIVED by me (code stays reserved) |
| Rate calendar: QAN-B Test Suite 10 Dec 2026 | custom price 7,500, min stay 2 | saved |
| Rate default: QAN-B Test Suite weekend | 7,000 | saved |
| Campaign "QAN-B 10pct deal" dsc_Wc3Adld5CW | automatic deal, 10%, ALL rooms, 1-7 Feb 2027; meant as draft, server made it Scheduled | PAUSED, used 0 — please delete or keep paused |
| Browser draft "Unsaved changes" on the QAN-B card (17 numbers) | local to this Chrome profile | not discarded (no discard control) |
Money recorded: none (0 bookings, 0 payments). No housekeeping task or maintenance ticket created. Nothing changed on the 4 original units, their prices, VAT or other shared settings. Quota now 5 of 17.

## Not tested (why)
- Old bug "price edit puts an approved type back to PENDING": my type was never approved and the 4 original prices must not be changed.
- Out-of-order with reason + dates and its effect on bookings / calendar / room board: drafts have no OOO control; originals are off-limits.
- 3 full housekeeping life cycles, readiness change, inspection send-back, self-inspection, checklist save: no own unit can get a task; the existing tasks belong to rooms other agents were using (another agent ran 101304 to Done while I watched).
- Maintenance ticket life cycle and "housekeeping vs maintenance vs booking status" on a real ticket: first form has no rooms, second form lists only the 4 original units.
- Booking price maths (nights x price − discount + VAT/service), coupon, % deal on my type, min-stay enforcement in New booking, overlapping campaigns priority, expired campaign, resume: my type is not sellable and campaigns cannot be scoped to a type; an all-rooms campaign would change other agents' totals.
- Photos upload (no personal files), Export CSV, Setup "Edit setup" save, checklist save, iCal Link: shared or external effects.
- Prototype live tab was not opened; comparison is against the prototype source (rooms/, housekeeping/page.tsx, rates/pages.tsx). Narrow-width layout not checked.
