# E — Dashboard, Staff/HR, Chat, Communication, Website, Settings, Global UI — module audit 28 Nov 2026 (new account)

Tester: agent E · live https://hms.bingi.app · owner Kawsar Alam (HOTEL_ADMIN) · **Hotel Noorjahan · HTL-000052** · plan shown "BinGi Ultra · active" (API `plan_code: PLAN_ENTERPRISE`, SUB-2026-000022, room_limit 17) · branch 1 · window 1920×907 (screens captured 1568 wide).
Two sessions: 18:15–19:00 and 20:15–20:45 (Asia/Dhaka). Tab closed at the end.

## Summary
- Works: Staff add / attendance / leave (approve, reject, balance, overlap and date guards) / payroll draft arithmetic, HR empty states, Chat list, Communication 6 tabs, Website draft autosave, all 17 Settings pages load, `user/preferences` saves, notifications, Flat/Expandable, old "staff without login becomes HMS user" and "Account access Active" bugs are FIXED.
- Worst: (1) New Ultra account has **0 email / 0 SMS plan credits and no packs to buy → all 80 messages today were skipped**, yet Overview says "Sent today 50" and "Every message in the last 30 days went out". (2) Website module says **"● Live"** and gives link `bingi.com.bd/hotel/new-hotel-26` → public page **"Hotel not found"**; never published; preview pane also "Hotel not found"; website shows **0 room types** though 4–5 units exist. (3) Payroll ignores joining date and attendance (joined 15 Nov → full month; 3 absences → no effect). (4) Dashboard "Room revenue today" = full value of bookings (21,050 for two 2-night stays; dropped to 19,900 after a checkout), and dashboard / housekeeping ignore HR attendance (absent staff shown "Free", 0 attendance exceptions). (5) Activity log stopped at 18:28 and has no booking / staff / leave / payroll / preference entries; personal date-format and Bangla preferences save but change nothing.
- Counts: **P0 ×1 · P1 ×21 · P2 ×27**.
- Old E-* bugs: 6 FIXED, 20 STILL THERE, 4 not reproducible here (see tables).
- Money recorded by agent E: **none (৳0)**. Payroll run 2 is a DRAFT only.

---

## 1. Dashboard (`/dashboard/dashboard`)

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| Load + APIs | OK | `dashboard/stats?view=plan-dashboard-v1` 200 (380–520 ms), `dashboard/upcoming-bookings?days=1`, `dashboard/daily-operations` 200. No API > 1 s. No console errors. |
| 4 tiles at start (18:15) | OK | Arriving 0 · Occupancy 0% (0 of 4) · Available 4 · Room revenue BDT 0 — same as API. |
| 4 tiles at 20:20 | OK / BUG | Arriving 2 · Occupancy 50% (2 of 4) · Available 2 · BDT 21,050. At 20:35 after one checkout: 25% (1 of 4) · Available 3 · **BDT 19,900**. |
| Today's priorities | OK / BUG | "2 rooms need cleaning" = `housekeeping/tasks` Pending 2 ✔. "0 attendance exceptions" while HR has 1 late + 1 absent (BUG). |
| Arriving today list | BUG (P2) | Lists QAN-A Rahim Walkin "CHECKED IN" and QAN-A Karim Paylater "CHECKED OUT" under "Arriving today (2)"; **Room column "—"** for both. Due BDT 4,950 / 8,500 = total − paid ✔ (9,550 − 4,600; 11,500 − 3,000). |
| Website & booking card | BUG (P1) | "Draft · Domain not connected · Marketplace 4% · Web booking 0.5% · Walk-in 0%". Website module says "● Live" (see §5). |
| Team & inventory | BUG (P1) | Staff on duty 0, Low stock 0, Menu items 2 → 6 (matches API later). Staff on duty 0 with 1 present today. |
| Pending Activity widget | BUG (P1) | Re-opens expanded on every page load, bottom-right, covers table "Actions" columns and cards; a click on a row "⋯" under it opened a food order instead. Collapse is not remembered. |
| Links | OK | Open tasks, Manage website, View all, View operations, row Open all navigate. |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Occupancy | occupied / total | 2/4 = 50%, later 1/4 = 25%; available = total − occupied | OK |
| Room revenue today | Today's room-night revenue (or cash collected today) | 21,050 = 11,500 + 9,550 = full totals of both 28–30 Nov bookings (collected only 7,600); fell to 19,900 after a checkout | BUG P1 |
| Rooms need cleaning vs Housekeeping | same | 2 = Pending 2; later 3 = Pending 3 | OK |
| Attendance exceptions vs HR | 2 (late 1, absent 1) | 0 | BUG P1 |
| Staff on duty vs HR present | 1–2 | 0 | BUG P1 |
| Menu items vs Meals | 6 | 6 (tile showed 2 while items were being added; no live refresh) | OK |
| Website status vs Website module | same word | Draft vs Live | BUG P1 |
| Available rooms vs Rooms page | same | Dashboard 3 available; Rooms page header "0 Available tonight · 1 Booked tonight" (5 units incl. QAN-B) | MISMATCH — for group B |

### UI/UX vs approved design
| Screen | Prototype (`dashboard.tsx`) | Live | Match |
|---|---|---|---|
| Tiles | Arriving today · Occupancy · Available rooms · Room revenue today | same 4 | MATCH |
| Cards | priorities, website, arrivals, team | same | MATCH |
| Money | ৳ | "BDT 21,050" | NO |
| Header | no global red CTA | red "New property" next to red "New Booking" | NO |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-DASH-P1-01 | "Room revenue today" is full booking value | 2 walk-ins 28–30 Nov, totals 11,500 + 9,550 | today's nights or collected today, never decreasing | 21,050; 19,900 after checkout | define metric; label "Booked today" or use night revenue |
| E-DASH-P1-02 | Attendance exceptions / staff on duty ignore HR | mark 1 late, 1 absent | 2 exceptions, 1 on duty | 0 / 0 | read `hrm/overview` |
| E-DASH-P1-03 | Website card "Draft" vs Website "Live" | compare | one status | two | one source (`published_at`) |
| E-DASH-P1-04 | Pending Activity widget covers content on every load | open any list page | stays collapsed once collapsed | re-expands, blocks Actions column | persist state; dock outside content |
| E-DASH-P2-01 | Arrivals list keeps checked-in / checked-out guests, Room "—" | after check-in | only not-arrived, with room no. | both listed, no room | filter + show unit |
| E-DASH-P2-02 | Plan name "BinGi Ultra" with code PLAN_ENTERPRISE | `subscription/current` | name = code | mismatch | align plan catalogue |

---

## 2. Staff / Team & HR (`/dashboard/staff/*`)

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| Overview | OK | Total staff 2 → 5; Present, On leave, Needs attention; Pending approvals (Leave 1 after LV-102); `hrm/overview` 200. |
| Add staff — empty submit | OK | "Full name is required." "Phone number is required." "Email address is required." "Basic salary is required." |
| Add staff — stale error | BUG P2 | "Basic salary is required." stays after typing 12000. |
| Add staff — phone "123" | BUG P1 | `POST staff 201`, "Staff member added." (usr_182). |
| Add staff — password | OK | No password field; "Create a login account" unchecked by default. |
| API validation | OK | bad email 422, salary −5 422, duplicate email 422. |
| Email mandatory | P2 | Required even without login. |
| Department select | BUG P2 | Empty, no "add department". |
| People list | OK / BUG | 5 rows; my staff "No login" ✔; ID `usr_183` raw; Department "—". |
| People page crash | BUG P1 | First direct load 18:22: full white page "This page couldn't load · Reload / Back". Console: `TypeError: Cannot read properties of undefined (reading '1')` in `app/(hotel)/dashboard/staff/people/page-e41b4f129db1a1cf.js` (inside `Array.map`). Second load OK. |
| Row menu | OK / P2 | Edit staff details · Reset password (shown for "No login" staff) · Deactivate · Start offboarding · Remove staff. |
| Deactivate | OK | Confirm modal → `PATCH staff/usr_184/status 200`; "5 staff · 4 active · 1 inactive". Modal uses a near-black full-page overlay. |
| Attendance — mark (UI) | OK | Karim Present 10:30–18:00 → badge "Late 150m"; one `PUT hrm/attendance 200`. |
| Attendance — absent / half | OK | Rina absent 26/27/28 Nov 200; Salma half 200 (key `half`). |
| Attendance guards | OK / BUG | out-before-in 422; future date 422; **date before joining (10 Nov, joined 15 Nov) accepted 200**. |
| Schedule | OK (empty) / P2 | "No roster for 23 – 29 Nov 2026 · Create shift"; "Publish roster" enabled with nothing to publish. Shift create NOT TESTED. |
| Leave — first use | OK | "No leave types yet" + "Add leave type". Created QAN-E Annual 10 days (`POST hrm/leave/types 201`). |
| Leave — request / approve / reject | OK | LV-101 approved (UI) 10 → 9; LV-103 rejected, balance 10; overlap 422; reversed dates 422; approve needs Idempotency-Key. |
| Leave — over balance | P2 | 12-day request accepted as Pending; blocked only at approve: 422 "Not enough leave balance for this request." |
| Leave default date | P2 | Add leave opens with tomorrow (29/11) not today. |
| Payroll — prepare | OK (draft) | `POST hrm/payroll/runs` → run 2, draft, unpaid, 5 staff, gross 3,96,000, deductions 2,000, net 3,94,000. Steps Prepare → Review → Approve → Payment. Nothing reviewed / paid. |
| Hiring | OK (empty) | Jobs / Candidates / Interviews, "No jobs yet". |
| HR settings | OK | Organization, Access, Attendance (Manual, 08:00, grace 0), Leave, Payroll (pay day 1), Approvals, Notifications, Duty coverage, Audit. |
| Roles | OK / gap | `staff-roles` 200: Accountant (view_dashboard, manage_payments, manage_expenses, view_reports, cashbox.manage) · Front Office (view_dashboard, view_hotel, manage_bookings, manage_rooms, manage_guests) · Housekeeping (view_dashboard, view_hotel, manage_housekeeping). |
| Unknown payroll id | OK | `/staff/payroll/999999` → "Payroll run not found · Back to Payroll". |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Case 1 Karim: 20,000 + 3,000 + 1,000 − 0 | 24,000 | 24,000 | OK |
| Case 2 Rina: 12,000 − 500 | 11,500 | 11,500 | OK |
| Case 3 Salma: 30,000 − 1,500 | 28,500 | 28,500 | OK |
| Run total | 2,05,000 + 1,25,000 + 24,000 + 11,500 + 28,500 = 3,94,000; gross − ded | 3,94,000; 3,96,000 − 2,000 | OK |
| Joined 15 Nov → pro-rate | ≈ half month or a warning | full month | BUG P1 |
| 3 absent days / 150 min late / half day | deduction rule or clear note "attendance does not change pay" | no effect, no note | BUG P1 |
| Deactivated staff in open draft | removed or "recalculate" flag | still 5 staff / 3,94,000 | P2 |
| Leave balance | 10 − 1 approved = 9; rejected no change | 9 / 10 | OK |
| Leave entitlement for mid-year joiner | pro-rated | 10 days for everyone | P2 |
| HR headcount | 5 total, 4 active, 1 inactive | same | OK |
| Housekeeping "TEAM NOW" vs attendance | absent staff not offered | "QAN-E Rina Housekeeper · Free" while Absent today | BUG P1 |
| Front Office role can take payment | check-in needs payment | role has no `manage_payments` | P1 question |
| Default roles | Manager, Restaurant/Kitchen, Inventory, HR | only 3 roles | first-use gap P2 |
| HR by plan | Ultra = Full HR, no switch | Easy / Full HR radio still shown | BUG P1 |

Permissions (read from role screens, not logged in as them): Housekeeping sees Dashboard + hotel info + Housekeeping only; Front Office sees Dashboard, Bookings, Rooms, Guests (no Payments/Cashbox); Accountant sees Dashboard, Payments, Expenses, Reports, Cashbox (no Finance key, no Bookings). "Salary values need the Expenses permission. HR records need the Staff permission." — no default role has the Staff permission.

### UI/UX vs approved design (`staff/*`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Sidebar name | Team | Staff (H1 "Team & HR") | NO |
| Sidebar sub-items | Overview, People, Attendance, Schedule, Leave, Payroll, Hiring, Department views, HR settings & reports | same minus Department views | PARTLY |
| Tab bar | all sections visible | Overview · People · Attendance · Schedule · More ▾ | PARTLY |
| Mode | plan gate, no switch | Easy / Full HR radio | NO |
| Drawers / modals | light | dimmed page; confirm modal near-black | NO |
| Payroll run | 4 steps | same | MATCH |
| Empty states | icon + line + CTA | same | MATCH |

### Old issues status
| ID | 28 Nov (old property) | New account |
|---|---|---|
| E-HR-P1-01 Easy/Full toggle | open | STILL THERE |
| E-HR-P1-02 phone "123" | open | STILL THERE |
| E-HR-P1-03 Access "Active" without login | open | FIXED ("No login") |
| E-HR-P1-04 payroll ignores joining date | open | STILL THERE |
| E-HR-P2-01 `usr_` id | open | STILL THERE |
| E-HR-P2-02 Easy mode tab bar | open | NOT TESTED |
| E-HR-P2-03 empty department select | open | STILL THERE |
| E-HR-P2-04 double PUT | open | FIXED |
| E-HR-P2-05 Publish roster enabled | open | STILL THERE |
| E-HR-P2-06 "paid in Operations" text | open | STILL THERE |
| E-HR-P2-07 money format | open | PARTLY (lakh grouping consistent, no ৳, "(BDT)" columns) |
| E-HR-P2-08 breadcrumb "Staff › Details" | open | STILL THERE |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-HR-P1-01 | Easy/Full HR switch on Ultra | Staff header | no switch | radio | derive from plan |
| E-HR-P1-02 | Phone "123" accepted | Add staff | 11-digit 01… rule | 201 | FE + API rule |
| E-HR-P1-03 | Payroll ignores joining date | joined 15 Nov, prepare Nov | pro-rate / warn | full 30,000 | pro-rate from `joined_on` |
| E-HR-P1-04 | Attendance never affects payroll, not explained | 3 absences, prepare | rule or note | none | add unpaid-absence rule or state it on the run |
| E-HR-P1-05 | People page crash | open /staff/people right after adding staff | list | "This page couldn't load", TypeError reading '1' | null-safe initials/name split |
| E-HR-P1-06 | Absent staff shown "Free" in Housekeeping team | mark absent, open Housekeeping | hidden / "Absent" | Free | join attendance |
| E-HR-P1-07 | Front Office role lacks payment permission | Roles | can record payment at desk | not in list | review default role sets |
| E-HR-P2-01 | Attendance before joining date accepted | PUT 10 Nov | 422 | 200 | validate |
| E-HR-P2-02 | Stale "Basic salary is required." | type salary | clears | stays | revalidate on change |
| E-HR-P2-03 | "Reset password" for staff with no login | row menu | hidden | shown | hide |
| E-HR-P2-04 | Over-balance leave accepted as pending | 12 of 10 days | warn at request | only at approve | pre-check |
| E-HR-P2-05 | Leave not pro-rated; default date tomorrow | — | pro-rate; today | 10 days; 29/11 | — |
| E-HR-P2-06 | Draft run not flagged after staff deactivated | deactivate, open run | "needs recalculation" | unchanged | stale flag |
| E-HR-P2-07 | Sidebar highlights Overview + Payroll on run page | open run | Payroll only | both | exact match |
| E-HR-P2-08 | Only 3 default roles; no departments, shifts, leave types seeded | new account | starter set | empty | seed defaults in onboarding |
| + old | E-HR-P2-01/03/05/06/07/08 (old numbering) still open | | | | |

---

## 3. Chat (`/dashboard/chat`)
| Screen / function | Result | Evidence |
|---|---|---|
| Load | OK | `chat/conversations`, `chat/quick-replies`, `chat/summary` 200 < 600 ms. |
| Thread list | OK | All 2 · Unread 0 · Enquiries 0; QAN-A Karim Paylater (WBK-2026-000108 · Confirmed), QAN-A Rahim Walkin (WBK-2026-000107 · Checked in), "No messages yet". |
| Empty pane | OK | "Pick a conversation · Each guest has one conversation with your hotel." |
| Quick replies / "+" | visible | NOT TESTED (threads belong to agent A; sending would message their guests). |
| vs prototype (`chat/page.tsx`) | MATCH | All / Unread / Enquiries filters, list + pane. |
| Settings › Guest messages | P2 | "0 quick replies" — none seeded for a new hotel. |

---

## 4. Communication Center (`/dashboard/communication`)

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| Overview | BUG | Banner "Email and SMS credits are low · Buy credits before paid delivery pauses." Email credits **0** ("0/0 from plan this month · 0 bought"), SMS **0**; "Sent today 50 · Email 24 · SMS 26"; "Cost this month BDT 0.00 · 0 email · 0 SMS sent"; "50 automatic messages on"; "0 failed in the last 30 days · Every message in the last 30 days went out." |
| API | OK | `communication-notifications` 200 (974 ms): monthly_email_quota 0, monthly_sms_quota 0, free_email/sms false, unit cost 0.20 / 0.50, usage sent 0 / 0, grand_total 0, finance_total_deducted 0, today_email 25, today_sms 27, delivery_rate 100. `…/reports`: email skipped 25, sms skipped 27. |
| Delivery report | OK (truthful) | "Messages 80 (Email 39 · SMS 41) · Delivered — 0 sent · Failed 0 · 80 skipped · Cost BDT 0.00". |
| Credits | BUG | "Your plan gives 0 email and 0 SMS credits every month." "No SMS packs are offered right now." "No Email packs are offered right now." |
| History | BUG | "8801863571491 · Food Delivered · To your team · Skipped · SMS channel disabled or gateway not configured." and "**8801863571491@phone.bingi** · … · Email channel disabled." |
| Automatic messages | PARTLY | 172 checkboxes (69 on, 103 locked); 67 rows "Email and SMS turned off by BinGi for all hotels."; KYC / Super Admin / Hotel Registration / Hotel Admin Credentials rows visible. Footer "Message wording is set by BinGi…". |
| Templates edit / preview / variables | NOT AVAILABLE | No editor for the hotel. |
| Delivery | OK (view) | Default / Safe / Cost-aware / High priority, email first, SMS fallback, consent, wait, retries, sender name, "Save policy" (not saved). |
| Test send to fake number | NOT AVAILABLE | No manual send here ("open the booking and use Messages"). |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Ultra plan monthly credits | > 0 (old Growth property had 1,000 / 100) | 0 / 0 | BUG P0 |
| "Sent today" | messages actually sent | 50 shown, 0 sent, all skipped | BUG P1 |
| "0 failed · every message went out" | reflects 80 skipped | says all went out | BUG P1 |
| Charged while free credits remain (old P0) | — | cost 0, deducted 0, no credits | NOT REPRODUCIBLE HERE |
| Cost = sent × price | 0 | 0 | OK |
| Automatic messages on | Comm = Settings | 50 vs "35 of 44" | BUG P1 |
| Skip reason | "No credits" | "channel disabled or gateway not configured" | BUG P2 |

### UI/UX vs approved design (`communication/page.tsx`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Tabs | Overview · Automatic messages · Delivery · Credits · History · Delivery report | same | MATCH |
| Name | Messaging | Communication Center | NO |
| Credit packs | list with Buy | none | PARTLY |

### Old issues status
| ID | Old | New account |
|---|---|---|
| E-COM-P0-01 charged while free credits remain | open | NOT REPRODUCIBLE HERE (replaced by E-COM-P0-01 below) |
| E-COM-P1-01 Comm cost ≠ Finance | open | NOT REPRODUCIBLE HERE (both 0) |
| E-COM-P1-02 system templates shown | open | STILL THERE |
| E-COM-P1-03 12-digit phone | open | NOT REPRODUCIBLE HERE (13 digits) |
| E-COM-P2-01 stray comma | open | NOT REPRODUCIBLE HERE (0 failed) |
| E-COM-P2-02 dev reason text | open | STILL THERE |
| E-COM-P2-03 / 04 | open | NOT TESTABLE (nothing sent) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-COM-P0-01 | New Ultra hotel cannot send any email/SMS | Create account, make bookings/orders, open Credits | plan credits granted; or packs purchasable | 0/0 credits, no packs, 80 of 80 messages skipped (guest confirmations included) | provision plan quota on subscription activation; show a blocking state when 0 |
| E-COM-P1-01 | Overview claims messages were sent | Overview vs Delivery report | "0 sent · 80 skipped" | "Sent today 50", "Every message … went out", delivery 100% | count only `sent`; show skipped |
| E-COM-P1-02 | Automatic-message count differs | Comm vs Settings › Guest messages | same | 50 vs 35 of 44 | one counter |
| E-COM-P1-03 | System / Super Admin rows shown to hotel | Automatic messages | hidden | KYC, Hotel Admin Credentials… + 67 locked rows | filter by audience |
| E-COM-P1-04 | "Buy credits" dead end | banner link | packs | "No packs offered" | hide CTA or offer packs |
| E-COM-P2-01 | Synthetic recipient `8801863571491@phone.bingi` | History | real email or none | fake address shown and "emailed" | skip email when user has no email |
| E-COM-P2-02 | Wrong / dev skip reason | History | "No credits left" | "SMS channel disabled or gateway not configured." | reason map |
| E-COM-P2-03 | No template preview for hotel | — | read-only preview with variables | none | add preview |

---

## 5. Website Management (`/dashboard/website/*`)

### Screens & functions tested
| Screen / function | Result | Evidence |
|---|---|---|
| Overview | BUG | "● Live · 1 not published · Hotel Noorjahan · bingi.com.bd/hotel/new-hotel-26 · CITY theme · Coral · Showing the default design". Cards: Theme CITY · Coral, Theme Store 21 free themes, Homepage 8 sections, **Rooms 0 of 0 shown**, Offers None, Reviews 0, Booking Extras · Promo codes, Domain Free BinGi address, Online **Taking bookings**. "3 things to finish": search description · one room with a photo · headline in বাংলা. |
| Public URL | BUG P1 | https://bingi.com.bd/hotel/new-hotel-26 → "Hotel not found · Back to home". `public-website`: `published_at: null`, `has_draft: true`, `selected_master: escape`, `draft_master: city`, `published_settings: []`. |
| Theme & Style | OK / BUG | 8 themes, Theme Store (21), My themes; ESCAPE tagged "Live", CITY "In draft"; badges Best on Starter / Business / Ultra; Colour Coral; fonts Modern / Classic. |
| Homepage | BUG | Hero (headline counter "15/70" with an empty field showing placeholder "Hotel Noorjahan"), Quick links, Key facts, Rooms, Work & unwind, Location, Offers, Reviews. **Preview pane renders "Hotel not found"**. |
| Safe edit | OK | Typed "QAN-E test intro" → "✓ Saved to draft · 2 changes not published"; cleared → "1 change not published", 0/180. Restored. |
| Rooms | BUG P1 | "No room types yet · Add room types in Room / Accommodation." while Rooms module lists Deluxe, Family, Single, Standard Double (+ QAN-B) and `GET rooms` returns `data: []` (new accommodation units not connected). |
| Booking Engine | OK | How guests book (→ Settings), Guest payments, Extras, Promo code, Guest account Optional / Required, Confirmation message 61/240. No BinGi fee shown. |
| Google & Sharing | OK / P2 | "{{page}} becomes the page name"; Description 0/155; Google + Facebook previews. |
| Domain | BUG | "Free address · **Live** · bingi.com.bd/hotel/new-hotel-26 · Copy · Open"; own domain field (not saved). |
| Languages | OK | English / বাংলা, "0 of 3 translated". |
| Online On/Off | OK | Website booking Accepting · Marketplace Paused ("BinGi must approve marketplace access first") · Online food ordering Accepting. Not toggled. |
| Publish | OK (not used) | "1 change ready · Theme: ESCAPE → CITY", "No published versions yet.", "Start over · Put the ESCAPE theme live right away". Nothing published (demo copy would be misleading). |
| Load time | P2 | Direct open of /website/booking, /online, /publish: "Loading your website…" still showing after 7 s. |
| Sidebar highlight | BUG P2 | "Website Management" not active on any /website/* page. |
| Pages & Menu, Photos, Services & Dining, Offers, Reviews, Contact & Policies, Inquiries | NOT TESTED in depth | — |

### Business logic checks
| Check | Expected | Actual | Result |
|---|---|---|---|
| Live flag | false until first publish | Overview "Live", Domain "Live", theme "Live"; Dashboard "Draft"; public 404 | BUG P1 |
| Slug | from hotel name (hotel-noorjahan) | new-hotel-26 | BUG P2 |
| Rooms on website | room types from Rooms module | 0 | BUG P1 |
| "Taking bookings" | off / n.a. until published with rooms | Accepting | P2 |
| Unpublished change on a brand-new account | none, or onboarding publishes | ESCAPE → CITY left in draft | P2 (onboarding leftover) |
| Commission on dashboard vs module | shown in Booking Engine | only on dashboard (4% / 0.5% / 0%) | P1 (old E-WEB-P1-03) |

### UI/UX vs approved design (`website/*`)
| Screen | Prototype | Live | Match |
|---|---|---|---|
| Sub-nav | 17 pages in 4 groups | same | MATCH |
| Overview cards | status + checklist | same | MATCH |
| Editor + preview | live preview | preview "Hotel not found" | NO (broken) |
| Name | Website | Website Management | NO |

### Old issues status
| ID | Old | New account |
|---|---|---|
| E-WEB-P1-01 dashboard vs website status | open | STILL THERE (new form: Draft vs Live) |
| E-WEB-P1-02 plan badge names | open | NOT REPRODUCIBLE HERE (plan is Ultra) |
| E-WEB-P1-03 fee not shown in module | open | STILL THERE |
| E-WEB-P1-04 walk-in 0.01% | open | FIXED here (Walk-in 0%) |
| E-WEB-P2-01 sidebar not highlighted | open | STILL THERE |
| E-WEB-P2-02 raw theme key in history | open | NOT TESTABLE (no history) |
| E-WEB-P2-03 `{{page}}` | open | STILL THERE |
| E-WEB-P2-04 demo hero copy | open | STILL THERE (thumbnail "Stay in the heart of Kolatoli, minutes from the beach.") |
| E-WEB-P2-05 slow load | open | STILL THERE (> 7 s) |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-WEB-P1-01 | "Live" site that does not exist | Website › Overview → open link | "Not published yet" until first publish | "● Live", link → "Hotel not found" | drive badge from `published_at`; disable link |
| E-WEB-P1-02 | Preview pane shows "Hotel not found" | Website › Homepage | draft preview | error page | preview from draft, not public slug |
| E-WEB-P1-03 | No room types on website | Website › Rooms | 4 types | "No room types yet" | read accommodation categories/units |
| E-WEB-P1-04 | Status differs across Dashboard / Overview / Domain / Theme | compare | one status | Draft / Live / Live / Live | one source |
| E-WEB-P1-05 | BinGi fee not shown in Booking Engine | — | 0.5% web booking | only on dashboard | add fee row |
| E-WEB-P2-01 | Slug "new-hotel-26" | new account | hotel-noorjahan | generic | slug from name at onboarding end |
| E-WEB-P2-02 | Headline counter counts placeholder | Homepage | 0/70 | 15/70 | count value |
| E-WEB-P2-03 | Onboarding leaves theme change unpublished | new account | clean state | "1 change not published" | publish or reset at onboarding end |
| E-WEB-P2-04 | "Taking bookings" before publish | Overview | n.a. | Accepting | gate |
| + old | E-WEB-P2-01 (sidebar), -03 (`{{page}}`), -04 (demo copy), -05 (slow) still open | | | | |

---

## 6. Settings (`/dashboard/settings/*`)

Pages (17): Overview · Property profile · Branding · Language & region · Booking policies · Taxes & pricing · Housekeeping rules · Restaurant & inventory · How guests book · Guest payments · Invoices & documents · Guest messages · Users & roles · Security · Properties · Activity log · My preferences.

### Screens & functions tested
| Page | Result | Evidence |
|---|---|---|
| Overview | OK / BUG | "Hotel Noorjahan · Ultra", Setup checklist **3 of 8** (done: contact, amenities, staff invited; open: Hotel logo, Property photos, Booking policies checked, A payment method besides cash, Who gets BinGi bills). Recent changes: only Cashbox lines, newest "Nov 28, 06:28 PM" at 20:20. |
| Property profile | OK / P2 | Loads ~8 s. Type list has "Hotel" twice. Amenities show slugs ("Air Conditioning \| air-conditioning"). "No photos yet." Primary language English / Bangla / Hindi / Arabic. |
| Language & region | OK | "Bangladesh · ৳ Taka (BDT) · Contact BinGi to change"; "Staff screens in … Each person can also choose their own in My preferences"; preview "19 Oct 2026 · 04:30 pm · BDT 5,750.00". Loads ~8 s. |
| Booking policies | OK (view) | check-in/out, early/late, cancellation, no-show, tax on fees, policy text, links. Not changed. |
| Taxes & pricing | OK (view) | Example: Room BDT 5,000.00 + Service Charge 10% 500.00 + VAT 5% 250.00 = BDT 5,750.00 ✔ (each on room price). Not changed. |
| Guest payments | OK | SSLCommerz / EPS by BinGi; "No payout account yet · Add bank information"; at property Cash, bKash, Nagad, Rocket, Bank transfer (bKash once). Nothing clicked. |
| Guest messages | BUG P1 | "35 of 44 messages are on" (Comm Center: 50). "0 quick replies". |
| Users & roles | OK / P2 | 3 users: Kawsar Alam (Owner · **8801863571491@phone.bingi**), Jhony Depp, Norendro Modi. My 3 no-login staff are NOT listed ✔. |
| Security | OK | Change password (not opened), Two-step **Off**, 2 sessions. |
| Properties | BUG P2 | "Hotel Noorjahan Main Branch · Default · MAIN · **Address not added** · **0 with access**" (3 users exist). |
| Activity log | BUG P1 | Filters All / Subscription / Cashbox / Hrm. At 20:23 newest entry 18:28; only Cashbox + "Record · Updated · recorded payment of 1.00 on expense". No entries for staff add / deactivate, attendance, leave, payroll run, bookings, check-in/out, meal orders, preference save. |
| My preferences — save | OK / BUG | Date → 2026-11-10, Save → `PUT user/preferences 200`; reload keeps value ✔. **No effect**: Dashboard still "Saturday, Nov 28, 2026", "28 Nov – 30 Nov"; Activity "28 Nov 2026, 18:28". Restored to DD MMM YYYY. |
| My preferences — language | BUG P1 | `interface_language: "bn"` saved 200 → Staff page still fully English. Restored to "en" within ~15 s. |
| Branding, Housekeeping rules, Restaurant & inventory, How guests book, Invoices & documents | NOT TESTED in depth | links present. |
| Property-wide saves (VAT, policies, payments) | NOT TESTED | shared with agents A–D by rule. |

### First-use gaps for a new property
- 0 message credits (see §4); website not published and unreachable (§5); no room types on website.
- No hotel logo, no photos, no payout account, no payment method besides cash, no billing contact — checklist 3 of 8, but nothing blocks going "live".
- No departments, shifts, leave types, quick replies; only 3 staff roles.
- Owner email is a synthetic `…@phone.bingi`; branch address empty although the property has one.
- Two-step sign-in off by default for the owner.

### Old issues status
| ID | Old | New account |
|---|---|---|
| E-SET-P1-01 staff without login = HMS user | open | FIXED |
| E-SET-P1-02 messages-on count | open | STILL THERE (35 of 44 vs 50) |
| E-SET-P1-03 216 sessions | open | NOT REPRODUCIBLE HERE (2 sessions) |
| E-SET-P1-04 activity log misses writes | open | STILL THERE (worse) |
| E-SET-P2-01 "Hotel" twice | open | STILL THERE |
| E-SET-P2-02 raw labels | open | STILL THERE ("Hrm", "Record · Updated", slugs) |
| E-SET-P2-03 date formats | open | STILL THERE ("Nov 28, 06:28 PM" vs "28 Nov 2026, 18:28") |
| E-SET-P2-04 language in two places | open | CHANGED (property default + per-user; per-user has no effect) |
| E-SET-P2-05 Hindi / Arabic | open | STILL THERE |
| E-SET-P2-06 slow pages | open | STILL THERE (~8 s) |
| E-SET-P2-07 address not added | open | STILL THERE |
| E-SET-P2-08 no Channels / Plan & billing pages | open | STILL THERE |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-SET-P1-01 | Activity log incomplete and stale | do any HR / booking write, open log | every write, live | nothing after 18:28; cashbox only | central audit hook |
| E-SET-P1-02 | Personal date / time / number format has no effect | save 2026-11-10 | all dates follow | unchanged everywhere | use one formatter fed by preferences |
| E-SET-P1-03 | Bangla cannot be turned on | save interface_language bn | Bangla UI | English | wire i18n to preference |
| E-SET-P1-04 | Messages-on count differs from Comm Center | compare | same | 35/44 vs 50 | one API |
| E-SET-P2-01 | Owner email `…@phone.bingi` shown | Users & roles | real email or "no email" | synthetic | hide |
| E-SET-P2-02 | Properties "0 with access", "Address not added" | Properties | 3, profile address | 0, none | fix counts / link |
| E-SET-P2-03 | Setup checklist 3 of 8 never blocks or nudges | Overview | dashboard nudge | only here | surface on dashboard |
| + old | E-SET-P2-01/02/03/05/06/08 still open | | | | |

---

## 7. Global UI / UX

### Screens & functions tested
| Item | Result | Evidence |
|---|---|---|
| Sidebar names | PARTLY | Daily operations: Dashboard, Bookings, Room / Accommodation, Housekeeping, Guests, Chat, Meals · Property & team: Staff, Inventory, Other Services · Money & pricing: Discounts & Rates, Payments, Cashbox, Finance, Expenses, Billing & Subscription · Reports & online: Reports, Communication Center, Website Management, Settings. |
| Sidebar vs page title | BUG P2 | Meals → H1 "Restaurant & Bar"; Staff → "Team & HR"; Expenses → H1 "Operations". |
| Flat / Expandable | OK / P2 | Works, stored in `bingi-sidebar-nav-mode`. In Expandable the open/closed groups differ per page load (sometimes all groups collapsed, sometimes all open). |
| Search (Ctrl+K) | PARTLY | Now lists sub-pages ("Bookings · Calendar", "Meals · Orders", "Setup checklist"). "team" → "No pages match this search." First Esc clears the query, drawer stays; second Esc closes. Dark dim behind. |
| Notifications | OK | "Notifications · 27 new · Mark all read", All / Unread / Booking / Payment / System, live items (meal order, housekeeping task, booking status). Badge "9+". |
| Header "EN" | BUG P1 | Still a link to appearance settings, not a switch; Bangla not reachable (§6). |
| "New property" red CTA | P2 | On every page. |
| 404 | BUG P2 | `/dashboard/qan-e-not-a-page` → bare white "404 · This page could not be found." without app shell or link back. |
| Error state | OK | Unknown payroll run → in-app "Payroll run not found". |
| Console errors | 1 | People page TypeError (§2). None on 20 other routes. |
| Slow requests > 3 s | none measured | All API calls 0.2–1.0 s; one `public/realtime-config` 3.0 s on a cold load. Slowness is page-level: Website sub-pages > 7 s skeleton, Settings Profile / Regional ~8 s. |
| "Plan not selected" flicker | NOT REPRODUCED | footer read "BinGi Ultra · active" on each check. |
| Favicon refetch | NOT REPRODUCED | 0 favicon requests in resource list. |
| Loading / empty states | OK | Good empty states in HR, Chat, Website Rooms, Hiring. |
| Overlays | BUG P2 | Drawers dim the page; confirm modal near-black; search drawer dims. |
| Responsive | NOT TESTED | `resize_window` 420×800 had no effect (window stayed 1920×907). |
| Accessibility basics | PARTLY | Icon buttons have labels ("Open notifications", "Actions for <name>", "Collapse sidebar"). Add staff / Add leave type inputs have no accessible name (textbox without label in the tree); leave-type checkboxes are announced as "on". Focus ring visible on inputs. Contrast of grey helper text and "No login" chip is low (visual judgement, not measured). |

### Text problems
| Where | Text | Problem |
|---|---|---|
| Dashboard, Bookings, Payments, Meals, Inventory | "BDT 21,050", "BDT 3,037.38", "BDT 7,750.00" | BDT prefix, mixed decimals |
| Rates calendar | "৳3,500" | ৳ here only |
| Payroll | "3,94,000", columns "(BDT)" | lakh grouping, no symbol; elsewhere western grouping |
| Dashboard / Settings / Activity / HR | "Saturday, Nov 28, 2026" · "Nov 28, 06:28 PM" · "28 Nov 2026, 18:28" · "28 Nov, 06:24 pm" | 4 date styles |
| Activity log | "Hrm", "Record · Updated", "recorded payment of 1.00 on expense" | raw labels, lower-case sentence |
| Comm History | "SMS channel disabled or gateway not configured." · "…@phone.bingi" | dev text, synthetic address |
| Website SEO | "{{page}} becomes the page name" | template token |
| Property profile | "Air Conditioning \| air-conditioning", "Hotel" twice | slugs, duplicate |
| Staff | `usr_183` as employee ID | raw id |
| Dashboard arrivals | "CHECKED IN" / "CHECKED OUT" all caps | style differs from other chips |
| Payroll drawer | "A salary already paid in Operations…" | old module name |

### Whole-app comparison with the NEW HMS prototype (source `/home/claude/wt/preview/src/components/hms`; prototype tab not opened, compared from source + live DOM)
| Live screen (route) | Prototype screen | Match | Concrete differences |
|---|---|---|---|
| Dashboard `/dashboard/dashboard` | `dashboard.tsx` | PARTLY | Same 4 tiles and cards. Live: "BDT" not ৳; red "New property" in header; floating Pending Activity widget (not in prototype); arrivals table Room "—". |
| Bookings `/bookings` | `bookings/*` (All bookings, Calendar, Room board, Waitlist, Day close, Booking reports) | PARTLY | Live tabs All / Arrivals / In House / Departures / Payment Due + KPI buttons; sub-pages Calendar and Room board exist; Waitlist / Day close not seen in live nav. Columns Guest · Room / unit · Source · Stay · Status · Total · Paid · Due. |
| Rooms `/rooms` | `rooms/*` (Room types, Room numbers, Setup) | PARTLY | Sidebar "Room / Accommodation" vs "Rooms". Type cards with "1 room: 101201 See rooms"; header counts "0 Available tonight / 1 Booked tonight" disagree with dashboard. |
| Housekeeping `/housekeeping` | `housekeeping/page.tsx` (Tasks, Floor map, Maintenance, Checklist) | PARTLY | Live tabs Tasks · Maintenance · Checklist — **no Floor map**. Counters Pending / Cleaning / Awaiting inspection / Ready rooms match. "TEAM NOW" ignores attendance. |
| Guests `/guests` | `guests/*` (All guests, Reviews) | PARTLY | Filters All / In house / Arriving / Returning / VIP / ID missing / Blocked present; Reviews page not in live sidebar. |
| Chat `/chat` | `chat/page.tsx` | MATCH | All / Unread / Enquiries, list + pane. |
| Meals `/meals` | `meals/*` (Overview, POS, Orders, Kitchen, Menu, Tables & QR, Reports, Cashbox, Settings) | PARTLY | Sidebar "Meals" vs "Restaurant & Bar" (H1 already new). Live has extra "Approvals"; no "Cashbox" tab. |
| Staff `/staff` | `staff/*` | PARTLY | See §2: name, More menu, Easy/Full switch, no Department views. |
| Inventory `/inventory` | `inventory/*` (Stock, Purchase orders, Stock count, Recipes & sales, History, Reports, Setup) | PARTLY | Live landing "Stock Items" with Add Item / Transfer / Issue / Receive; Title-Case buttons ("Add Item", "Low Stock") vs sentence case elsewhere. |
| Other Services `/other-services` | `services/*` (Today, Orders, Service catalog, Reports, Setup) | PARTLY | Sidebar "Other Services" vs "Services"; live Board / Timeline with Scheduled / Assigned / Active / Done vs prototype New requests / To assign / Assigned / In progress / Done; order ids "OSO-MFHYKOEZVR" unreadable. |
| Discounts & Rates `/discounts` | `rates/pages.tsx` (Rates calendar, Discount campaigns) | PARTLY | Name order "Discounts & Rates" vs "Rates & Discounts"; toggle "Easy · by type / Advanced · all types" vs "Easy · by category / Advanced · room by room"; ৳ used ✔. |
| Payments `/payments` | `payments/page.tsx` (Today, To collect, Refunds due, Transactions) | PARTLY | Live tabs Transactions / To collect / Refunds due + range chips; extra "Revenue Trend" and "By method" charts; no "Today" tab. |
| Cashbox `/cashbox` | `cashbox/pages.tsx` (Today, Movements, Closed days, Cash settings) | MATCH | Today view with Cash in / Cash out / Close day; movements and days routes exist. |
| Finance `/finance` | `finance/page.tsx` (Overview, Ledger, Payouts, Statement) | PARTLY | Live adds Commissions, Refunds, Subscription invoices tabs. |
| Expenses `/operations` | `expenses/page.tsx` (Overview, Expenses, Supplier bills, Payees, Categories & rules, Activity) | PARTLY | H1 still "Operations", route `/operations`; last tab "Audit log" vs "Activity". Tabs otherwise equal. |
| Reports `/reports` | `reports/page.tsx` (Daily sales, Revenue & profit, Occupancy/ADR/RevPAR) | PARTLY | Live reports: Master Sales, Daily Sales, Sales Register, Dashboard Summary; no Revenue & profit or Occupancy/ADR/RevPAR seen; Title Case labels. |
| Communication `/communication` | `communication/page.tsx` | PARTLY | Tabs equal; name "Communication Center" vs "Messaging"; no packs. |
| Website `/website/overview` | `website/*` | PARTLY | Structure equal; name; broken preview; false Live. |
| Settings `/settings` | `settings/*` (19 pages incl. Channels, Plan & billing) | PARTLY | 17 pages; no Channels (OTA / iCal) or Plan & billing inside Settings. |
| Billing `/billing-subscription` | `billing` (Plan & Billing) | NOT COMPARED | out of scope (pricing); name differs. |
| Shell | `Shell.tsx` groups Daily work · Team & property · Money · Online & reports | PARTLY | Live groups Daily operations · Property & team · Money & pricing · Reports & online; Settings sits inside the last group; 8 of 19 item names differ (Rooms, Restaurant & Bar, Team, Services, Rates & Discounts, Plan & Billing, Messaging, Website). |
| Cross-cutting | light drawers, ৳ + lakh, one date style, sentence case | NO | dark overlays, BDT/৳ mix, 4 date styles, Title Case in Inventory / Reports / Payments. |

### Old issues status
| ID | Old | New account |
|---|---|---|
| E-GLB-P1-01 no per-user Bangla switch | open | STILL THERE (setting exists, no effect) |
| E-GLB-P1-02 language in 4 places | open | STILL THERE |
| E-GLB-P1-03 old module names | open | STILL THERE (8 names) |
| E-GLB-P2-01 plan flicker | open | NOT REPRODUCED |
| E-GLB-P2-02 search "team" | open | PARTLY FIXED (sub-pages indexed; "team" still no match) |
| E-GLB-P2-03 Esc | open | PARTLY FIXED (2nd Esc closes) |
| E-GLB-P2-04 currency | open | STILL THERE |
| E-GLB-P2-05 New property CTA | open | STILL THERE |
| E-GLB-P2-06 favicon | open | NOT REPRODUCED |
| E-GLB-P2-07 dark overlays | open | STILL THERE |
| E-GLB-P2-08 date styles | open | STILL THERE |
| GLB-P1-04 bKash twice | open | FIXED |

### Bugs
| ID | What | Steps | Expected | Actual | Fix idea |
|---|---|---|---|---|---|
| E-GLB-P1-01 | Bangla unavailable; header EN is a link | click EN / save bn | Bangla UI | English | see E-SET-P1-03 |
| E-GLB-P1-02 | 8 sidebar names differ from prototype; 3 differ from their own page title | sidebar | v7 names | old | rename map |
| E-GLB-P2-01 | Unstyled 404 without shell | bad URL | in-app 404 + Back to dashboard | bare text | `not-found.tsx` in (hotel) layout |
| E-GLB-P2-02 | Search has no synonyms ("team") | Ctrl+K team | Staff / Team & HR | no match | keywords |
| E-GLB-P2-03 | First Esc only clears search | Ctrl+K, Esc | close | clears | close on Esc when empty or always |
| E-GLB-P2-04 | Expandable sidebar state not stable between loads | reload pages | remembered | varies | persist open groups |
| E-GLB-P2-05 | Unlabelled form inputs | Add staff, Add leave type | label linked to input | anonymous textbox / checkbox "on" | `htmlFor` / aria-label |
| + old | E-GLB-P2-04 (currency), -05 (CTA), -07 (overlays), -08 (dates) still open | | | | |

---

## Test data created
| Record | Where | ID | Note |
|---|---|---|---|
| Staff QAN-E Rina Housekeeper | Staff (UI) | usr_182 | phone "123", qan-e1@example.com, Housekeeping, basic 12,000, deduction 500, no login, ACTIVE |
| Staff QAN-E Karim FrontDesk | Staff (API) | usr_183 | 01700000092, qan-e2@example.com, Front Office, 20,000 + 3,000 + 1,000, joined 1 Nov, no login, ACTIVE |
| Staff QAN-E Salma Accounts | Staff (API) | usr_184 | 01700000093, qan-e3@example.com, Accountant, 30,000, ded 1,500, joined 15 Nov, **DEACTIVATED** |
| Attendance | HR | — | Karim 28 Nov present 10:30–18:00; Rina absent 26, 27, 28 Nov; Salma 28 Nov half 08:00–12:00, 10 Nov present 08:00–17:00 |
| Payroll run November 2026 | HR Payroll | run **2** | DRAFT, unpaid, 5 staff (includes owner's Jhony Depp and Norendro Modi), net 3,94,000. Not reviewed / approved / paid. Lead: delete or leave as draft. |
| Leave type QAN-E Annual | HR Leave | type 1 | 10 days, paid |
| Leave LV-101 | HR Leave | request 1 | Karim 29 Nov, APPROVED (roster/attendance 29 Nov = Leave) |
| Leave LV-102 | HR Leave | request 2 | Rina 1–12 Dec, PENDING (cannot be approved: over balance) |
| Leave LV-103 | HR Leave | request 3 | Salma 30 Nov–2 Dec, REJECTED |
**Money recorded by agent E: none.** No payment, expense, refund, credit purchase or payout.

Shared state touched and restored: `user/preferences` date_format YYYY-MM-DD → DD MMM YYYY; interface_language bn → en (~15 s); website draft short intro typed and cleared (draft back to "1 change not published", which existed before); sidebar Flat → Expandable. Not changed: VAT / tax / payment / policy settings, website publish state, Online On/Off, delivery policy.
Side effect to know: HR/attendance/leave notifications to team may have been queued; all messages on this account are skipped (0 credits), none delivered.

## Not tested (why)
- Responsive / narrow width — window resize had no effect in this Chrome window.
- Prototype artifact opened live — compared from prototype source and live DOM instead (time).
- Sending a chat message or a test SMS/email — threads belong to agent A's guests; no manual send in Communication Center; 0 credits.
- Buying credits, payout account, online gateway, plan pages — forbidden by rules.
- Publishing the website, Start over, own-domain save, Online On/Off toggles — would publish demo copy / change shared state.
- Property-wide Settings saves (VAT, policies, language, documents, housekeeping, restaurant) — shared with agents A–D.
- Shift create / roster publish, attendance corrections, overtime, advances, benefits, hiring job create, HR reports, Easy mode view, role permission edit, staff login invite (needs password / real email).
- Payroll review / approve / pay and its expense posting — would move towards a payout.
- Website: Pages & Menu, Photos, Services & Dining, Offers, Reviews, Contact & Policies, Inquiries in depth.
- Logging in as a staff role — no passwords typed; permissions read from role definitions only.
