# Dev-এর QA fix report যাচাই — 29 Nov 2026 (রাত ~9:15)

যাচাই হয়েছে live **hms.bingi.app**-এ, Hotel Noorjahan (HTL-000052), owner login দিয়ে। Report-এর উপরে লেখা "not deployed", কিন্তু live-এ অনেক পরিবর্তন দেখা যাচ্ছে (নতুন sidebar নাম, `FO-52-2026-…` নম্বর, Settings › Website & channels)। তাই report-এর দাবি live-এ মিলিয়ে দেখা হয়েছে।
Test data যোগ হয়েছে: service cash sale **OSO-2026-000001** (৳150, "QA Retest 29Nov"), draft campaign **"QA Retest draft 29Nov"**।

## সংক্ষেপে
- Report-এ 220-এর মধ্যে item নম্বর ধরে কথা আছে মাত্র **38টার**, আর P0 1–5 বর্ণনা দিয়ে, মোট ~43টা। বাকি **~177টার** কোনো প্রমাণ নেই, শুধু "about 200 fixed" লেখা।
- 7টা P0-র মধ্যে live-এ **3টা ঠিক** (#4, #6, #7), **1টা আংশিক** (#5), **2টা ঠিক হয়নি** (#1, #3), **1টা যাচাই করা যায়নি** (#2, কারণ booking-ই করা যাচ্ছে না)।
- **নতুন বড় সমস্যা:** hotel এখন কোনো booking-ই নিতে পারছে না, walk-in-ও না।

## 🔴 P0 — live ফলাফল

1. **#1 New booking — crash বন্ধ, কিন্তু booking এখনো করা যায় না।** Page খোলে, তবে "No rooms are set up yet" দেখায়, walk-in-এও। কারণ API `bookings/accommodation-options` ফেরত দেয় `selling_enabled: false`, categories খালি। অথচ Rooms page একই সময়ে বলছে "4 published, 3 available tonight"।
2. **নতুন P0: Rooms › Setup-এ "Version 4 · draft · Selling: off", পাশে লেখা "Nothing left to finish"।** Owner-এর করার কিছু নেই, তবু hotel বিক্রি বন্ধ। Room type approval-এর অপেক্ষায় থাকলেই (2টা pending) পুরো property-র selling বন্ধ হয়ে যাচ্ছে বলে মনে হচ্ছে, published room-ও।
3. **#2 Cleaning বাকি থাকলে room "Full" — যাচাই করা যায়নি।** New booking-এ কোনো room না আসায় test করা গেল না।
4. **#3 Add maintenance-এ room list — ঠিক হয়নি।** "Add maintenance" form-এর room picker এখনো খালি ("No options matched")। পাশে আলাদা "Unit maintenance" form-এ unit আসে, অথচ report বলছে দুটো form মিলিয়ে একটা করা হয়েছে।
5. **#3 (অংশ) Out-of-order-এর শুরু ও শেষ তারিখ — নেই।** "Add maintenance"-এ শুধু "Back in service by" আছে। "Unit maintenance"-এ শুধু "Target completion"। শুরুর তারিখ কোথাও নেই।
6. **#3 (অংশ) Unit maintenance-এর list-এ draft villa-ও আসে।** বিক্রি হয় না এমন 9টা draft unit-ও block করার জন্য বাছা যায়।
7. **#4 Campaign "Save draft" — ঠিক হয়েছে।** 10–20 Dec-এর campaign Draft হিসেবেই রইল, Scheduled হলো না।
8. **#5 Restaurant থেকে room bill — room list ঠিক হয়েছে, bill-এ পোস্ট হওয়া যাচাই হয়নি।** POS › Room Service-এ 2টা in-house stay আসে (101301, 101304)। কিন্তু Dashboard আর Rooms বলছে আজ রাতে stay 1টা, দুই জায়গার সংখ্যা মেলে না।
9. **#6 Service-এর cash cashbox-এ — ঠিক হয়েছে।** ৳150 cash sale সাথে সাথে cashbox movement-এ উঠেছে, drawer ৳200 থেকে ৳350 হয়েছে।
10. **#7 Email/SMS credit — credit এসেছে, কিন্তু টাকা কাটার হিসাব ভুল।** Ultra-তে 3,000 email আর 500 SMS আছে। 1টা email যাওয়ার পরও credit 3,000/3,000 থাকে, অথচ "1 beyond free credits" লিখে Finance থেকে BDT 0.20 কাটা হয়েছে।

## Report-এ "fixed" বলা, কিন্তু live-এ মেলে না

11. **#69 Service-এ "Collect later" — নেই।** New Service Order-এ শুধু "Charge to booking" আর "Cash sale"।
12. **#98 / #133 Sidebar আর page-এর নাম — অর্ধেক।** Dashboard আর Rooms-এ নতুন নাম আসে। কিন্তু Housekeeping, Restaurant, Services, Cashbox, Discounts-এ পুরনো নাম (Room / Accommodation, Meals, Staff, Other Services, Discounts & Rates, Billing & Subscription, Communication Center)। একই page reload করলে নাম বদলে যায়।
13. **#133 Page-এর নাম মেলে না।** Restaurant-এর header "F&B" কিন্তু title "Restaurant & Bar"। Services page-এর title "Other Services" আর header "Dashboard"। Messaging page-এর title "Communication Center"।
14. **#95 / #212 তারিখ এক format-এ — না।** Cashbox প্রথমবার খুললে "11/29/2026, 10:49 AM" আর "2026-11-29" দেখায়, কিছুক্ষণ পরে "29 Nov 2026"। Load হওয়ার সময় format লাফিয়ে বদলায়।
15. **#185 / #211 টাকা এক format-এ — না।** একই সময়ে cashbox-এ "Tk. 200.00", restaurant-এ "BDT 10,386", অন্য জায়গায় "৳3,500"।
16. **#106 / #135 নতুন নম্বর format — report বলছে "owner confirm করুন", কিন্তু live-এ আগেই চালু।** Restaurant order এখন `FO-52-2026-0001`। Service order এখনো পুরনো `OSO-2026-000001`, booking `WBK-2026-000110`, তাই নিয়ম সব জায়গায় এক নয়।

## যা live-এ ঠিক দেখা গেল

17. **#205 Settings › Website & channels — আছে।** `settings/ota-setups` API কাজ করে।
18. **#38 / #217 Dashboard-এ "Room revenue tonight" — নাম বদলেছে।** "Nightly rate · 1 stay tonight" লেখা।
19. **#96 Bangla — সরিয়ে দেওয়া হয়েছে।** "Screens are in English" দেখায়। এটা product-এর সিদ্ধান্ত, owner-কে মানতে হবে।
20. **#204 Property profile — খোলে।** Load-এর সময় মাপা যায়নি, তবে আগের মতো আটকে থাকেনি।

## Report-এর লেখায় সমস্যা

21. **"Not deployed, nothing committed" লেখাটা পুরনো।** Live-এ অনেক কিছু চালু হয়ে গেছে। কোন commit, কবে deploy হলো আর কোন migration চালানো হয়েছে, সেটা report-এ নেই।
22. **Round 1-এ লেখা "#125 not done", round 2-এ লেখা done।** Final status আলাদা একটা table-এ দরকার।
23. **220-এর প্রতিটার আলাদা status নেই।** প্রতিটা item-এর জন্য fixed / partly / not done / decision লেখা একটা list চাই, যাতে মিলিয়ে দেখা যায়।
24. **ঝুঁকির সিদ্ধান্ত owner-এর হাতে।** Check-in-এ সরাসরি status বদলালে ID check হয় না (#44)। Recipe stock minus-এ যেতে পারে (#73)। Take-payment দিলে Finance আর refund-ও খুলে যায় (#84)। Slug migration hotel-এর ঠিকানা বদলায় (#89)।

## Dev-কে পাঠানোর জন্য
- আগে **#1 + নতুন P0 (Selling: off)** ঠিক করতে হবে। এখন hotel কোনো booking নিতে পারছে না।
- তারপর #3 (Add maintenance-এর খালি room list), #7 (credit থাকা সত্ত্বেও টাকা কাটা), #69, #98/#133, #95/#185/#211/#212।
- 220-এর প্রতিটার status লেখা list আর deploy-এর তথ্য (commit, migration) পাঠাতে বলতে হবে।
