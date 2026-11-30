# Round 2 — পুরো দিন + Website/Marketplace — 30 Nov 2026 (সারাংশ)

Property: Bingi By (HTL-000053)। বিস্তারিত: E_Full_Day_Flow.md · F_Website_Marketplace.md

| Area | P0 | P1 | P2 |
|---|---|---|---|
| E পুরো দিনের flow | 0 | 2 | 17 |
| F Website + Marketplace | 1 | 6 | 7 |

## E — পুরো দিন (কাজ করে)
- Walk-in WBK-53-2026-0003 (RB309, আজ রাত) → check-in (owner override, কারণ log হয়) → room service FO-53-2026-0003 ৳260 → laundry OSO-2026-000005 ৳160 → cash TXN-2026-000124 ৳12,920 → checkout → invoice INV-53-2026-0003।
- Folio মেলে: 12,500 + 40 + 220 + 160 = 12,920। Room bill-এ restaurant charge — **R3 #8 FIXED**।
- Cashbox ৳1,750 → ৳14,670; checkout-এর পর room dirty + cleaning task; clean করার পর Dashboard সকালের সংখ্যায় ফেরে।
- Round 1-এর "তারিখ একদিন আগে" এই booking-এ header, list, invoice-এ দেখা যায়নি → আবার নির্দিষ্ট করে দেখতে হবে (Booking Details-এর "2026-11-29" field)।

## E — সমস্যা
- **P1** Checkout + full payment-এর পরেও invoice "Draft · NOT ISSUED"; issue করতে ৩টা panel-এ ৩টা button।
- **P1** Reports "Today" room sale booking-এর তারিখ ধরে গোনে (৳37,500-এ 20–21 Dec-এর stay)। Collections ৳14,170 = Cashbox (14,670 − 500 float) ✓।
- P2: Laundry order "done" না করলে checkout আটকে যায় (শুধু Services থেকে করা যায়); Dashboard-এ in-house সংখ্যা নেই; invoice-এ Tk./BDT/শুধু সংখ্যা মেশানো, VAT নিয়ে উল্টো কথা, খালি page 2; Cashbox/Payments সব টাকাকে "Room Payment" বলে; Close day বলে "Unpaid arrivals 0" অথচ আজ ৳12,580 due; একই phone-এ নতুন guest নাম দেওয়া যায় না (পুরনো profile "Use" করতে হয়); R3 #16 এখনো।

## F — Website + Marketplace (BLOCKED)
- **P0** Super Admin-এ 29টা theme-এর একটাও room-review pass করেনি → নতুন accommodation model-এর কোনো hotel online-এ room দেখাতে পারে না (Bingi By, Noorjahan দুটোরই public `rooms: []`)।
- Public site খোলে, কিন্তু "0 rooms available", 9টা ছবি ভাঙা (`/placeholder.jpg` 404)।
- Go-live পথ নেই: Marketplace request button নেই ("Manage" ঘুরে আসে), Publish button নেই, Super Admin Approvals › Marketplace "Soon"। ২টা app, ~১৪টা screen, পরের ধাপ বলে না।
- Status একে অন্যের উল্টো: HMS "Not published / booking On", Super Admin "Unavailable", API `allow_online_booking: true`; marketplace না চাইতেই public list-এ আছে।
- **Owner-এর সিদ্ধান্ত:** booking-এর একমাত্র mode "Pay online to confirm" (30% advance)। Pay-at-hotel / request booking বন্ধ।
- কোনো setting বদলানো হয়নি, কোনো booking হয়নি।

## Launch blocker list (Round 1 + 2 মিলিয়ে)
1. Super Admin theme room-review → public room দেখা (P0)
2. Marketplace request + publish + approval-এর পুরো পথ, এক status
3. Super Admin room approval global queue-তে (P0)
4. Selling হঠাৎ off (Noorjahan) + warning
5. Package full-এ "Not saved" অথচ তৈরি; upgrade link
6. Stock minus / ভুল সময়ে কাটা
7. KYC "Verified" কিন্তু document নেই
8. Invoice auto-issue checkout + full payment-এ
9. Reports "Today" stay-তারিখ ধরে গোনা
10. Booking Details-এর তারিখ (একদিন আগে) — আবার নিশ্চিত করা
