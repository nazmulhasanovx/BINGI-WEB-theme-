# Website & Marketplace (guest-facing booking) — setup + test 30 Nov 2026

Agent F. Bingi By (HTL-000053). About 12:35–13:00 Dhaka time. I used my own Chrome tab, which is now closed, plus `curl` without login for the public checks.
**I changed nothing.** None of the go-live steps could be done from the screens, and the one step that could unblock rooms is a platform-wide theme review in Super Admin. That review affects every hotel, so it is outside this task. No booking, no chat message, no payment screen opened.

## Summary
- **Set up:** nothing. Website booking was **already On** in HMS. There is no button to request marketplace access, no "Publish" button, and Super Admin › Approvals › Marketplace is "Soon".
- **What works:** the public page https://bingi.app/hotel/bingi-by loads (200) with the hotel's name, 4 QA services, 6 facilities, the policies and the phone number. The mobile layout (373 px) has no sideways scroll.
- **Worst problems:**
  - The public rooms list is **empty** (`rooms: []`), so a guest can't book.
  - Rooms can't be shown because every one of the 29 themes is "Whole-unit: unreviewed/unsupported" in Super Admin. No hotel on the new accommodation model can show stays; Noorjahan's public `rooms` is also `[]`.
  - Every image on the public page is broken (`/placeholder.jpg` returns 404).
  - The status shown for website, booking and marketplace contradicts itself across HMS, Super Admin and the public API.
- **Guest booking:** BLOCKED. There are no rooms, and the only booking mode is "Pay online to confirm" (30% advance online).
- **Counts:** P0 1 · P1 6 · P2 7

## Setup done
| What | Result |
|---|---|
| Turn on website booking (HMS › Website › Online On/Off) | Not needed: it was already "Website booking … **On · site not live**" (toggle on). Not changed. |
| Request BinGi Marketplace access | **Not possible.** The toggle is greyed out with "BinGi must approve marketplace access first. Paused". It has no request button. Settings › Website & channels › BinGi Marketplace › "Manage" goes back to the same Online On/Off page. |
| Publish the website (current theme) | **Not possible.** Website › Publish says "Everything is live · Your website shows the default design", "History: No published versions yet". There is no Publish button. The only action is "Start over: Put the ESCAPE theme live right away", which is a different theme from the current GRAND, so I did not press it. |
| Super Admin approval for Bingi By's channel request | **Nothing to approve.** The hotel's Website & channels tab says "BinGi Marketplace Not Requested · No access request submitted". Approvals › Marketplace is marked "Soon". |
| Turn on the Stays section (Website › Rooms › Stays & whole units) | **Not done, blocked.** The publishing check says "Needs attention: Superadmin recorded acceptance evidence for this catalog and renderer version". The fix is the platform-wide GRAND theme review in Super Admin › Hotel websites ("Whole-unit: unreviewed", "Review accommodation compatibility"). It affects all hotels, so it is outside my scope. |

**Channel settings now (all unchanged from the start), so the owner can check them:**
- HMS › Website › Online On/Off: Website booking **On**, BinGi Marketplace **Paused** (locked), Online food ordering **On**.
- Website › Rooms › Stays: "Show the Stays section on the hotel homepage" **off**. Standard Double and QA 30Nov Deluxe Suite are "Visible", not "Featured".
- Settings › How guests book: **Advance payment 30%** (instant). Booking request is not selected. Booking mode "Automatic (by property type)". The policy applies to "Direct website bookings" on and "Walk-in and manual bookings" off.

**UX count, go-live attempt:** 2 apps (HMS and Super Admin) and about 14 clicks/screens (HMS Website Overview → Online On/Off → Settings → Website & channels → Manage → back to Online On/Off → Publish → Rooms → Stays tab → read 22 checks → Super Admin Hotels → Bingi By → Website & channels → Approvals › Marketplace "Soon" → Hotel websites theme list). It still ended in a dead end, and no screen tells the owner what the next step is.

## Tests
| # | Step | Expected | Actual | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Open the public site, no login | Hotel site loads | `GET https://bingi.app/hotel/bingi-by` 200, title "Bingi By - Rooms, Prices and Booking \| BinGi". `bingi.app/bingi-by` is 404 | PASS | curl |
| 2 | Public API | Hotel and rooms | `GET https://api.bingi.app/api/public/hotels/bingi-by` 200: `rooms: []`, `images: []`, `description: null`, `logo: null`, `unit_kinds: []`, `pricing: null`, `capacity.max_guests: null`, `website_online {booking:true, ordering:true, marketplace:false}`, `visibility.allow_online_booking: true`, `booking.labels "Instant booking" / "Pay online to confirm"`, `book_with_zero: false` | FAIL (no rooms) | curl JSON |
| 3 | Same API with dates 22–23 Dec, 1 adult | Rooms with price | `?check_in=2026-12-22&check_out=2026-12-23&adults=1` → `rooms` length 0 | FAIL | curl |
| 4 | Guest view of rooms | Room cards | "Rooms & Suites · 0 rooms available · No rooms match this guest count. Try fewer guests or more rooms." The header strip shows "— ROOMS · 6 SERVICES"; the hero strip shows "ROOMS & SUITES — · 1 DINING VENUES" | FAIL | page text + screenshot |
| 5 | Photos | Hotel photos | 9 of 9 `<img>` are broken, and all point to `/placeholder.jpg`, which returns **404**. The hero is a plain dark block, and alt text ("Faridpur City, Faridpur City") shows as text on the page | FAIL | DOM check, curl 404 |
| 6 | Price, description, dates, guest count | Shown | Price: none (no rooms). Description: generic theme text ("A refined collection of rooms…"), because the API description is null. The date picker and "2 Adults · 1 Room" exist on desktop. On mobile, the hero shows only "Explore rooms" with no date picker | FAIL / INFO | page text, 373 px iframe |
| 7 | "Book Stay" button | Booking flow | Jumps to `#rooms`, which has the empty list | FAIL | URL `#rooms` |
| 8 | Marketplace (bingi.app home) | Bingi By listed (or clearly not) | Home shows "19 rooms available" from other hotels. "Bingi By" is not on the page. Public hotel list `/api/public/hotels?per_page=100` lists 22 hotels **including bingi-by** (and hotel-noorjahan), even though marketplace is "Not Requested". `?search=bingi%20by` returns 0 results | PARTLY (see bug 6) | JS page text, curl |
| 9 | bingi.com.bd | Marketplace | 200, title "Bingi Hotel - Book Your Dream Room" (same title as bingi.app) | INFO | curl |
| 10 | HMS Website overview | Status | "Not published · bingi.app/hotel/bingi-by", "GRAND theme · Coral · Not published yet", "Rooms 0 of 0 shown · 2 more types", "Online: Not live yet", "Offers 1 live". "4 things to finish": Publish your website, Add a search description, Show at least one room with a photo, Write the headline in বাংলা | INFO (bug 3) | page text |
| 11 | HMS Website › Rooms | Room list with units | Standard Double ৳12,500 (has photo) "Shown in Stays & whole units". QA 30Nov Deluxe Suite ৳8,000 "Publish its units in Rooms to show it". The UNITS and VISIBLE columns are **empty** | FAIL (bug 8) | screenshot |
| 12 | Stays publishing checks | All pass | 21 passed, 1 "Needs attention: Superadmin recorded acceptance evidence for this catalog and renderer version". Status line: "Saved draft · Published website version 1 · Live Stays section disabled" | BLOCKED | page text |
| 13 | Super Admin theme review state | GRAND reviewed | GRAND (bingi-horizon v1) "Whole-unit: unreviewed". Across all 29 themes: 4 "unreviewed", 25 "unsupported", **0 reviewed** | FAIL (bug 1) | SA /website-themes |
| 14 | Super Admin Bingi By › Website & channels | Same as HMS | "Booking website Unavailable · Visibility Unavailable · Online booking Unavailable · BinGi Marketplace Not Requested". HMS says Website booking "On", and the public API says `allow_online_booking: true` | FAIL (bug 3) | SA tab text |
| 15 | Guest booking 22–23 Dec | One pay-at-hotel / request booking | **BLOCKED.** No rooms are shown. Also, the only booking mode is "Pay online to confirm" ("Pay 30% now, 70% at the property"), and booking request is off | BLOCKED | steps 2–7, Settings › How guests book |
| 16 | Booking in HMS (source, dates, price, badges) | — | NOT TESTED: no booking could be made | NOT TESTED | — |
| 17 | Guest↔hotel chat | — | NOT TESTED: no guest booking or guest session | NOT TESTED | — |
| 18 | Mobile width | No overflow | In a 390 px iframe (373 px viewport): no sideways scroll; bottom bar Home/Bookings/Profile. The hero is empty dark with no date picker; the room section shows the same misleading empty message; a broken image alt shows as text | PARTLY | zoomed screenshot. I did not resize the real window because other agents share it |

## R3 items retest
| R3 item | Status | Evidence |
|---|---|---|
| #205 Settings › Website & channels exists | **FIXED (page exists), PARTLY works** | The page lists Your website "Not published", BinGi Marketplace "Paused", Walk-in "Always on", OTAs "Request to BinGi". Marketplace "Manage" leads to a locked toggle with no request action |
| #89 Slug migration changes hotel address | **INFO** | The slug /bingi-by is the same in HMS, Super Admin and the public URL. Old pattern `bingi.app/bingi-by` is 404 |
| #95/#212 one date format | NOT TESTED here | No booking |
| Round 1 "dates shown one day early" | NOT TESTED | No website booking possible |

## Bugs
1. **P0 — No hotel on the new accommodation model can show rooms on its website or the marketplace.**
   - **Steps:** HMS › Website › Rooms › Stays & whole units › Publishing checks.
   - **Evidence:**
     - "Needs attention: Superadmin recorded acceptance evidence for this catalog and renderer version".
     - Super Admin › Hotel websites: all 29 themes are "Whole-unit: unreviewed" (4) or "unsupported" (25), and none is reviewed.
     - The public API returns `rooms: []` for bingi-by and for hotel-noorjahan.
   - **Result:** a guest can't book any room online, even though website booking says "On".
   - **Fix:** the platform team completes the GRAND/NEST whole-unit review, or the legacy rooms list is shown until then.
2. **P1 — The owner has no way to publish.**
   - **Evidence:** the header says "Not published", and Overview says "Publish your website to make it live". But Website › Publish has no Publish button and says "Everything is live" and "No published versions yet". The Stays panel says "Published website version 1".
   - **Fix:** always show a Publish button with a single, true status.
3. **P1 — Website and booking status contradicts itself in 3 places.**
   - HMS says "On · site not live" and "Not published".
   - Super Admin says "Booking website / Online booking Unavailable".
   - The public API says `website_visible: true, allow_online_booking: true`, and the page is publicly reachable (200), even though it is "Not published".
   - **Fix:** use one source of truth for the publish, visibility and booking state, and don't serve an unpublished site (or label it a preview).
4. **P1 — There is no way to request marketplace access.**
   - **Evidence:** the HMS toggle is disabled ("BinGi must approve marketplace access first"), and the Marketplace "Manage" link loops back to the same page. Super Admin shows "No access request submitted", and Approvals › Marketplace is "Soon".
   - **Fix:** add a "Request marketplace access" button and a Super Admin queue, or label the marketplace "Coming soon" in HMS.
5. **P1 — Every image on the public site is broken.** All 9 `<img>` point to `/placeholder.jpg`, which returns 404. The hero is a black block and alt text shows on the page. HMS has a photo for Standard Double, but the API returns `images: []`. **Fix:** ship the placeholder asset or hide empty image slots, and send the hotel's or category photos to the public API.
6. **P1 — Bingi By is in the public hotel list while marketplace is "Not Requested".** `/api/public/hotels` returns 22 hotels including `bingi-by`, `hotel-noorjahan` and test hotels ("cvbdfgdfgd", "ertdfter", "qa-test-hotel"). The `search=` filter returns 0 for "bingi by". **Fix:** filter the list by marketplace-approved hotels, and fix the search.
7. **P1 — Online booking can only be paid online.** "How guests book" offers Full / Advance (online) / Booking request. The current setting is "Pay 30% now", so the API says "Pay online to confirm" and `book_with_zero: false`. Bangladesh guests can't pay at the hotel, and online payment is not live. This needs an owner decision. **Fix:** add a "Pay at hotel" option, or make Booking request the default until payments are live.
8. **P2 — The website Rooms table has empty "Units" and "Visible" columns** for both categories, and Overview says "0 of 0 shown · 2 more types", while Accommodation has 10 published units. **Fix:** show the published unit count and a visible toggle.
9. **P2 — The empty-rooms message misleads guests.** "No rooms match this guest count. Try fewer guests or more rooms." shows even with no dates chosen and no rooms at all. **Fix:** show "Online booking opens soon. Call 01798119729" instead.
10. **P2 — The stat strips contradict each other.** One says "— ROOMS · 6 SERVICES", but only 4 services are listed and the API has 4. The other says "ROOMS & SUITES — · 1 DINING VENUES · 0.0 GUEST RATING". "0.0 rating" looks bad for a new hotel. **Fix:** hide 0 or empty stats, and count services correctly.
11. **P2 — The repeated location reads badly.** It shows "Faridpur City, Faridpur City", the address is "Kolatoli bangladesh", and the map is at Dhaka (23.781, 90.405), as Agent D also noted. **Fix:** de-duplicate city/zone and validate the map pin.
12. **P2 — The public API exposes the owner's private-looking email (`nazmul2@gmal.com`, which bounces) as the hotel contact.** **Fix:** use a separate public contact email.
13. **P2 — The mobile hero has no date picker,** only "Explore rooms", so a guest has to scroll to find booking. **Fix:** add a sticky "Check dates" button on mobile.
14. **P2 — The theme naming is confusing.** HMS says "GRAND · Coral", the API says `website_theme "bingi-horizon"`, and "Start over" would switch to ESCAPE, a different theme from the current one. **Fix:** "Start over" should reset to the current theme, or say clearly that it changes the theme.

## Notes for lead
- I did not book: no rooms are public, and booking needs online payment. Other agents' booking WBK-53-2026-0003 exists, but it was not made from the website.
- To unblock guest booking, the owner or platform needs to:
  - (a) review and accept GRAND for whole-unit in Super Admin › Hotel websites (platform-wide);
  - (b) turn on "Show the Stays section" and publish;
  - (c) choose a non-online-payment mode (Booking request) or wait for live payments;
  - (d) get a marketplace request flow built.
