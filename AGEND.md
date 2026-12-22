# Falah — Development Agenda

**App Name:** Falah (ফালাহ — সফলতা/কল্যাণ)
**Platform:** Android (Flutter), পরে iOS
**Technology:** Flutter, Dart, GetX, adhan (prayer calculation), geolocator,
shared_preferences, intl, hijri
**Application ID:** `com.rakib.falah`
**Language:** বাংলা (default) + English, আরবি text সহ
**Data:** Offline-first, সব data phone-এ, account লাগবে না

## Purpose / উদ্দেশ্য

এই অ্যাপের মূল উদ্দেশ্য হলো মুসলিম ব্যবহারকারীদের শুক্রবারের বিশেষ আমল, ইসলামিক শিক্ষা, কুরআন, দোয়া, তাসবিহ এবং দৈনন্দিন ইসলামিক অভ্যাস সুন্দরভাবে পরিচালনা করতে সাহায্য করা।

The main purpose of this app is to help Muslim users beautifully manage Friday special amal, Islamic education, the Quran, dua, tasbih and daily Islamic habits.

## Design / Theme

- Islamic green-gold theme
- Primary (Deep Green): `#0B5D3B`
- Accent (Gold): `#C9A227`
- Light + Dark theme, পরিষ্কার typography, কোনো dead button / fake data নয়

## Goal

5 ওয়াক্ত নামাজের সময়, countdown timer ও notification, শুক্রবারের special
আমল, Quran/সূরা, দোয়া (আয়াতুল কুরসি সহ), হাদিস, তাসবীহ, কিবলা ও
হিজরি calendar — সব এক app-এ।

---

## Phases

### Phase 1 — Setup, Theme, Navigation, Home UI
- [x] Flutter/GetX project setup (`com.rakib.falah`)
- [x] Green-gold theme, Light/Dark
- [x] বাংলা + English localization
- [x] Bottom navigation (Home, Prayer, Settings)
- [x] Home UI: তারিখ (Gregorian + Hijri), পরবর্তী নামাজ, live countdown

### Phase 2 — Five Prayer Times
- [x] ফজর, সূর্যোদয়, যোহর, আসর, মাগরিব, এশা — offline calculation
- [x] Location: GPS permission + fallback শহর বেছে নেওয়া (ঢাকা সহ ১০টি শহর)
- [x] Calculation method setting (Karachi default, MWL, ISNA, Egyptian,
      Umm al-Qura, Dubai, Kuwait, Qatar, Singapore, Turkey)
- [x] আসর Hanafi/Shafi setting
- [x] পার হয়ে যাওয়া ওয়াক্ত চিহ্নিত, settings persisted
- [x] Tests: Dhaka prayer order/sanity, Hanafi Asr, next prayer, countdown,
      settings persistence

### Phase 3 — Notification & Reminder প্রত্যেক ওয়াক্তে notification
- [x] ওয়াক্তের আগে reminder (যেমন 10 মিনিট আগে)
- [x] Notification on/off ও সময় সাজানো
- [x] Phone restart হলেও reminder আবার set (boot reschedule)

### Phase 4 — Friday Special Amal
- [x] সকাল: সূরা কাহফ, দরুদ শরীফ, সকালের দোয়া, আয়াতুল কুরসি, গোসল/প্রস্তুতি
- [x] দুপুর: মসজিদে যাওয়ার reminder, দরুদ, জুম্মার নামাজ
- [x] বিকাল (আসরের পর): দোয়া কবুলের সময়, ইস্তেগফার, দরুদ
- [x] রাত: সূরা মূলক, আয়াতুল কুরসি, রাতের/ঘুমের দোয়া
- [x] প্রতিটা আমলে reminder + complete check, সাপ্তাহিক progress

### Phase 5 — Quran & Surah
- [x] গুরুত্বপূর্ণ সূরা: কাহফ, মূলক, ইয়াসিন, আর-রহমান, ওয়াকিয়া,
      ইখলাস, ফালাক, নাস
- [x] আরবি + বাংলা উচ্চারণ + বাংলা অর্থ
- [x] Font size বড়/ছোট, favorite

### Phase 6 — Dua Collection
- [x] আয়াতুল কুরসি (আরবি + উচ্চারণ + অর্থ)
- [x] প্রতিদিনের দোয়া category অনুযায়ী (ঘুম, খাওয়া, বাসা থেকে বের হওয়া,
      মসজিদে প্রবেশ ইত্যাদি)
- [x] Favorite দোয়া save

### Phase 7 — Hadith Collection
- [x] নির্বাচিত সহীহ হাদিস, বিষয় অনুযায়ী
- [x] বাংলা অনুবাদ ও reference (গ্রন্থ/নম্বর)

### Phase 8 — Tasbih & Qibla
- [x] তাসবীহ counter: সুবহানাল্লাহ, আলহামদুলিল্লাহ, আল্লাহু আকবার,
      লা ইলাহা ইল্লাল্লাহ, আস্তাগফিরুল্লাহ, দরুদ
- [x] Target 33/100/নিজের মতো, পূর্ণ হলে vibration, daily count save
- [x] কিবলা compass (location অনুযায়ী)

### Phase 9 — Hijri Calendar
- [x] হিজরি মাসের calendar view
- [x] গুরুত্বপূর্ণ ইসলামিক দিনের reminder (রমজান, ঈদ, আশুরা ইত্যাদি)

### Phase 10 — Testing & Final Release
- [x] সব screen/ভাষা/theme যাচাই, overflow check
- [x] App icon + splash screen
- [x] Signing key সিদ্ধান্ত (রাকিবের), final APK/AAB
- [x] Play Store listing ও privacy policy (publish করলে)

---

## Status

- **Phase 1-10: Complete** (v1.0.0+3)
- **All 10 phases complete. Next: phone test / publish decision.**
- GitHub repo রাকিব তৈরি করলে (`falah`) code push হবে

---

## আজ শুক্রবার agenda gap integration (v23)

Rakib's 17-phase "আজ শুক্রবার" agenda merged INTO Falah — duplicates
not rebuilt. Already in Falah: prayer times/notifications/BD location,
full Quran incl. Kahf/font/bookmark, dua/hadith favorites, tasbih
target/vibration, Friday amal 4 sections, Hijri/English/Bangla
calendar + important days, 15 themes, settings language/theme/about,
splash logo, prayed checks.

Gap added in v23: first-launch onboarding (replay in Settings),
home greeting + Friday countdown + daily hadith + quick actions,
Friday sunnah checklist (weekly persisted) + durood counter/collection
copy/share, Kahf reading progress, dua/hadith copy+share, custom
tasbih + history, Amal Tracker (prayer/Quran/durood/good deeds,
weekly + monthly stats, Friday journal), Learning articles
(categories, saved) + Islamic quiz (score/explanation), custom
reminders (title/time/days, scheduled notifications), Friday
greeting card maker (4 templates, custom text/name, save to gallery,
share image), Profile (name/picture/info), Hive boxes for new data
(userBox, amalBox, tasbihBox, bookmarkBox, settingsBox, journalBox,
reminderBox); existing SharedPreferences data untouched.
Bottom navigation unchanged (Home/Prayer/Quran/More) — agenda nav
(Home/Amal/Friday/Learn/Profile) integrated via More + quick actions
instead of duplicating navigation.

## Navigation change (v24)

Rakib: prayer feature on Home, Prayer tab removed, Calendar in its
place. Bottom navigation is now Home / Quran / Calendar / More.
PrayerSection (arc, ranges, checks, Chasht, amal row) is embedded
in the Home scroll above greeting/Friday countdown/hadith/quick
actions; duplicate Calendar entry removed from More.

## Prayer Times tab (v28)

Rakib screenshot: Prayer Times card with green per-waqt toggles.
Bottom navigation is now Home / Quran / Prayer Times / Calendar /
More. PrayerTimesView lists Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha
with start time, end time under the name, current waqt highlighted
with a bell, and a green toggle controlling that waqt's notification
(existing persisted setting, reschedules). The duplicate per-waqt
toggles were removed from Settings (advance reminder/sound stay);
Home prayed check circles remain.
