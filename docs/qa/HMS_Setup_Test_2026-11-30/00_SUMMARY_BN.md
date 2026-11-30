# HMS setup + dev fix retest — 30 Nov 2026 (সারাংশ)

Property: **Bingi By (HTL-000053)**, Ultra trial (শেষ 07 Dec 2026), hms.bingi.app + superadmin.bingi.app। ৪টা agent আলাদা tab-এ test করেছে।
বিস্তারিত: A_Accommodation_Bookings.md · B_Restaurant_Bar.md · C_Services_Cashbox_Messaging.md · D_Super_Admin.md

## মোট
| Area | P0 | P1 | P2 |
|---|---|---|---|
| Accommodation + Booking | 0 | 3 | 10 |
| Restaurant & Bar | 0 | 1 | 9 |
| Services + Cashbox + Messaging | 0 | 2 | 9 |
| Super Admin | 1 | 6 | 9 |

## Setup করা হয়েছে ("QA 30Nov")
- Accommodation: "QA 30Nov Deluxe Suite" (0 room, Super Admin-এ approve করা), booking WBK-53-2026-0002 (20–21 Dec, R101, ৳12,500 due)।
- Restaurant & Bar: ২টা category, ৬টা item, ২টা table, Lemon stock + recipe; order FO-53-2026-0001/0002 (cash)।
- Services: Laundry, Airport pickup, Spa, Tour; order OSO-2026-000002/3/4; campaign draft "QA 30Nov draft"; cashbox ৳500 float দিয়ে খোলা।

## আগের report (R3, 29 Nov) — এখন
| R3 | বিষয় | এখন |
|---|---|---|
| #1 + নতুন P0 | New booking / Selling off | **FIXED** Bingi By-তে (10 room আসে)। Noorjahan-এ এখনো "Selling is paused" — Version 3-এ hotel নিজেই disable করেছে, কোনো pending block নেই |
| #2 | Cleaning room "Full" | FIXED |
| #3 / #4 | Maintenance room list | FIXED |
| #5 | শুরুর তারিখ | PARTLY (Unit drawer-এর Out of order-এ নেই) |
| #6 | Draft unit list-এ | NOT TESTED (draft unit নেই) |
| #7 | Campaign draft | FIXED |
| #8 | Room bill POS | NOT TESTED (কেউ checked-in নেই) |
| #9 | Cash → Cashbox | FIXED (service + restaurant দুটোই) |
| #10 | Credit vs charge | PARTLY — HMS SMS 498/500 ৳0, কিন্তু Super Admin "-2 credits" |
| #11 | Collect later | FIXED |
| #12 / #13 | নাম | PARTLY — sidebar = header, কিন্তু tab title সবসময় "BINGI", body-তে "Other Service", "Communication Center" |
| #14 | তারিখ format | PARTLY |
| #15 | টাকা format | PARTLY — screen ৳, receipt "BDT 450.00" |
| #16 | Number format | NOT FIXED (OSO-2026-…, CB-2026-… বনাম WBK-53-…, FO-53-…) |
| #73 ঝুঁকি | Stock minus | NOT FIXED — "Allow negative" OFF থাকলেও Lemon 2 → -1 |

## বড় নতুন সমস্যা
1. **P0 (Super Admin):** নতুন room type approval global queue-তে আসে না ("0 waiting"), শুধু hotel-এর Rooms tab-এ — approve মিস হবে।
2. **P1:** Package 10/10-এ type add করলে screen "Not saved", কিন্তু server-এ তৈরি হয়ে যায়। 0 room দিয়ে save হয় না, upgrade link নেই।
3. **P1:** Booking Details-এ তারিখ একদিন আগে ("30 Nov 2026 / 2026-11-29") — timezone।
4. **P1:** Stock approval-এই কাটে, setting বলে "When fulfilled"; negative stock আটকায় না।
5. **P1:** Messaging "34 of 34 on" বলে, অথচ restaurant-এর 12টা alert "turned off", toggle নেই।
6. **P1:** Booking confirmation SMS বন্ধ করা যায় না (tick greyed)।
7. **P1 (Super Admin):** KYC "Verified" কিন্তু trade licence / registration "Not Provided"। Home load ~24s; hotel count 47 বনাম 37; MRR tile-এ booking value।
8. **P2:** Dashboard available 9, Accommodation 8; "Receipt preview" সাথে সাথে print dialog খোলে; maintenance cancel করা যায় না।

## Owner-এর জন্য
- Owner email **nazmul2@gmal.com** (gmal) — সব email SMTP 550-এ ফেরত আসছে। ঠিক করতে হবে।
- Bingi By room package 10/10 পূর্ণ — নতুন room দিতে package বাড়াতে হবে (payment, আমরা করিনি)।
- QA data মুছতে হলে প্রতিটা file-এর শেষে list আছে।
