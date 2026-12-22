# Falah (ফালাহ)

Islamic app by Rakib Al Hasan / Code Craft BD — prayer times, Friday amal,
Quran & surah, dua, hadith, tasbih, qibla and Hijri calendar.
Bangla + English. Offline-first, no account.

## Purpose / উদ্দেশ্য

এই অ্যাপের মূল উদ্দেশ্য হলো মুসলিম ব্যবহারকারীদের শুক্রবারের বিশেষ আমল, ইসলামিক শিক্ষা, কুরআন, দোয়া, তাসবিহ এবং দৈনন্দিন ইসলামিক অভ্যাস সুন্দরভাবে পরিচালনা করতে সাহায্য করা।

The main purpose of this app is to help Muslim users beautifully manage Friday special amal, Islamic education, the Quran, dua, tasbih and daily Islamic habits.

## Roadmap (10 phases)

1. ✅ Setup, Theme, Navigation, Home UI
2. ✅ Five Prayer Times (offline calculation, GPS/city, method, madhab)
3. ✅ Notification & Reminder
4. ✅ Friday Special Amal
5. ✅ Quran & Surah
6. ✅ Dua Collection
7. ✅ Hadith Collection
8. ✅ Tasbih & Qibla
9. ✅ Hijri Calendar
10. ✅ Testing & Final Release

## Tech

Flutter, GetX, adhan (prayer calculation), geolocator, shared_preferences,
intl, hijri. Application ID `com.rakib.falah`.

## Run

```
flutter pub get
flutter run -d emulator-5554
flutter test
```

Web (PC Edge):


flutter run -d edge

## Features
- 5 waqt prayer times (offline), live countdown, Hijri date
- Prayer notifications + advance reminder, per-waqt/sound/vibration settings, boot reschedule
- Friday amal (morning/noon/afternoon/night) with reminders and weekly progress
- Full Quran (114 surahs, 6236 ayahs): Arabic + Bangla meaning + Bangla pronunciation + English transliteration (each toggleable), search, last-read, font size
- Dua collection with favorites; Hadith collection with sources, search, favorites
- Tasbih counter (targets, vibration); Qibla compass (bearing + sensor heading)
- Hijri calendar month view, important days, date converter
- Bangla (default) + English, light/dark, green-gold theme; web (Edge) support, notifications Android-only

Quran text/translation/English transliteration data: AlQuran Cloud editions
(quran-uthmani, bn.bengali, en.transliteration). Bangla pronunciation:
al_quran Flutter package (MIT, Khalid Hassan) pronunciation_bn data;
26:1 and 26:227 were empty there and filled from published Bangla
pronunciation (Muslim Bangla / ThisTimeBD). All bundled offline in
assets/quran.json +
assets/quran_bn_pronunciation.json.

## Project structure

```
lib/
  main.dart                 App entry, splash gate, theme
  controllers/              GetX controllers (app, home)
  screens/                  main_views (shell/home/prayer/settings),
                            feature_views (Quran, dua, hadith, tasbih,
                            qibla, Hijri, Friday/important amal, More)
  widgets/                  premium_theme (premium AppBar, themed
                            scaffold), home_scenes (15 animated themes)
  services/                 prayer calculation, notifications
  data/                     Bangladesh districts/thanas, Islamic data
  core/                     translations (Bangla + English)
test/                       widget + unit tests
assets/                     Quran data, logo, splash
```

The 15 animated themes (Settings -> App theme / background) apply to
every screen; the premium glass AppBar and bottom-navigation colours
follow the selected theme's accent.


## আজ শুক্রবার gap features (v23)

Onboarding, home greeting/Friday countdown/daily hadith/quick actions,
Friday sunnah checklist + durood counter/collection, Kahf progress,
dua/hadith copy+share, custom tasbih + history, Amal Tracker with
weekly/monthly stats + Friday journal, Learning articles + quiz,
custom reminders, Friday greeting card maker (save/share image),
Profile. New data in Hive boxes; existing data untouched.

## Navigation (v24)

Bottom navigation: Home, Quran, Calendar, More. The full prayer
feature (arc countdown, waqt ranges, prayed checks, Chasht note,
today's amal) lives on Home; Calendar (Arabic/Hijri, English,
Bangla) is a tab and no longer duplicated in More.

## Navigation (v28)

Bottom navigation: Home, Quran, Prayer Times, Calendar, More. The
Prayer Times tab shows every waqt with start/end times and a green
notification toggle per waqt (current waqt highlighted); the same
toggles were removed from Settings to avoid duplication.
