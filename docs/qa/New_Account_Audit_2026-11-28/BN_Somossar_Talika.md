# BinGi HMS — সমস্যার তালিকা (নতুন account, 28 Nov 2026)

মোট **220টি সমস্যা**: 🔴 P0 **7টি** · 🟠 P1 **95টি** · 🟡 P2 **118টি** (দ্বিতীয় দফার ৬টা নতুন সমস্যা সহ, নম্বর 215–220)। দুই বা তিন agent একই সমস্যা পেলে সেটা একবারই লেখা হয়েছে।
Property: **Hotel Noorjahan (HTL-000052)**, plan BinGi Ultra, owner login Kawsar Alam, business date 28 Nov 2026।
Test হয়েছে live **hms.bingi.app**-এ, ৫ জন QA agent (A–E) দুই session-এ (18:15–19:00 ও 20:15–21:02)।

---

## 🔴 P0 — সবার আগে ঠিক করতে হবে

1. **New booking page-এ room বাছলেই crash করে।** শুধু Walk-in কাজ করে, ফলে ভবিষ্যতের, multi-room, meal বা discount দিয়ে booking করা যায় না; Calendar থেকে "Book unit" চাপলেও একই — ৫ বার চেষ্টায় ৫ বারই "This page couldn't load"। `(A-BKG-P0-01)`
2. **Cleaning বাকি থাকলে room কোনো তারিখেই বিক্রি হয় না,** ডিসেম্বর বা জানুয়ারির তারিখেও "Full" দেখায়। একটা check-out হলেই room সব ভবিষ্যৎ তারিখ থেকে বিক্রির বাইরে চলে যায়; নতুন account-এ ৪টা room-এর মধ্যে মাত্র ১টা বিক্রি করা যাচ্ছিল (A ও B দুজনেই পেয়েছে)। `(A-BKG-P0-02, B-HK-P0-01)`
3. **"Add maintenance" form-এ কোনো room-ই আসে না।** Room list খালি ("No options matched your search."), তাই নতুন account-এ এই form দিয়ে maintenance খোলাই যায় না। `(B-HK-P0-02)`
4. **Discount campaign-এ "Save draft" চাপলে সেটা draft না হয়ে সরাসরি "Scheduled" হয়ে যায়।** আজকের তারিখ দিলে draft ভেবে রাখা offer সঙ্গে সঙ্গে live হয়ে সব room-এর দাম বদলে দেবে। `(B-RATE-P0-01)`
5. **Restaurant-এর খাবার guest-এর room bill-এ যোগ করা যায় না।** POS-এ Room Service-এর room list খালি, "Send for approval" বন্ধ থাকে; "Post to Room"-এ লেখা আসে "No eligible room stay linked" — in-house guest-এর booking bill একটুও বাড়ে না। `(C-MEAL-P0-01)`
6. **Other Services-এর cash বিক্রি Cashbox-এর হিসাবের তালিকায় ওঠে না, অথচ drawer-এর balance বাড়ে।** ৳2,400 cash sale (আর ৳405 বিক্রি + ফেরত) কোনো লাইনে নেই; ফলে Cashbox log বলে ৳24,330.45, drawer বলে ৳26,730.45 — ৳2,400 এর কোনো ব্যাখ্যা নেই (C ও D দুজনেই পেয়েছে)। `(C-SRV-P0-01, D-CASH-P0-02)`
7. **নতুন Ultra hotel কোনো email বা SMS পাঠাতে পারে না।** Plan-এ email ও SMS credit ০, কেনার মতো কোনো pack-ও নেই; আজকের ৮০টা message-এর ৮০টাই skip হয়েছে, guest-এর booking confirmation সহ। `(E-COM-P0-01)`

---

## 🟠 P1 — টাকা ও হিসাবের ভুল

8. **আগেভাগে check-out করলেও পুরো stay-এর টাকা চুপচাপ ধরা হয়।** ৩০ Nov পর্যন্ত থাকার guest ২৮ Nov চলে গেলেও ২ রাতের পুরো টাকা due থাকে, কিছু জিজ্ঞেস করে না; header ও invoice-এ check-out তারিখ ৩০ Nov-ই থাকে। `(A-BKG-P1-04)`
9. **Cancel করা booking-এর টাকা ৫ জায়গায় ৫ রকম দেখায়, আর বাকি cancellation fee নেওয়ার কোনো উপায় নেই।** Advance ৳2,000, fee ৳5,000 — header-এ balance ৳3,000, Bill tab-এ ৳3,750, list-এ "Paid"; ৳3,000 নেওয়ার কোনো Payment button নেই, "To collect"-এও আসে না। `(A-BKG-P1-05)`
10. **Invoice-এ ভুল লেখা।** Walk-in booking-এ লেখা "Source: Online"; booking বলে "Not issued yet" অথচ invoice-এ নম্বর আর "Issued" তারিখ আছে; দুটো payment-এর জায়গায় একটা দেখায়; আগে check-out হলেও তারিখ ৩০ Nov। `(A-BKG-P1-06)`
11. **Booking-এর bill screen-এ VAT আর service charge আলাদা করে দেখায় না।** শুধু "Accommodation BDT 4,600 · Total (tax inclusive)" — অথচ invoice-এ ৪,০০০ + ২০০ + ৪০০ ভাগ করা আছে। `(A-BKG-P1-07)`
12. **"Stay & room" tab-এ room total discount ছাড়া দেখায়।** ৳1,150 discount দেওয়ার পরও "Room total BDT 11,500" (আসল ৳10,350); in-house guest-এর badge-এ লেখা "Reserved"। `(A-BKG-P1-14)`
13. **Payments-এর Transactions list প্রতি payment নয়, প্রতি booking-এ একটা লাইন দেখায়।** একই booking-এর ৳3,000 advance আর ৳7,350 final এক লাইনে মিশে যায়; টাকা না দেওয়া booking-ও "transaction" হিসেবে আসে; CSV-তেও একই (A ও D দুজনেই পেয়েছে)। `(A-PAY-P1-01, D-PAY-P1-02)`
14. **Payments-এর "Total Revenue"-তে cancel করা booking-এর পুরো টাকা ধরা হয়।** Cancel হওয়া booking-এর ৳5,750 পুরোটাই আয়ে আছে (রাখা fee মাত্র ৳2,000), ফলে Tk. 39,500 দেখায় (D-ও একই পেয়েছে)। `(A-PAY-P1-03)`
15. **Payments page-এ restaurant আর services-এর টাকা নেই।** শুধু booking-এর টাকা দেখায় — ২০:৩০-এ ৳16,950 দেখাচ্ছিল, অথচ hotel আসলে পেয়েছিল ৳22,387.38। `(D-PAY-P1-07)`
16. **Restaurant Reports-এ cancel ও approve না হওয়া order-ও বিক্রিতে ধরা হয়।** "By channel"-এ ৳3,445.63 (cancel ৳454.25 সহ), "Sales by day"-এ approve না হওয়া order সহ ৳3,037.38; cancel order-এর balance ৳46 / ৳299 / ৳109.25 দেখায়। আসল বিক্রি ৳2,991.38। `(C-MEAL-P1-01)`
17. **Menu item-এর "discount price" কখনো ব্যবহার হয় না।** Lassi ৳95, discount price ৳85 — POS, order আর guest QR menu সব জায়গায় ৳95-ই নেয়। `(C-MEAL-P1-02)`
18. **"Collect payment now" চাপলে order approve হওয়ার আগেই cash নিয়ে নেয়।** Order তখনো "waiting approval", অথচ paid; পরে reject হলে টাকা ফেরতের কোনো নিয়ম নেই। `(C-MEAL-P1-06)`
19. **Services-এর cash বিক্রি Finance ledger-এ ওঠে না।** ৳2,400 cash sale-এর কোনো payment লাইন নেই (দ্রষ্টব্য: D-এর মতে desk-এ নেওয়া cash Finance-এ না যাওয়াই ঠিক — নিয়মটা ঠিক করে নিতে হবে)। `(C-SRV-P1-01)`
20. **Inventory-তে মাল receive করলে supplier-এর বকেয়া bill কোনো হিসাবে আসে না।** ৪টা GRN-এ Hamim-এর ৳6,870 পাওনা; bill শুধু "Supplier bills" tab-এ দেখায়, pay না করা পর্যন্ত expense বা "Due Amount"-এ আসে না — এখনো ৳3,150 কোথাও নেই (C ও D দুজনেই পেয়েছে)। `(C-INV-P1-01, D-EXP-P1-07)`
21. **বন্ধ করা দিন আবার খুললে আগের closing-এর হিসাব মুছে যায়।** গোনা টাকা, ৳87.07 ঘাটতি, ৳600 bank deposit, পরের দিনের জন্য রাখা ৳2,000 — সব খালি হয়ে যায়, Closed days থেকেও দিনটা হারিয়ে যায়। `(D-CASH-P1-05)`
22. **Cashbox-এর Today card শুধু শেষ ৩০টা লেনদেন দিয়ে Cash in / Cash out গোনে।** ৩৬টা লেনদেনের দিনে "Where cash went"-এ Maintenance ৳4,001 দেখায় (আসল ৳6,001), Utilities হারিয়ে যায়। `(D-CASH-P1-07)`
23. **পুরনো তারিখের দিন বন্ধ করলে রাখা cash চুপচাপ আজকের খোলা drawer-এ ঢুকে যায়।** ৳6,000 কিছু না জিজ্ঞেস করে আজকের box-এ যোগ হয়েছে, আর আজকের opening float দিনের মাঝখানে ০ থেকে ৳6,000 হয়ে গেছে। `(D-CASH-P1-08)`
24. **খালি cashbox-এ শুধু একটা সংখ্যা লিখলেই সেটা আসল টাকা হয়ে যায়।** কোনো cash in ছাড়া "counted ৳35,610" লিখে দিন বন্ধ করা গেছে, আর সেই টাকা পরের দিনের float হয়ে গেছে। `(D-CASH-P1-09)`
25. **দিন বন্ধের ঘাটতি বা বাড়তি টাকা কোনো report-এ ওঠে না।** ৳87.07 কম পড়লে সেটা শুধু Closed days-এর লাইনে থাকে, Movements বা Reports-এ নেই — টাকাটা হিসাব থেকে উধাও। `(D-CASH-P1-10)`
26. **Pay করা cash expense-এর amount বাড়ালে drawer থেকে বাড়তি টাকা চুপচাপ কেটে নেয়।** ৳350-এর paid expense ৳500 করতেই আরও ৳150 cashbox থেকে বেরিয়ে গেছে, কোনো সতর্কবার্তা ছাড়া। `(D-EXP-P1-04)`
27. **Expense-এর total কমিয়ে paid-এর সমান করলেও "To pay" থেকে যায়।** ৳1,200 থেকে ৳200 (পুরোটা paid) করার পর due ০, তবু status "approved / To pay"। `(D-EXP-P1-06)`
28. **Expenses Overview-এর "Net" card unpaid bill-ও বাদ দেয়।** Collected থেকে শুধু paid নয়, approved কিন্তু না দেওয়া ৳14,399-ও কাটে — Net দেখায় −৳8,200.87, আসলে +৳6,198.13। `(D-EXP-P1-02)`
29. **Finance-এর Commissions tab hotel-এর নিজের cash-কে "Hotel payable" বলে।** "Hotel payable Tk. 17,987.38" দেখায় (পরে ৳28,956.38), অথচ টাকাটা আগেই drawer-এ আছে আর Overview বলে ০.০০ — owner ভাববে BinGi তাকে টাকা দেবে। `(D-FIN-P1-04)`
30. **Billing-এ "Monthly billing" লেখা, কিন্তু next bill ৯ মাস পরে।** "Next bill 28 Aug 2027 · Renews 28 Aug 2027", ভেতরে period শেষ 28 May 2027 — তিনটা আলাদা তারিখ, কোনটা আসল বোঝা যায় না। `(D-BILL-P1-03)`
31. **Reports-এর "Expenses" সব expense ধরে — pending, rejected, unpaid সহ।** খালি account-এ একটা pending ৳2,500-এই Net Cash −৳2,500; শেষে ৳40,162.25 দেখায়, অথচ আসলে দেওয়া হয়েছে ৳22,353.25। `(D-REP-P1-01)`
32. **Reports-এর "Net Cash" আসলে cash নয়।** দেখায় −৳12,015.87, অথচ আসল cash হিসাব +৳14,945.88 (পাওয়া ৳28,551.38 − cash খরচ ৳13,605.50)। `(D-REP-P1-02)`
33. **Master Sales-এর "Cashbox In" অন্য দিনের box, float আর carry-over মিলিয়ে ফেলে।** আজকের box-এ ঢুকেছে ৳31,032.94, report বলে ৳68,342.94। `(D-REP-P1-10)`
34. **"Outstanding Due"-তে cancel করা খাবার ও service order-ও বাকি হিসেবে ধরা হয়।** আসল বাকি ৳13,050, report বলে ৳13,909.25 (+৳859.25)। `(D-REP-P1-11)`
35. **Refund দুবার কাটা হয়।** ৳405 ফেরত Collections থেকে একবার বাদ গেছে, তারপর Net Cash থেকে আবার ৳405 কাটে। `(D-REP-P1-12)`
36. **Payment methods table-এ "Cash" দুবার আসে।** "Cash" আর "cash" দুই লাইনে — service-এর টাকা ছোট হাতের "cash" নামে জমা হয়। `(D-REP-P1-03)`
37. **Master Sales-এর "Completed Expenses" আংশিক pay করা expense ধরে না।** ৳5,401.50 দেখায়, তখন আসলে দেওয়া হয়েছিল ৳14,602.50। `(D-REP-P1-06)`
38. **Dashboard-এর "Room revenue today" আসলে পুরো booking-এর মূল্য।** ২ রাতের দুটো booking-এর পুরো ৳21,050 দেখায় (পাওয়া গেছে ৳7,600), আর একজন check-out করতেই কমে ৳19,900 হয়। `(E-DASH-P1-01)`
39. **Payroll joining date মানে না।** ১৫ Nov-এ যোগ দেওয়া staff-কে পুরো মাসের ৳30,000 দেয়, কোনো pro-rate বা সতর্কবার্তা নেই। `(E-HR-P1-03)`
40. **Attendance-এর কোনো প্রভাব payroll-এ নেই, আর সেটা কোথাও বলাও নেই।** ৩ দিন absent, ১৫০ মিনিট late, half day — বেতন একই থাকে। `(E-HR-P1-04)`

---

## 🟠 P1 — কাজ ঠিকমতো হয় না

### Bookings
41. **Cleaning বাকি এমন room-এর অবস্থা তিন screen-এ তিন রকম।** Room page বলে "Out of order", Room board বলে "Free · Ready to sell", New booking ও Calendar বলে "Full"; list বলে "1 room free tonight" অথচ board বলে Free 3। `(A-BKG-P1-01)`
42. **"Arrivals today" এমন guest-কেও গোনে যারা আগেই check-in করেছে।** দুজন in-house, আসার কেউ বাকি নেই — তবু "Arrivals today 2"; Calendar বলে "Arriving today 0"। `(A-BKG-P1-02)`
43. **Discount দেওয়া booking-এর তারিখ বদলানো যায় না, আর drawer আটকে যায়।** Error message এমন tab-এর নাম বলে ("Charges & Folio") যেটা নেই; X, Cancel, Esc কাজ করে না, বের হতে গেলে "Leave site?" আসে। `(A-BKG-P1-03)`
44. **কোনো ID ছাড়াই guest check-in করা যায়।** একটা tick দিলেই check-in হয়ে যায় (৩ বারে ৩ বার); পরে guest list-এ লেখা আসে "In house without ID"। `(A-BKG-P1-08)`
45. **Take payment-এ "Cash received" ঘর ভরা মনে হয়, কিন্তু আসলে খালি।** ধূসর "3000.00" শুধু placeholder; চাপলে error আসে "Cash received must be at least the amount."। `(A-BKG-P1-09)`
46. **ছোট screen-এ (500 px) booking-এর "⋯" menu screen-এর বাইরে খোলে।** Change dates, Move unit, Cancel booking চাপাই যায় না। `(A-BKG-P1-11)`
47. **আসার দিনেই, দিন বন্ধের আগে "No-show" করার option দেয়।** রাত ৮:২৯-এ arrival day-তেই No-show tab খোলা ছিল। `(A-BKG-P1-12)`
48. **Owner নিজের cancel request নিজেই approve করতে হয়।** একই মানুষকে "Request approval" তারপর "Approve request" — দুটো বাড়তি click। `(A-BKG-P1-13)`

### Guests
49. **Cancel হওয়া booking guest-এর history-তে নেই।** যে booking-এ ৳2,000 রাখা হয়েছে সেটা guest profile-এ দেখায় না, "Paid so far"-এও সেই টাকা নেই। `(A-GST-P1-01)`
50. **পুরনো guest-এর phone নম্বরে অন্য নাম দিলে কিছু না জিজ্ঞেস করে পুরনো guest-এর সাথে জুড়ে দেয়।** "Selim"-এর booking "Karim"-এর profile-এ চলে গেছে, সাথে "Returning Guest" badge। `(A-GST-P1-02)`

### Payments
51. **"To collect"-এ থাকার তারিখ এক দিন আগে দেখায়।** ২৮–৩০ Nov-এর stay দেখায় "2026-11-27 to 2026-11-29", ৩–৬ Dec দেখায় "2026-12-02 to 2026-12-05" (A ও D দুজনেই পেয়েছে)। `(A-PAY-P1-02, D-PAY-P1-04)`
52. **নতুন property-তে payment method শুধু "Cash"।** bKash বা bank নেই, আর কোথায় যোগ করতে হবে তারও কোনো ইঙ্গিত নেই। `(A-BKG-P1-10)`
53. **URL-এ "?tab=" থাকলে Payments-এর tab আর চাপা যায় না।** Refunds-এ আটকে থাকে, parameter ছাড়া page খুললে তবেই ঠিক হয়। `(D-PAY-P1-06)`

### Rooms
54. **নতুন room type BinGi approve না করা পর্যন্ত একদম অচল।** বিক্রি, cleaning, block — কিছুই করা যায় না; কতদিন লাগবে, কাকে বলতে হবে, কোনো button বা খবর নেই (২ ঘণ্টার বেশি PENDING ছিল)। `(B-ROOM-P1-01)`
55. **শুধু cleaning বাকি এমন room-এর card-এ "Out of order" লেখা।** ৩টা card-এ ভুল badge, অথচ একই page-এ Out of order সংখ্যা ০। `(B-ROOM-P1-02)`
56. **Approve না হওয়া type-এর draft room-ও package-এর room limit খরচ করে।** বিক্রি করা যায় না এমন ২টা draft room ১৭-এর মধ্যে ২টা জায়গা নিয়ে নিয়েছে (৪ থেকে ৬ in use)। `(B-ROOM-P1-03)`

### Housekeeping
57. **Maintenance খোলার দুটো আলাদা form, দুটোর ঘর আলাদা।** "Unit maintenance" আর "Add maintenance" — একই কাজের জন্য দুই form, একটা আবার খালি। `(B-HK-P1-01)`
58. **Out of order-এ শুরুর তারিখ দেওয়া যায় না।** শুধু "কবে ঠিক হবে" দেওয়া যায়, তাই ১০–১২ Dec-এর মতো আগাম renovation block বসানো যায় না। `(B-HK-P1-02)`

### Rates & Discounts
59. **Campaign কোনো নির্দিষ্ট room type-এ সীমিত করা যায় না।** "No room types found" দেখায়, অথচ ৫টা type আছে — নতুন account-এ discount দিলে সব room-এ দিতে হয়। `(B-RATE-P1-01)`
60. **Rate calendar-এ booking ছাড়া শুধু ময়লা room "Sold out" আর "Occupancy 100%" দেখায়।** Deluxe Room-এ একটাও booking নেই, তবু সব রাত sold out। `(B-RATE-P1-02)`

### Restaurant
61. **বন্ধ করা (unavailable) খাবারের order-ও server নিয়ে নেয়।** POS-এ Fish Fry লুকানো, কিন্তু সরাসরি পাঠালে ৳299-এর order তৈরি হয়ে গেছে। `(C-MEAL-P1-03)`
62. **Room Service-এর guest list-এ check-in না করা booking-ও আসে।** শুধু Confirmed থাকা WBK-2026-000108 তালিকায় ছিল। `(C-MEAL-P1-04)`
63. **Menu-তে "Add sizes"-এর নামের ঘর এত ছোট যে লেখা দেখা যায় না, আর ভুল নাম save হয়।** আগে থেকে "Regular / Large" বসানো থাকে; "Half / Full" লিখলে save হয় "HalfRegular / FullLarge"। `(C-MEAL-P1-05)`
64. **খাবারের bill-এ আংশিক বা ভাগ করে payment নেওয়া যায় না, method শুধু Cash।** Amount বদলানো যায় না, cash + bKash ভাগ নেই, অন্য method কোথায় যোগ করবে তাও বলে না। `(C-MEAL-P1-07)`
65. **POS-এ guest আর room-এর dropdown খোলা থেকে যায়, একটার ওপর আরেকটা চেপে বসে।** Order পাঠানোর পরও, refresh-এর পরও cart ঢেকে রাখে। `(C-MEAL-P1-08)`

### Services
66. **৳0-এর ফ্রি service (যেমন Welcome Drink) cash sale হিসেবে রাখা যায় না।** Error আসে "Cashbox movement amount must be greater than zero.", order save হয় না। `(C-SRV-P1-02)`
67. **কাউকে assign না করা নতুন order সোজা "Active"-এ চলে যায়।** "To assign" বা "New request" বলে কিছু নেই। `(C-SRV-P1-03)`
68. **Order details-এ Assign বা Start button নেই।** শুধু "Mark done"। `(C-SRV-P1-04)`
69. **Service বিক্রিতে শুধু Cash, পরে টাকা নেওয়ার option নেই।** "Cash sale · paid now" ছাড়া আর কিছু নেই। `(C-SRV-P1-05)`
70. **Service-এ "কিসের হিসাবে দাম" (ঘণ্টা / জন / trip) বেছে নেওয়া যায় না, সময় শুধু লেখা।** "45" লিখলে "45"-ই থাকে — মিনিট না ঘণ্টা বোঝা যায় না। `(C-SRV-P1-06)`

### Inventory
71. **Wastage কোনো কারণ না লিখেই save হয়ে যায়।** History-তে note "-"। `(C-INV-P1-02)`
72. **Issue / Wastage form-এ supplier আর cost-এর ঘর আছে, আর লেখা ভুল।** বলে "cost এখানে দিলে item-এর cost বদলে যাবে", কিন্তু আসলে বদলায় না; receive-এও আসলে গড় দাম হয়। `(C-INV-P1-03)`
73. **POS-এ খাবার বিক্রি হলেও stock কমে না।** ২টা Fried Rice বিক্রির পরও Rice ৩৩ kg-ই; recipe-এর সাথে menu item-এর কোনো যোগ নেই। `(C-INV-P1-04)`
74. **Purchase order, Receive, Recipe, Stock count-এর drawer-এর শিরোনাম আর X top bar-এর নিচে ঢাকা পড়ে।** শুধু নিচের ছোট লেখা দেখা যায়। `(C-INV-P1-05)`

### Cashbox
75. **Supplier টাকা ফেরত দিলে Cashbox-এর "Cash in"-এ তার জন্য কোনো কারণ নেই।** শুধু float, owner, bank, change, other। `(D-EXP-P1-03)`

### Expenses
76. **Approval-এর কোনো নিয়ম চালু না থাকলেও নতুন expense "Waiting approval" দেখায়, আবার pay-ও করা যায়।** নিয়ম "Off", তবু "Needs approval · Approve" আসে; approve ছাড়াই pay হয়ে যায়, "Approved by" খালি। `(D-EXP-P1-05)`
77. **Expense-এ "Change status" dropdown দিয়ে নিষিদ্ধ status-এও বদলানো যায় বলে দেখায়।** Draft / Waiting / Approved / Paid / Rejected সব একসাথে — শুধু Approve / Reject / Pay button থাকা উচিত। `(D-EXP-P1-01)`

### Finance
78. **URL-এ "?tab=" থাকলে Finance-এর ৭টা tab আর চাপা যায় না।** Payouts-এ আটকে থাকে। `(D-FIN-P1-05)`

### Dashboard
79. **Dashboard HR-এর attendance দেখে না।** ১ জন late, ১ জন absent — তবু "0 attendance exceptions" আর "Staff on duty 0"। `(E-DASH-P1-02)`

### Staff/HR
80. **Ultra plan-এ এখনো Easy / Full HR switch দেখায়।** Ultra মানেই Full HR, switch থাকার কথা নয়। `(E-HR-P1-01)`
81. **Staff-এর phone "123" দিলেও save হয়ে যায়।** "Staff member added." আসে। `(E-HR-P1-02)`
82. **Staff যোগ করার পরপরই People page crash করে।** পুরো সাদা page "This page couldn't load"; দ্বিতীয়বার খুললে ঠিক হয়। `(E-HR-P1-05)`
83. **Absent staff-কে Housekeeping-এ "Free" দেখায়।** আজ absent Rina-কে কাজ দেওয়ার জন্য free হিসেবে দেখাচ্ছিল। `(E-HR-P1-06)`
84. **Front Office role-এ payment নেওয়ার অনুমতি নেই।** Desk-এ check-in-এর সময় টাকা নিতে হয়, কিন্তু role-এ payment permission নেই। `(E-HR-P1-07)`

### Communication
85. **Overview বলে message গেছে, আসলে একটাও যায়নি।** "Sent today 50" আর "Every message in the last 30 days went out", অথচ delivery report বলে ০ sent, ৮০ skipped। `(E-COM-P1-01)`
86. **চালু automatic message-এর সংখ্যা দুই জায়গায় দুই রকম।** Communication Center বলে ৫০, Settings › Guest messages বলে "35 of 44"। `(E-COM-P1-02, E-SET-P1-04)`
87. **Hotel-কে BinGi-র নিজের system message-ও দেখায়।** KYC, Hotel Admin Credentials ইত্যাদি, আর ৬৭টা তালাবন্ধ লাইন। `(E-COM-P1-03)`
88. **"Buy credits" চাপলে কিছুই কেনা যায় না।** Banner বলে credit কিনুন, page বলে "No packs offered"। `(E-COM-P1-04)`

### Website
89. **Website module বলে "● Live", কিন্তু link খুললে "Hotel not found"।** কখনো publish-ই হয়নি; bingi.com.bd/hotel/new-hotel-26 কাজ করে না। `(E-WEB-P1-01)`
90. **Website editor-এর preview-তেও "Hotel not found" দেখায়।** কী বদলাচ্ছি তা দেখার উপায় নেই। `(E-WEB-P1-02)`
91. **Website-এ ০টা room type দেখায়।** "No room types yet", অথচ Rooms-এ ৪–৫টা type আছে। `(E-WEB-P1-03)`
92. **Website-এর অবস্থা জায়গাভেদে আলাদা।** Dashboard বলে "Draft", Overview, Domain আর Theme বলে "Live"। `(E-WEB-P1-04, E-DASH-P1-03)`
93. **Booking Engine-এ BinGi-র fee (website booking 0.5%) দেখায় না।** শুধু Dashboard-এ দেখা যায়। `(E-WEB-P1-05)`

### Settings
94. **Activity log অসম্পূর্ণ আর পুরনো।** ১৮:২৮-এর পর আর কিছু নেই; শুধু cashbox লাইন — staff, attendance, leave, payroll, booking, check-in/out, order কিছুই ওঠে না। `(E-SET-P1-01)`
95. **"My preferences"-এ তারিখের format বদলালে save হয়, কিন্তু কোথাও কিছু বদলায় না।** `(E-SET-P1-02)`
96. **Bangla চালু করা যায় না।** Preference-এ Bangla save হয়, তবু screen ইংরেজিই থাকে; header-এর "EN" শুধু একটা link, switch নয়। `(E-SET-P1-03, E-GLB-P1-01)`

### পুরো app
97. **নিচের ডান কোণের "Pending Activity" box প্রতিবার page খুললেই আবার খুলে যায় আর কাজের জিনিস ঢেকে দেয়।** POS-এর Total ও "Send for approval", table-এর Actions, Calendar-এর legend ঢাকা পড়ে; একবার নিচে "⋯" চাপতে গিয়ে ভুল করে food order খুলে গেছে (A, C, E তিনজনই পেয়েছে)। `(C-MEAL-P1-09, E-DASH-P1-04, A-BKG-P2-12)`
98. **Sidebar-এর ৮টা নাম নতুন design থেকে আলাদা, আর ৩টা নিজের page-এর শিরোনামের সাথেও মেলে না।** যেমন sidebar "Meals" → page "Restaurant & Bar", "Staff" → "Team & HR", "Expenses" → "Operations"। `(E-GLB-P1-02)`

---

## 🟡 P2 — ছোট ভুল, লেখা ও UI/UX

### Bookings
99. **তারিখের change drawer-এ কাঁচা তারিখ আর "(s)" দেখায়।** "2026-11-28 → 2026-11-30 · 2 night(s)"। `(A-BKG-P2-02)`
100. **Cancel-এর কারণের ঘরে আগে থেকে লেখা থাকে, টাইপ করলে জুড়ে যায়।** "Guest requested cancellationQAN-A cancel test"। `(A-BKG-P2-03)`
101. **New booking-এর শিরোনাম আর দামের লেখা তারিখ বদলালে বদলে যায়।** প্রথমে "WHOLE UNITS · COTTAGE, VILLA, APARTMENT", পরে "ROOMS & UNITS"। `(A-BKG-P2-04)`
102. **Walk-in-এ guest বেশি দিলে total "৳0" হয়ে যায়।** দাম রেখে শুধু error দেখানো উচিত। `(A-BKG-P2-05)`
103. **"More unit tools"-এ developer-দের শব্দ।** "Allocation reconciliation", "Cross-booking conflicts", "Claim repair & history"। `(A-BKG-P2-06)`
104. **Check-out-এর পরও message-এ লেখা "your booking is confirmed … Check-in from 12:00"।** ধন্যবাদ / receipt-এর লেখা আসা উচিত। `(A-BKG-P2-07)`
105. **Cancel হওয়া booking-এ Discount, Add service, Edit rate button চালু থাকে।** `(A-BKG-P2-08)`
106. **Booking ও guest নম্বর অন্য property থেকে চলতে থাকে।** নতুন hotel-এর প্রথম booking WBK-2026-000107, প্রথম guest GST-00000106, invoice INV-2026-000216। `(A-BKG-P2-09)`
107. **Charge drawer-এ আগে থেকে ভুল লেখা বসানো।** Minibar charge-এ description "Late checkout requested"। `(A-BKG-P2-10)`
108. **Source filter-এ এমন channel দেখায় যেগুলো connect-ই হয়নি।** Booking.com, Agoda, Airbnb…। `(A-BKG-P2-11)`

### Guests
109. **ছোট ছোট ভুল লেখা।** "1 stays"; check-out হয়ে যাওয়া guest-কে "ID needed before check-in"; source "Hms"; আগে চলে গেলেও Last stay ৩০ Nov। `(A-GST-P2-01)`
110. **একই phone-এর error message দুবার আসে, আর page-এর ওপরে লুকিয়ে থাকে।** Save button নিচে, error ওপরে। `(A-GST-P2-02)`
111. **Phone-এর placeholder একজন আসল guest-এর নম্বর।** "01711-204518" = GST-00000105-এর নম্বর। `(A-GST-P2-03)`

### Payments
112. **KPI-এর নাম "Average Transaction", কিন্তু হিসাব per paid booking।** `(A-PAY-P2-01)`
113. **Payments CSV-তে BOM নেই।** Excel-এ খুললে Bangla / বিশেষ অক্ষর ভাঙতে পারে। `(D-PAY-P2-04)`
114. **Trend chart-এ October-এ টাকা দেখায়, অথচ account খোলা হয়েছে 28 Nov।** `(D-PAY-P2-05)`

### Rooms
115. **Fri-Sat দাম চালু করলে VAT সহ দাম বসে যায়।** Base ৳6,000-এ Fri-Sat ৳6,900 বসে। `(B-ROOM-P2-01)`
116. **Room নম্বর বাছার সময় package-এ কতটা বাকি তা বলে না।** প্রতি floor-এ "50 available", save করার সময়ই শুধু আটকায়; error-এও বলে না কতটা বাকি (১১)। `(B-ROOM-P2-02)`
117. **Approve না হওয়া type-এর draft room-এ "Publish" button আর "go on sale automatically" লেখা।** আসলে publish হবেই না। `(B-ROOM-P2-03)`
118. **Readiness details-এ developer-দের লেখা।** "Canonical accommodation workflow", "legacy mapped", "Version 1"। `(B-ROOM-P2-04)`
119. **Room numbers-এর status filter-এ ১১টা কাঁচা ছোট হাতের status।** available, reserved, dirty, hold…। `(B-ROOM-P2-05)`
120. **Add room type page-এ ছোট ছোট সমস্যা।** প্রায় ৩ সেকেন্ড খালি সাদা থাকে; বাঁ পাশের section nav ভুল জায়গা দেখায়; নম্বর chip সরে গিয়ে ভুল নম্বর বাছা হয়ে যায়; শুধু breakfast থাকলেও "Meals included"। `(B-ROOM-P2-06)`

### Housekeeping
121. **Duplicate task-এর message ভুল ধরনের task-এর নাম বলে, আর developer ID দেখায়।** "check-out cleaning task … tsk_t0tk2gg8", আসলে Custom cleaning। `(B-HK-P2-01)`
122. **Task card আর drawer-এ ছোট ভুল।** Step-এর নাম কেটে যায়, card-এ পুরো unit code (MAIN-F3-101304), task cancel করার উপায় নেই, sidebar badge একবার আসে একবার যায়। `(B-HK-P2-02)`

### Rates & Discounts
123. **Month stats-এর সংখ্যা একটা আরেকটার সাথে মেলে না।** "If every room sells ৳10,500" আবার "Room-nights left 0"। `(B-RATE-P2-01)`
124. **Rates page-এ ছোট ছোট সমস্যা।** Pending type "0 rooms" দেখায় ও edit করা যায়, approval-এর কথা নেই; cell-এ minimum stay দেখায় না; December দেখলেও "tonight" লেখা; "?tab=discounts" link কাজ করে না; campaign-এ দাম কত হবে তার preview নেই। `(B-RATE-P2-02)`

### Restaurant
125. **Tax ও service charge-এর নিয়ম owner বেছে নেয়নি।** Discount-এর পরও পুরো দামে tax/service; takeaway আর QR-এও ডিফল্টে 10% service। `(C-MEAL-P2-01)`
126. **Delivery বন্ধ থাকলেও POS-এ "Delivery" আর "New delivery" button।** `(C-MEAL-P2-02)`
127. **Deliver হওয়া order-এর timeline "Ready"-তে থেমে যায়।** Served / Paid step নেই। `(C-MEAL-P2-03)`
128. **Approvals আর Handover-এ খাবারের size দেখায় না।** "Full" শুধু note-এর ঘরে। `(C-MEAL-P2-04)`
129. **কম cash দিলে কিছু বলে না।** ৳701.50-এর bill-এ ৳500 দিলে "Change BDT 0.00", button বন্ধ, কত কম তা লেখা নেই; confirm tick নিজে থেকে উঠে যায়। `(C-MEAL-P2-05)`
130. **Guest QR-এ size ছাড়া খাবারেও "Size: Regular" দেখায়।** যেমন Tea। `(C-MEAL-P2-06)`
131. **Guest QR page-এর চেহারায় ভুল।** শুধু Cash চালু তবু বড় "Pay online" button; Tax আর VAT দুটো লাইন; header-এ table code; পেছনে vodka bottle-এর ছবি; official logo-র বদলে fork icon। `(C-MEAL-P2-07)`
132. **Reload-এর পর tab আর sub-menu-র ক্রম বদলে যায়, sidebar badge পুরনো থাকে।** Approve-এর পরও "Meals 1"। `(C-MEAL-P2-08)`
133. **লেখা আর format-এর ভুল।** "1 orders"; "BDT 701.5" আবার "BDT 701.50"; নাম Meals / F&B / Restaurant & Bar; time zone-এ UTC; কিছু না থাকলেও "match these filters"। `(C-MEAL-P2-09)`
134. **"Profit" ভুল হিসাবে।** Tax ও service সহ collected থেকে food cost বাদ — ৳2,024-এ profit ৳1,402 দেখায়। `(C-MEAL-P2-10)`
135. **Order নম্বর সব hotel মিলিয়ে চলে।** নতুন hotel-এর প্রথম order FO-2026-000085, takeaway OFO-2026-000016। `(C-MEAL-P2-11)`

### Services
136. **"Sales today"-তে booking-এ চার্জ করা service-ও আছে।** ৳4,305-এর মধ্যে ৳1,500 booking-এর। `(C-SRV-P2-01)`
137. **Paid cash sale cancel করলে কীভাবে টাকা ফেরত দেবে জিজ্ঞেস করে না।** Server নিজেই "Cash" বসিয়ে দেয়। `(C-SRV-P2-02)`
138. **Order details-এ একসাথে "On booking" আর "Payment: Unpaid", list হাতে refresh না করলে বদলায় না।** `(C-SRV-P2-03)`
139. **ছোট ভুল।** Breadcrumb শুধু "Dashboard"; order নম্বর এলোমেলো (OSO-YX4PPOSKHA); service-এ ডিফল্ট tax ০/০, অথচ Meals-এ ৫/১০। `(C-SRV-P2-04)`

### Inventory
140. **Transfer-এর পর History-তে একবার store-এর balance, একবার পুরো property-র balance।** ১৬ আর ২০ পাশাপাশি। `(C-INV-P2-01)`
141. **Stock KPI-র কথা পরস্পরবিরোধী।** "Low Stock 0", banner "1 item to reorder", আবার "Out of Stock 1"। `(C-INV-P2-02)`
142. **Issue drawer প্রথম item আর Main Store নিজে থেকে বেছে রাখে।** "Foultry Murgi · Balance 0 piece", অথচ তার stock অন্য store-এ। `(C-INV-P2-03)`
143. **SKU নিজে থেকে হয় না, আর unit-এর তালিকা ছোট।** SKU-র জায়গায় "kg" দেখায়; screen-এ ৫টা unit, অথচ server যে কোনো লেখা ("gram") নেয়। `(C-INV-P2-04)`
144. **ছোট UI ভুল।** Cost ঘরে "060"; drawer-এর পেছন কালো; breadcrumb "Dashboard > Purchase"; COGS-এ "Uncategorized"। `(C-INV-P2-05)`
145. **Stock count-এর সব লাইন না ভরলে post করা যায় না, আর post-এর আগে review নেই।** এক click-এই post। `(C-INV-P2-06)`

### Cashbox
146. **"1 earlier day is still open" banner সেই দিনের নিজের page-এই দেখায়।** `(D-CASH-P2-05)`
147. **একই কাজের দুই নাম।** Mark paid-এ "Expense", Pay part-এ "Expense Adjustment"। `(D-CASH-P2-06)`
148. **পুরনো দিন খুলতে গেলে বলে "adjustment workflow ব্যবহার করুন" — অথচ এমন কিছু নেই।** `(D-CASH-P2-07)`
149. **Cashbox-এর লাইনে কার কাছ থেকে টাকা আর note দেখায় না।** `(D-CASH-P2-01)`
150. **Cashbox-এর breadcrumb শুধু "Dashboard"।** `(D-CASH-P2-02)`
151. **Cashbox-এ তারিখ আমেরিকান format-এ।** "11/28/2026, 6:26:10 PM"। `(D-CASH-P2-03)`
152. **Cashbox-এর পরের page-এর link "http://" দিয়ে (https নয়)।** `(D-CASH-P2-04)`

### Expenses
153. **Categories tab খালি, অথচ form-এ তৈরি category আছে।** "No categories yet", কিন্তু dropdown-এ Staff Salary, Utilities…। `(D-EXP-P2-04)`
154. **একটা bill অর্ধেক cash, অর্ধেক bKash-এ দেওয়া যায় না।** `(D-EXP-P2-05)`
155. **Sidebar-এর "accounts" link Overview খোলে।** `(D-EXP-P2-06)`
156. **Paid expense-এর তারিখ পরের বছরে সরানো যায়; rejected expense কোনো কারণ ছাড়াই আবার approve হয়।** `(D-EXP-P2-07)`
157. **Page-এর শিরোনাম "Operations", sidebar বলে "Expenses"।** `(D-EXP-P2-01)`
158. **Audit log-এ একই কাজ দুবার, আর কোড-amount ছাড়া।** "created" + "created expense", "Expense #24"। `(D-EXP-P2-02)`
159. **New expense-এর placeholder-এ "salary payout"।** `(D-EXP-P2-03)`

### Finance
160. **Subscription invoices tab পুরো ফাঁকা, কোনো লেখাও নেই।** অথচ Billing-এ দুটো invoice আছে। `(D-FIN-P2-05)`
161. **Finance-এ ৭টা tab, design-এ ৪টা।** Commissions, Refunds, Subscription invoices বাড়তি। `(D-FIN-P2-06)`
162. **ফেরত দেওয়া ৳405 commission gross-এ থেকে যায়।** Gross ৳28,956.38, হওয়ার কথা ৳28,551.38। `(D-FIN-P2-07)`

### Reports
163. **Payment report-এর ভাগ ভুল।** Walk-in-এর পুরো payment (৳4,600, ৳5,750) "Other collections"-এ; ভাগগুলোর যোগফল collected-এর চেয়ে ৳405 বেশি। `(D-REP-P2-06)`
164. **তারিখের filter-এ ভুল।** "last 30 days" শুধু আজকের দেখায়; উল্টো তারিখ নিলে কিছু বলে না; ভুল তারিখ দিলে server error (500)। `(D-REP-P2-04)`
165. **"Outstanding Due" তারিখ বদলালেও একই থাকে, আর সেটা বলা নেই।** গত মাস বা ভবিষ্যৎ — সবসময় একই সংখ্যা ("as of today" লেখা দরকার)। `(D-REP-P2-05)`
166. **Booking report-এ কাঁচা status "CHECKED OUT"।** `(D-REP-P2-01)`
167. **Excel export-এ টাকা সংখ্যা নয়, লেখা হিসেবে।** "BDT 25,337.38" — যোগ-বিয়োগ করা যায় না। `(D-REP-P2-02)`
168. **PDF export ভারী (~0.9 MB) আর তাতে Bangla font নেই।** `(D-REP-P2-03)`

### Billing
169. **নতুন owner Billing খুলেই দেখে দুটো Cancelled ৳11,425 bill।** এক দিনের account-এ — কারণ লেখা নেই। `(D-BILL-P2-03)`
170. **Booking fee-র পাশে নাম নেই।** শুধু "4% · 0.5% · 0%" — কোনটা Marketplace, Website, Walk-in বলা নেই। `(D-BILL-P2-01)`

### Dashboard
171. **"Arriving today" তালিকায় check-in ও check-out হয়ে যাওয়া guest-ও থাকে, Room ঘরে "—"।** `(E-DASH-P2-01)`
172. **Plan-এর নাম "BinGi Ultra", ভেতরের কোড PLAN_ENTERPRISE।** `(E-DASH-P2-02)`

### Staff/HR
173. **যোগ দেওয়ার তারিখের আগের attendance-ও নেয়।** ১৫ Nov যোগ দেওয়া staff-এর ১০ Nov attendance save হয়েছে। `(E-HR-P2-01)`
174. **Salary লেখার পরও "Basic salary is required." থেকে যায়।** `(E-HR-P2-02)`
175. **Login নেই এমন staff-এর menu-তে "Reset password"।** `(E-HR-P2-03)`
176. **Leave balance-এর বেশি request নেয়, আটকায় শুধু approve-এর সময়।** ১০ দিনের balance-এ ১২ দিন pending। `(E-HR-P2-04)`
177. **Leave pro-rate হয় না, আর leave form আজকের বদলে কালকের তারিখে খোলে।** `(E-HR-P2-05)`
178. **Staff deactivate করলেও draft payroll-এ কোনো "আবার হিসাব করুন" সংকেত আসে না।** `(E-HR-P2-06)`
179. **Payroll run-এর page-এ sidebar-এ Overview আর Payroll দুটোই highlight।** `(E-HR-P2-07)`
180. **নতুন account-এ মাত্র ৩টা role, আর department, shift, leave type কিছুই আগে থেকে নেই।** `(E-HR-P2-08)`
181. **Employee ID-তে কাঁচা "usr_183"।** `(পুরনো E-HR-P2-01)`
182. **Department-এর dropdown খালি, যোগ করার উপায়ও নেই।** `(পুরনো E-HR-P2-03)`
183. **Roster-এ কিছু না থাকলেও "Publish roster" চালু।** `(পুরনো E-HR-P2-05)`
184. **Payroll drawer-এ পুরনো module-এর নাম।** "A salary already paid in Operations…"। `(পুরনো E-HR-P2-06)`
185. **Payroll-এ টাকার format বাকি app থেকে আলাদা।** "3,94,000", ৳ চিহ্ন নেই, column-এ "(BDT)"। `(পুরনো E-HR-P2-07)`
186. **Breadcrumb "Staff › Details"।** `(পুরনো E-HR-P2-08)`

### Communication
187. **History-তে নকল email ঠিকানা দেখায়।** "8801863571491@phone.bingi"-কে "emailed" দেখায়। `(E-COM-P2-01)`
188. **Message skip হওয়ার কারণ ভুল আর developer-ভাষায়।** "SMS channel disabled or gateway not configured.", আসল কারণ credit নেই। `(E-COM-P2-02)`
189. **Hotel message-এর template দেখার (preview) কোনো উপায় নেই।** `(E-COM-P2-03)`

### Website
190. **Website-এর ঠিকানা "new-hotel-26", hotel-এর নাম থেকে নয়।** হওয়া উচিত hotel-noorjahan। `(E-WEB-P2-01)`
191. **Headline counter খালি ঘরেও placeholder গুনে "15/70" দেখায়।** `(E-WEB-P2-02)`
192. **Onboarding-এর পর একটা theme change (ESCAPE → CITY) unpublished পড়ে থাকে।** নতুন account-এ শুরুতেই "1 change not published"। `(E-WEB-P2-03)`
193. **Publish না করা website-এও "Taking bookings / Accepting" লেখা।** `(E-WEB-P2-04)`
194. **Website-এর কোনো page-এ sidebar-এ "Website Management" highlight হয় না।** `(পুরনো E-WEB-P2-01)`
195. **SEO-তে "{{page}} becomes the page name" — template-এর কোড দেখায়।** `(পুরনো E-WEB-P2-03)`
196. **Theme thumbnail-এ demo লেখা।** "Stay in the heart of Kolatoli, minutes from the beach."। `(পুরনো E-WEB-P2-04)`
197. **Website-এর কিছু page ৭ সেকেন্ডের বেশি "Loading your website…"-এ আটকে থাকে।** `(পুরনো E-WEB-P2-05)`

### Settings
198. **Users & roles-এ owner-এর email নকল ("…@phone.bingi")।** `(E-SET-P2-01)`
199. **Properties-এ "0 with access" আর "Address not added"।** অথচ ৩ জন user আছে, profile-এ ঠিকানাও আছে। `(E-SET-P2-02)`
200. **Setup checklist (৮-এর ৩টা হয়েছে) শুধু Settings-এ, Dashboard-এ কোনো মনে করানো নেই।** `(E-SET-P2-03)`
201. **Property type-এর তালিকায় "Hotel" দুবার।** `(পুরনো E-SET-P2-01)`
202. **কাঁচা লেখা।** Activity-তে "Hrm", "Record · Updated"; amenity-তে "Air Conditioning | air-conditioning"। `(পুরনো E-SET-P2-02)`
203. **ভাষার তালিকায় Hindi আর Arabic।** `(পুরনো E-SET-P2-05)`
204. **Property profile আর Language & region page খুলতে প্রায় ৮ সেকেন্ড।** `(পুরনো E-SET-P2-06)`
205. **Settings-এ Channels (OTA / iCal) আর Plan & billing page নেই।** `(পুরনো E-SET-P2-08)`

### পুরো app
206. **ভুল URL দিলে app ছাড়া খালি সাদা "404" page।** ফিরে যাওয়ার link নেই। `(E-GLB-P2-01)`
207. **Search-এ "team" লিখলে কিছু আসে না।** Staff / Team & HR খুঁজে পায় না। `(E-GLB-P2-02)`
208. **Search-এ প্রথম Esc শুধু লেখা মোছে, বন্ধ হয় না।** `(E-GLB-P2-03)`
209. **Expandable sidebar প্রতিবার load-এ আলাদা অবস্থায় খোলে।** কখনো সব বন্ধ, কখনো সব খোলা। `(E-GLB-P2-04)`
210. **Add staff, Add leave type-এর ঘরের কোনো label নেই।** Screen reader-এ নামহীন ঘর, checkbox পড়ে "on"। `(E-GLB-P2-05)`
211. **টাকার লেখা সব জায়গায় আলাদা।** "BDT 4,600", "৳4,600", "Tk. 5,000.00", "BDT 4,000.00", আর desktop booking list-এ কোনো চিহ্নই নেই; Payments-এ শুধু "Tk."। `(A-BKG-P2-01, A-PAY-P2-02, পুরনো E-GLB-P2-04)`
212. **তারিখের লেখা ৪ রকম।** "Saturday, Nov 28, 2026", "Nov 28, 06:28 PM", "28 Nov 2026, 18:28", "28 Nov, 06:24 pm"। `(পুরনো E-GLB-P2-08, পুরনো E-SET-P2-03)`
213. **প্রতিটা page-এর header-এ লাল "New property" button।** "New Booking"-এর পাশে দুটো লাল button। `(পুরনো E-GLB-P2-05)`
214. **Drawer আর modal পেছনের page কালো করে দেয়।** Confirm modal প্রায় কালো, design-এ হালকা হওয়ার কথা। `(পুরনো E-GLB-P2-07)`

---

## 🔁 দ্বিতীয় দফা — যাচাই ও নতুন পাওয়া

**P0 আবার চালিয়ে দেখা হয়েছে:** ৭টার মধ্যে ৬টা আবার হয়েছে (১, ২, ৩, ৪, ৬, ৭ নম্বর)। ৫ নম্বর ("Save draft") আবার চালানো হয়নি, কারণ নতুন campaign বানানো মানা ছিল; তবে আগের campaign-এর অবস্থা একই রকম দেখা গেছে। Message skip হওয়া ৮০ থেকে বেড়ে ১৫৭ হয়েছে। সবচেয়ে গুরুতর ১০টা P1-ও আবার নিশ্চিত হয়েছে।
**কারণ পাওয়া গেছে:** "Add maintenance" form পুরনো room তালিকা থেকে room নেয়, যেটা নতুন account-এ খালি; আসল ৪টা room অন্য জায়গায় আছে। Room বিক্রি হবে কিনা তা তারিখ না দেখে housekeeping-এর অবস্থা দেখে ঠিক হয়।
**টাকা:** 20:59-এর পর কিছু বদলায়নি। Booking ৳22,700 + খাবার ৳3,451.38 + service ৳2,400 = ৳28,551.38; ড্রয়ার ৳26,730.45 মিলেছে, কিন্তু cash-এর তালিকার যোগফল ৳24,330.45 (৳2,400 কম)।

215. **Daily Sales report-এর card আর টেবিলে Net Cash আলাদা।** Card-এ −12,015.87, একই report-এর টেবিলে −11,610.87। `(R2-V)`
216. **Master Sales report refund-এর টাকা আবার যোগ করে দেয়, আর service বিক্রির কোনো card নেই।** ৳405 refund বাদ না গিয়ে Net Sales-এ যোগ হয়ে আছে। `(R2-V)`
217. **Dashboard-এর "Room revenue today"-তে ভবিষ্যতের booking-ও ধরা হয়।** ৩–৬ Dec-এর booking WBK-111 যোগ হয়ে আজকের আয় ৳33,750 দেখায়। `(R2-V)`
218. **Website-এর Overview page খোলে না।** তিনবারে তিনবারই "This page couldn't load", sidebar আর header-ও হারিয়ে যায়; sidebar আর Dashboard-এর "Manage website" দুটোই এখানে নিয়ে যায়। `(R2-U)`
219. **কয়েকটা page-এর breadcrumb ভুল।** Inventory, Services, Cashbox-এ শুধু "Dashboard", আর Bookings-এ "Reservations" লেখা। `(R2-U)`
220. **Booking তালিকা, calendar আর housekeeping-এ room number-এর বদলে লম্বা code দেখায়।** যেমন "MAIN-F3-101308"; staff-এর কাছে "308" বা "101308" অনেক সহজ। `(R2-U)`

### নতুন design-এর সাথে মিল (২৬টা screen)
**১৩টা মেলে, ১১টা আংশিক, ২টা মেলে না** (Reports আর Website overview)। প্রধান পার্থক্য: ৮টা module-এর নাম আলাদা (যেমন "Meals" বনাম "Restaurant & Bar", "Other Services" বনাম "Services"); Finance-এ ৭টা tab (design-এ ৪টা), Expenses-এ ১১টা KPI (design-এ ৪টা); Housekeeping-এ Floor map tab নেই; টাকা BDT / ৳ / Tk. তিন রকমে; "Pending Activity" প্রতিটা page ঢেকে রাখে; sidebar-এর sub-item আর page-এর tab Restaurant, Services, Reports, Website-এ মেলে না।
**Live যেখানে design-এর চেয়ে ভালো:** desktop টেবিল, export, সৎ নোট, আর bookings-এর তারিখ filter। বিস্তারিত ও ছবি: `R2_UI_Compare.md`, `R2_UI_shots/`।

---

## ✅ যা ঠিক হয়েছে / ঠিকমতো কাজ করে

**Bookings, Guests, Payments**
- Walk-in (আজ, ১ room, cash) শুরু থেকে শেষ পর্যন্ত কাজ করে; Walk-in form ছোট আর পরিষ্কার।
- টাকার হিসাব প্রতিটা ক্ষেত্রে ঠিক: ৫টা booking, ৫টা cash payment, charge, discount, extend, তারিখ বদল, cancel — VAT 5% + service 10% ঠিকভাবে যোগ হয়।
- টাকা বাকি থাকলে check-out আটকায়; বেশি টাকা নেওয়া আটকায়; invoice PDF-এর সংখ্যা screen-এর সাথে মেলে।
- Overlap, back-to-back, অতীত তারিখ, ০ guest, ধারণক্ষমতার বেশি guest — সব নিয়ম ঠিক।
- Room board এখন in-house room ঠিক দেখায় (আগের P0 ঠিক হয়েছে); Calendar ও booking engine-এর সংখ্যা এখন মেলে।
- Booking page এখন design-এর মতো ৭টা tab; actual check-in সময় দেখায়; discount bill-এ আলাদা লাইনে আসে।
- Guest edit-এ duplicate phone আটকায়; Payments-এর collected আর balance due সঠিক।

**Rooms, Housekeeping, Rates**
- এক page-এর Add/Edit room type, Edit এখন আগের তথ্য ভরে খোলে; card-এ type-এর নাম; নিজের unit code দেওয়া যায়।
- Package-এর ১৭ room-এর বেশি server আটকায়; approve না হওয়া type publish আটকায় পরিষ্কার banner দিয়ে; draft archive করলে quota ফেরত আসে।
- Rate calendar-এ custom রাতের দাম, minimum stay, weekend দাম ঠিক কাজ করে; guest কত দেবে তার preview ঠিক।
- Campaign pause কাজ করে; একই room-এ duplicate cleaning task আটকায়; check-out হলে cleaning task নিজে খোলে; iCal sync list ঠিক।

**Restaurant, Services, Inventory**
- POS dine-in / takeaway, seat code, counter approval, kitchen flow, পরে item যোগ, cancel / reject, কারণসহ discount, cash-এ change — সব কাজ করে।
- QR guest order approval সহ কাজ করে; seat-এর দখল ঠিক দেখায় ও pay-এর পর খালি হয়।
- খাবারের বিক্রির সংখ্যা Orders = Overview = Reports "Accepted" = Cashbox — তিন round-এ মিলেছে (৳2,024 / ৳2,991.38 / ৳3,451.38)।
- Cashbox বন্ধ থাকলে cash order আটকায়; নিজের restaurant cash-এ কমিশন কাটার পুরনো P0 আর নেই।
- Services: booking-এ charge যোগ ও cancel-এ বাদ ঠিক কাজ করে।
- Inventory: গড় দামের (weighted average) পুরনো P0 ঠিক হয়েছে (৪টা ক্ষেত্রে মিলেছে); stock-এর চেয়ে বেশি issue আটকায়; stock count, transfer, low stock, stock value, recipe — সব হিসাব মেলে।

**টাকা ও Reports**
- নতুন account সব জায়গায় শূন্য থেকে শুরু হয়েছে; প্রতিটা booking, খাবার আর expense-এর cash একবারই drawer-এ ঢুকেছে, drawer পয়সা পর্যন্ত মেলে (শেষে ৳26,730.45)।
- দিন বন্ধ এখন blind count, ঘাটতি / বাড়তির কারণ, bank deposit + slip আর "পরের দিনের জন্য রাখা" সহ; রাখা টাকা সত্যিই পরের দিনের float হয় (আগের P0 ঠিক)।
- Desk-এর cash এখন Finance-এ "BinGi-র কাছে hotel-এর পাওনা" হিসেবে যায় না, কমিশনও ০ — আগের দুটো P0 ঠিক; walk-in fee এখন 0%।
- Expense-এ বেশি pay, pay-এর পর reject / draft / delete, cash ও non-cash আলাদা রাখা — সব আটকায়; supplier bill পুরো বা কিস্তিতে pay করা যায়।
- Payments CSV, Daily Sales Excel ও PDF download হয় ও screen-এর সাথে মেলে; Reports-এর Collections ও Gross sales সঠিক।

**Staff, Communication, Website, Settings**
- Staff যোগ, attendance, leave (approve, reject, balance, overlap ও তারিখের নিয়ম), payroll draft-এর যোগ-বিয়োগ ঠিক।
- Login ছাড়া staff আর HMS user হয়ে যায় না, "Account access Active" ভুলও ঠিক হয়েছে।
- Chat list, Communication Center-এর ৬টা tab, delivery report (সত্যি কথা বলে), website draft autosave, Settings-এর ১৭টা page খোলে, notifications কাজ করে।
- Search-এ এখন sub-page আসে; কোনো API ১ সেকেন্ডের বেশি নেয়নি।

---

## 🧪 Test-এ তৈরি করা data (owner চাইলে মুছে ফেলবেন)

সব test record-এর নামের শুরুতে **QAN-A / QAN-B / QAN-C / QAN-D / QAN-E** আছে।

**Bookings ও Guests (agent A)**
- **WBK-2026-000107** — QAN-A Rahim Walkin, room 101301, 28→30 Nov, **এখনো In house**, বাকি ৳6,150 (minibar charge ও service charge সহ)।
- **WBK-2026-000108** — QAN-A Karim Paylater, room 101304, ৳1,150 discount, Checked out, পুরো paid ৳10,350।
- **WBK-2026-000109** — "QAN-A Selim Cancel" (Karim-এর profile-এ জুড়ে গেছে), **Cancelled**, ৳2,000 রাখা, fee বাকি ৳3,000।
- **WBK-2026-000110** — QAN-A Farid Inhouse, room 101304, **এখনো In house**, paid।
- **WBK-2026-000111** — QAN-A Nadia Unpaid, room 101308, **ভবিষ্যৎ 3→6 Dec, Confirmed, unpaid ৳6,900**।
- Guest profile: GST-00000106, GST-00000107 (email qan-a-karim@example.com যোগ করা) এবং Farid ও Nadia-র নতুন profile।
- মোট booking cash ৳22,700 (সব open cashbox-এ)। Room 101304 ও 101308-এর cleaning task শেষ করা হয়েছে; 101201 ময়লাই রাখা।

**Rooms ও Rates (agent B)**
- Room type **QAN-B Test Suite** (base ৳6,000) — এখনো BinGi approval-এর অপেক্ষায় (PENDING)।
- Unit **QANB1** — draft; Unit **QANB2** — archived (code আটকে আছে, note "QAN-B test note")।
- Rate calendar: QAN-B Test Suite-এ 10 Dec ৳7,500 (minimum stay 2), weekend দাম ৳7,000।
- Campaign **"QAN-B 10pct deal"** — সব room-এ 10%, 1–7 Feb 2027; ভুল করে Scheduled হয়েছিল, এখন **Paused**, ব্যবহার ০ — মুছে দিন বা paused রাখুন।
- Browser-এ QAN-B card-এ একটা "Unsaved changes" draft (শুধু ওই Chrome-এ)।

**Restaurant, Services, Inventory (agent C)**
- Table **QAN-C T1** ও **QAN-C Bar**; category **QAN-C Food**; ৫টা item (Chicken Curry, Fried Rice, Tea, Lassi, Fish Fry)।
- Order: FO-2026-000085, 086, 087, 088, 090 আর OFO-2026-000016, 019, 020, 021 — delivered ও paid (মোট ৳3,451.38 cash); OFO-2026-000017, OFO-2026-000018, FO-2026-000089 — cancelled, unpaid।
- Services: category **QAN-C Transport**; service Airport Pickup, Bike Rental (per hour), Welcome Drink (free)।
- Service order: OSO-YX4PPOSKHA (cash ৳2,400, Active), OSO-TGHFFVLZZR (cancel ও ফেরত ৳405), WBK-107-এ OSO-42JSOLSNT8 (৳1,200 completed), OSO-MFHYKOEZVR (৳0), OSO-LNY2X8DXAE (cancelled)।
- Inventory item: QAN-C Rice, Chicken, Tea Leaf, Oil, Egg, Gram Test।
- Purchase order PO-0001, 0002, 0004 (receive হয়েছে), PO-0003 (৩ kg Chicken এখনো বাকি); GRN-0001…0004; issue, wastage, transfer-এর movement; stock count **CNT-0001**; recipe **QAN-C Fried Rice**; **SALE-0001**।
- Meals-এর tax setting ~১৫ সেকেন্ডের জন্য বদলে আবার ৫ / ০ / ১০ করা হয়েছে।

**Expenses ও Cashbox (agent D)**
- Expense **EXP-2026-000019 থেকে EXP-2026-000036** (১৮টা, "QAN-D …" নামে) — মোট ৳37,662.25, paid ৳22,353.25; এর মধ্যে EXP-024, 025, 029, 030 এখনো বাকি আছে, EXP-026 rejected, EXP-033 pending।
- EXP-034, 035, 036 হলো agent C-এর GRN-0001…0003-এর supplier bill (Hamim); **GRN-0004 ৳3,150 unpaid রাখা**।
- Payee **PAYEE-2026-000005** "QAN-D Supplier Rahman Traders"।
- Cashbox **CB-2026-000023 (আজ, 28 Nov) — খোলা রাখা আছে**। এতে test-এর হাতে দেওয়া entry: float ৳5,000, owner ৳1,234.56, bank ৳800, owner withdrawal −৳700, bank deposit −৳450, petty −৳99.99, ৳11 in ও reverse, আর carry-over +৳6,000 — **মোট +৳11,784.57 test টাকা, guest-এর টাকা নয়**।
- পুরনো তারিখের test box: CB-2026-000025 (2026-02-01), CB-2026-000026 (2026-02-02), CB-2026-000027 (2026-02-03) — সব বন্ধ।
- আজকের প্রথম closing (৳87.07 ঘাটতি) reopen করা হয়েছিল, তার record system মুছে দিয়েছে।

**Staff/HR (agent E)**
- Staff **QAN-E Rina Housekeeper** (usr_182, phone "123", active), **QAN-E Karim FrontDesk** (usr_183, active), **QAN-E Salma Accounts** (usr_184, **deactivated**) — কারো login নেই।
- Attendance: Karim 28 Nov present (late), Rina 26–28 Nov absent, Salma 28 Nov half day ও 10 Nov present।
- **Payroll run 2 (November 2026) — DRAFT**, ৫ জন staff, net ৳3,94,000, কিছু pay হয়নি — মুছে দিন বা draft রাখুন।
- Leave type **QAN-E Annual** (১০ দিন); leave **LV-101** approved (Karim 29 Nov), **LV-102** pending (Rina 1–12 Dec), **LV-103** rejected।
- Preference (তারিখ format, Bangla) ও website draft-এ লেখা পরীক্ষা করে আগের মতো ফিরিয়ে দেওয়া হয়েছে; sidebar Flat থেকে Expandable করা।

**Owner-এর নিজের আগের data (test নয়, ছুঁয়ে দেখা হয়নি):** EXP-2026-000018 Internet Bill ৳2,500 pending; 2026-01-28-এর cashbox (CB-2026-000024, ৳35,610 counted); menu item Absolute Bodka ও Khacci Biriyani; inventory item Foultry Murgi ও Kashmiri Rice; supplier Hamim।
