import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:falah/data/bd_locations.dart';
import 'package:falah/controllers/aj_controller.dart';
import 'package:falah/data/islamic_data.dart';
import 'package:falah/services/notification_service.dart';
import 'package:falah/services/prayer_service.dart';

class AppController extends GetxController {
  late SharedPreferences _prefs;

  final bangla = true.obs;
  final dark = false.obs;

  /// Selected Bangladesh district (64) and thana/upazila (495).
  /// thanaId 0 means the district centre (sadar town) is selected.
  final districtId = 47.obs; // Dhaka
  final thanaId = 0.obs;
  final useGps = false.obs;
  final gpsLat = RxnDouble();
  final gpsLng = RxnDouble();

  // Phase 3: notification settings.
  final notifEnabled = true.obs;
  final advanceMinutes = 10.obs;
  final notifSound = true.obs;
  final notifVibration = true.obs;
  final waqtNotif = <Waqt, bool>{
    Waqt.fajr: true,
    Waqt.sunrise: false,
    Waqt.dhuhr: true,
    Waqt.asr: true,
    Waqt.maghrib: true,
    Waqt.isha: true,
  }.obs;
  final notifPermission = RxnBool();
  final exactAlarmPermission = RxnBool();
  final scheduledCount = 0.obs;

  // Phase 4-9 state.
  final fridayChecks = <String, bool>{}.obs;
  final favDuas = <String>{}.obs;
  final favHadith = <String>{}.obs;
  final quranFontSize = 26.0.obs;
  final showBnPronunciation = true.obs;
  final showEnTransliteration = true.obs;
  final showTranslation = true.obs;
  final lastSurah = 1.obs;
  final lastAyah = 1.obs;
  final hasLastRead = false.obs;
  final favSurahs = <int>{}.obs;
  final audioSpeed = 1.0.obs;
  final audioAutoplayNext = true.obs;
  final qariId = 'alafasy'.obs;

  /// Prayed check marks, key 'yyyy-MM-dd_waqt' (Prayer screen, v22).
  final prayedChecks = <String, bool>{}.obs;
  final tasbihCounts = <String, int>{}.obs;
  final tasbihTarget = 33.obs;

  /// Selected bottom-navigation tab (0 Home, 1 Quran, 2 Prayer Times,
  /// 3 Calendar, 4 More).
  /// Settings is not a tab; the AppBar gear opens it as a pushed screen.
  final shellIndex = 0.obs;

  /// Animated home background scene (0..14, see home_scenes.dart).
  final homeScene = 0.obs;

  BdDistrict get district => bdDistrictById(districtId.value);
  BdThana? get thana => bdThanaById(district, thanaId.value);

  bool get _gpsActive =>
      useGps.value &&
      gpsLat.value != null &&
      gpsLng.value != null &&
      isInBangladesh(gpsLat.value!, gpsLng.value!);

  double get lat => _gpsActive ? gpsLat.value! : (thana?.lat ?? district.lat);
  double get lng => _gpsActive ? gpsLng.value! : (thana?.lng ?? district.lng);

  String get locationLabel {
    final bn = bangla.value;
    if (_gpsActive) {
      final (d, t) = nearestBdThana(gpsLat.value!, gpsLng.value!);
      return bn
          ? 'GPS • ${t.nameBn}, ${d.nameBn}'
          : 'GPS • ${t.nameEn}, ${d.nameEn}';
    }
    final d = district;
    final t = thana;
    if (t == null) {
      return bn
          ? '${d.nameBn} সদর, ${d.nameBn}'
          : '${d.nameEn} Sadar, ${d.nameEn}';
    }
    return bn ? '${t.nameBn}, ${d.nameBn}' : '${t.nameEn}, ${d.nameEn}';
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    bangla.value = _prefs.getBool('bangla') ?? true;
    dark.value = _prefs.getBool('dark') ?? false;
    // v17: calculation method setting removed (fixed Karachi);
    // drop any previously saved choice so times stay on Karachi.
    await _prefs.remove('methodId');
    // v19: Asr madhab setting removed (fixed Hanafi);
    // drop any previously saved choice so Asr stays Hanafi.
    await _prefs.remove('hanafi');
    // Location: Bangladesh district + thana. Migrate the old 10-city
    // selection (cityIndex) to that district's centre on first run.
    final savedDistrict = _prefs.getInt('districtId');
    if (savedDistrict != null) {
      districtId.value = bdDistrictById(savedDistrict).id;
      thanaId.value = _prefs.getInt('thanaId') ?? 0;
      if (thanaId.value != 0 && thana == null) thanaId.value = 0;
    } else {
      const legacyCityDistrictIds = [47, 8, 27, 15, 36, 33, 59, 62, 1, 43];
      final legacy = (_prefs.getInt('cityIndex') ?? 0).clamp(
        0,
        legacyCityDistrictIds.length - 1,
      );
      districtId.value = legacyCityDistrictIds[legacy];
      thanaId.value = 0;
    }
    useGps.value = _prefs.getBool('useGps') ?? false;
    gpsLat.value = _prefs.getDouble('gpsLat');
    gpsLng.value = _prefs.getDouble('gpsLng');
    // Location is Bangladesh only: a saved GPS point outside BD is ignored
    // and the selected district/thana is used instead.
    if (useGps.value &&
        (gpsLat.value == null ||
            gpsLng.value == null ||
            !isInBangladesh(gpsLat.value!, gpsLng.value!))) {
      useGps.value = false;
    }
    notifEnabled.value = _prefs.getBool('notifEnabled') ?? true;
    advanceMinutes.value = _prefs.getInt('advanceMinutes') ?? 10;
    notifSound.value = _prefs.getBool('notifSound') ?? true;
    notifVibration.value = _prefs.getBool('notifVibration') ?? true;
    for (final w in Waqt.values) {
      waqtNotif[w] = _prefs.getBool('notif_${w.name}') ?? (w != Waqt.sunrise);
    }
    for (final e in _prefs.getStringList('prayedChecks') ?? <String>[]) {
      prayedChecks[e] = true;
    }
    for (final e in _prefs.getStringList('fridayChecks') ?? <String>[]) {
      fridayChecks[e] = true;
    }
    favDuas.addAll(_prefs.getStringList('favDuas') ?? []);
    favHadith.addAll(_prefs.getStringList('favHadith') ?? []);
    quranFontSize.value = _prefs.getDouble('quranFontSize') ?? 26;
    // Legacy single toggle ('showTranslit') seeds both new toggles.
    final legacyTranslit = _prefs.getBool('showTranslit') ?? true;
    showBnPronunciation.value = _prefs.getBool('showBnPron') ?? legacyTranslit;
    showEnTransliteration.value =
        _prefs.getBool('showEnTranslit') ?? legacyTranslit;
    showTranslation.value = _prefs.getBool('showTransl') ?? true;
    lastSurah.value = _prefs.getInt('lastSurah') ?? 1;
    lastAyah.value = _prefs.getInt('lastAyah') ?? 1;
    hasLastRead.value =
        _prefs.getBool('hasLastRead') ??
        (lastSurah.value != 1 || lastAyah.value != 1);
    favSurahs.addAll(
      (_prefs.getStringList('favSurahs') ?? [])
          .map(int.tryParse)
          .whereType<int>(),
    );
    // v30 real recitation: speed is a playback rate (0.5-2.0); an old
    // TTS speech rate (<0.5) migrates to normal 1.0x.
    final savedSpeed = _prefs.getDouble('audioSpeed') ?? 1.0;
    audioSpeed.value = savedSpeed < 0.5 ? 1.0 : savedSpeed.clamp(0.5, 2.0);
    audioAutoplayNext.value = _prefs.getBool('audioAutoplayNext') ?? true;
    qariId.value = _prefs.getString('qariId') ?? 'alafasy';
    tasbihTarget.value = _prefs.getInt('tasbihTarget') ?? 33;
    for (final k in _prefs.getKeys().where((k) => k.startsWith('tasbih_'))) {
      tasbihCounts[k.substring(7)] = _prefs.getInt(k) ?? 0;
    }
    homeScene.value = (_prefs.getInt('homeScene') ?? 0).clamp(0, 14);
    applyLocaleTheme();
  }

  void applyLocaleTheme() {
    Get.updateLocale(bangla.value ? const Locale('bn') : const Locale('en'));
    Get.changeThemeMode(dark.value ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setBangla(bool v) async {
    bangla.value = v;
    await _prefs.setBool('bangla', v);
    applyLocaleTheme();
    await rescheduleNotifications();
  }

  Future<void> setHomeScene(int v) async {
    homeScene.value = v.clamp(0, 14);
    await _prefs.setInt('homeScene', homeScene.value);
  }

  static String prayedKey(DateTime date, Waqt w) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}_${w.name}';

  bool isPrayed(DateTime date, Waqt w) =>
      prayedChecks[prayedKey(date, w)] ?? false;

  int prayedCount(DateTime date) =>
      PrayerService.fiveWaqt.where((w) => isPrayed(date, w)).length;

  Future<void> togglePrayed(DateTime date, Waqt w) async {
    final key = prayedKey(date, w);
    if (prayedChecks[key] ?? false) {
      prayedChecks.remove(key);
    } else {
      prayedChecks[key] = true;
    }
    // Keep storage bounded: drop marks older than 60 days.
    final cutoff = DateTime.now().subtract(const Duration(days: 60));
    prayedChecks.removeWhere((k, _) {
      final d = DateTime.tryParse(k.split('_').first);
      return d != null && d.isBefore(cutoff);
    });
    await _prefs.setStringList('prayedChecks', prayedChecks.keys.toList());
  }

  Future<void> setDark(bool v) async {
    dark.value = v;
    await _prefs.setBool('dark', v);
    applyLocaleTheme();
  }

  /// Select a Bangladesh district + thana (thanaId 0 = district centre).
  /// Prayer times recalculate and notifications reschedule immediately.
  Future<void> setLocation(int districtIdValue, int thanaIdValue) async {
    districtId.value = bdDistrictById(districtIdValue).id;
    thanaId.value =
        (thanaIdValue != 0 && bdThanaById(district, thanaIdValue) == null)
        ? 0
        : thanaIdValue;
    useGps.value = false;
    await _prefs.setInt('districtId', districtId.value);
    await _prefs.setInt('thanaId', thanaId.value);
    await _prefs.setBool('useGps', false);
    await rescheduleNotifications();
  }

  /// Returns null on success, or a localized error message.
  Future<String?> useCurrentLocation() async {
    final bn = bangla.value;
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return bn
            ? 'ফোনের Location বন্ধ আছে। চালু করে আবার চেষ্টা করুন।'
            : 'Location service is off. Turn it on and try again.';
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return bn
            ? 'Location permission দেওয়া হয়নি। জেলা ও থানা বেছে নিয়েও ব্যবহার করা যাবে।'
            : 'Location permission not granted. You can select your district and thana instead.';
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!isInBangladesh(pos.latitude, pos.longitude)) {
        return bn
            ? 'আপনার GPS অবস্থান বাংলাদেশের বাইরে। অনুগ্রহ করে আপনার জেলা ও থানা বেছে নিন।'
            : 'Your GPS location is outside Bangladesh. Please select your district and thana.';
      }
      gpsLat.value = pos.latitude;
      gpsLng.value = pos.longitude;
      useGps.value = true;
      await _prefs.setDouble('gpsLat', pos.latitude);
      await _prefs.setDouble('gpsLng', pos.longitude);
      await _prefs.setBool('useGps', true);
      await rescheduleNotifications();
      return null;
    } catch (_) {
      return bn
          ? 'অবস্থান পাওয়া যায়নি। জেলা ও থানা বেছে নিন।'
          : 'Could not get location. Please select your district and thana.';
    }
  }

  // ---- Phase 3: notifications ----

  List<DayPrayers> _nextDays(int count) {
    final base = DateTime.now();
    return List.generate(
      count,
      (i) => PrayerService.calculate(
        date: base.add(Duration(days: i)),
        lat: lat,
        lng: lng,
      ),
    );
  }

  Future<void> refreshPermissionState() async {
    try {
      notifPermission.value = await NotificationService.instance
          .notificationsEnabled();
      exactAlarmPermission.value = await NotificationService.instance
          .canScheduleExact();
    } catch (_) {
      // Permission state is informational only.
    }
  }

  Future<void> requestNotificationPermission() async {
    try {
      await NotificationService.instance.requestNotificationPermission();
    } catch (_) {}
    await refreshPermissionState();
    await rescheduleNotifications();
  }

  Future<void> requestExactAlarmPermission() async {
    try {
      await NotificationService.instance.requestExactAlarmPermission();
    } catch (_) {}
    await refreshPermissionState();
    await rescheduleNotifications();
  }

  /// Rolling 7-day schedule; called on app open and whenever anything that
  /// affects prayer times or notification settings changes.
  Future<void> rescheduleNotifications() async {
    try {
      final reminders = ReminderPlanner.plan(
        now: DateTime.now(),
        days: _nextDays(7),
        masterEnabled: notifEnabled.value,
        enabled: Map<Waqt, bool>.from(waqtNotif),
        advanceMinutes: advanceMinutes.value,
      );
      scheduledCount.value = await NotificationService.instance.scheduleAll(
        reminders,
        bangla: bangla.value,
        sound: notifSound.value,
        vibration: notifVibration.value,
        waqtName: (w) => w.name.tr,
        extras: [..._fridayReminders(), ..._customReminders()],
        formatTime: (t) {
          final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
          final m = t.minute.toString().padLeft(2, '0');
          final ap = t.hour < 12 ? 'AM' : 'PM';
          final s = '$h:$m $ap';
          return bangla.value ? PrayerService.toBanglaDigits(s) : s;
        },
      );
    } catch (_) {
      scheduledCount.value = 0;
    }
  }

  List<ExtraReminder> _customReminders() {
    if (!notifEnabled.value) return const [];
    try {
      if (!Hive.isBoxOpen('reminderBox')) return const [];
      final raw = Hive.box<dynamic>('reminderBox').get('custom');
      if (raw is! List) return const [];
      final reminders = raw
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry('$k', v)))
          .toList();
      return AjController.planCustomReminders(reminders, DateTime.now())
          .map(
            (r) => ExtraReminder(
              id: r.id,
              time: r.time,
              title: r.title,
              body: bangla.value ? 'Falah reminder' : 'Falah reminder',
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  List<ExtraReminder> _fridayReminders() {
    if (!notifEnabled.value) return const [];
    final now = DateTime.now();
    final out = <ExtraReminder>[];
    // Next two Fridays.
    for (var week = 0; week < 2; week++) {
      final f = thisFriday.add(Duration(days: 7 * week));
      final slots = <(int, int, String, String)>[
        (7, 0, 'জুম্মা সকালের আমল', 'সূরা কাহফ ও দরুদ পড়ুন'),
        (11, 0, 'জুম্মার প্রস্তুতি', 'মসজিদে যাওয়ার সময় হয়েছে'),
        (16, 0, 'দোয়া কবুলের সময়', 'আসরের পর বিশেষ দোয়া ও ইস্তেগফার করুন'),
        (20, 0, 'জুম্মা রাতের আমল', 'সূরা মূলক ও আয়াতুল কুরসি পড়ুন'),
      ];
      final slotsEn = <(String, String)>[
        ('Friday morning amal', 'Read Surah Al-Kahf and durood'),
        ('Jummah preparation', 'Time to go to the mosque'),
        ('Accepted dua time', 'Special dua and istighfar after Asr'),
        ('Friday night amal', 'Read Surah Al-Mulk and Ayatul Kursi'),
      ];
      for (var i = 0; i < slots.length; i++) {
        final (h, m, titleBn, bodyBn) = slots[i];
        final t = DateTime(f.year, f.month, f.day, h, m);
        if (t.isAfter(now)) {
          out.add(
            ExtraReminder(
              id: 900000 + week * 10 + i,
              time: t,
              title: bangla.value ? titleBn : slotsEn[i].$1,
              body: bangla.value ? bodyBn : slotsEn[i].$2,
            ),
          );
        }
      }
    }
    return out;
  }

  Future<void> setNotifEnabled(bool v) async {
    notifEnabled.value = v;
    await _prefs.setBool('notifEnabled', v);
    if (v) {
      await NotificationService.instance.requestNotificationPermission();
      await refreshPermissionState();
    }
    await rescheduleNotifications();
  }

  Future<void> setAdvanceMinutes(int v) async {
    advanceMinutes.value = v;
    await _prefs.setInt('advanceMinutes', v);
    await rescheduleNotifications();
  }

  Future<void> setNotifSound(bool v) async {
    notifSound.value = v;
    await _prefs.setBool('notifSound', v);
    await rescheduleNotifications();
  }

  Future<void> setNotifVibration(bool v) async {
    notifVibration.value = v;
    await _prefs.setBool('notifVibration', v);
    await rescheduleNotifications();
  }

  Future<void> setWaqtNotif(Waqt w, bool v) async {
    waqtNotif[w] = v;
    await _prefs.setBool('notif_${w.name}', v);
    await rescheduleNotifications();
  }

  // ---- Phase 4: Friday amal ----
  String fridayKey(DateTime friday, String itemId) =>
      '${friday.year}-${friday.month}-${friday.day}_$itemId';

  /// The Friday of the current week (today if Friday, else upcoming).
  DateTime get thisFriday {
    final n = DateTime.now();
    final d = DateTime(n.year, n.month, n.day);
    final diff = (DateTime.friday - d.weekday) % 7;
    return d.add(Duration(days: diff));
  }

  bool isAmalDone(String itemId) =>
      fridayChecks[fridayKey(thisFriday, itemId)] ?? false;

  Future<void> toggleAmal(String itemId, bool v) async {
    final key = fridayKey(thisFriday, itemId);
    if (v) {
      fridayChecks[key] = true;
    } else {
      fridayChecks.remove(key);
    }
    await _prefs.setStringList('fridayChecks', fridayChecks.keys.toList());
  }

  int get fridayDoneCount => fridaySections
      .expand((s) => s.items)
      .where((i) => isAmalDone(i.id))
      .length;
  int get fridayTotalCount => fridaySections.expand((s) => s.items).length;

  // ---- Phase 5-7: favorites & reading ----
  Future<void> toggleFavDua(String id) async {
    favDuas.contains(id) ? favDuas.remove(id) : favDuas.add(id);
    await _prefs.setStringList('favDuas', favDuas.toList());
  }

  Future<void> toggleFavHadith(String id) async {
    favHadith.contains(id) ? favHadith.remove(id) : favHadith.add(id);
    await _prefs.setStringList('favHadith', favHadith.toList());
  }

  Future<void> setQuranFontSize(double v) async {
    quranFontSize.value = v;
    await _prefs.setDouble('quranFontSize', v);
  }

  Future<void> setShowBnPronunciation(bool v) async {
    showBnPronunciation.value = v;
    await _prefs.setBool('showBnPron', v);
  }

  Future<void> setShowEnTransliteration(bool v) async {
    showEnTransliteration.value = v;
    await _prefs.setBool('showEnTranslit', v);
  }

  Future<void> setShowTranslation(bool v) async {
    showTranslation.value = v;
    await _prefs.setBool('showTransl', v);
  }

  Future<void> saveLastRead(int surah, int ayah) async {
    lastSurah.value = surah;
    lastAyah.value = ayah;
    hasLastRead.value = true;
    await _prefs.setInt('lastSurah', surah);
    await _prefs.setInt('lastAyah', ayah);
    await _prefs.setBool('hasLastRead', true);
  }

  Future<void> toggleFavSurah(int number) async {
    favSurahs.contains(number)
        ? favSurahs.remove(number)
        : favSurahs.add(number);
    await _prefs.setStringList(
      'favSurahs',
      favSurahs.map((e) => '$e').toList(),
    );
  }

  Future<void> setAudioSpeed(double v) async {
    audioSpeed.value = v.clamp(0.5, 2.0);
    await _prefs.setDouble('audioSpeed', audioSpeed.value);
  }

  Future<void> setAudioAutoplayNext(bool v) async {
    audioAutoplayNext.value = v;
    await _prefs.setBool('audioAutoplayNext', v);
  }

  Future<void> setQariId(String id) async {
    qariId.value = id;
    await _prefs.setString('qariId', id);
  }

  // ---- Phase 8: tasbih ----
  int tasbihCount(String id) => tasbihCounts[id] ?? 0;

  Future<void> incrementTasbih(String id) async {
    tasbihCounts[id] = tasbihCount(id) + 1;
    await _prefs.setInt('tasbih_$id', tasbihCounts[id]!);
  }

  Future<void> resetTasbih(String id) async {
    tasbihCounts[id] = 0;
    await _prefs.setInt('tasbih_$id', 0);
  }

  Future<void> setTasbihTarget(int v) async {
    tasbihTarget.value = v;
    await _prefs.setInt('tasbihTarget', v);
  }
}
