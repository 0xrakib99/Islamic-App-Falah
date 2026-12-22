import 'dart:convert';

import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "আজ শুক্রবার" agenda gap features (v23): only what Falah did not
/// already have. New data lives in Hive boxes (agenda Phase 16);
/// existing SharedPreferences data (prayer, Quran, tasbih counts…)
/// is untouched so no user data breaks.
class AjController extends GetxController {
  Box<dynamic>? _user;
  Box<dynamic>? _amal;
  Box<dynamic>? _tasbih;
  Box<dynamic>? _bookmark;
  Box<dynamic>? _settings;
  Box<dynamic>? _journal;
  Box<dynamic>? _reminder;

  final onboardingDone = true.obs;
  final profileName = ''.obs;
  final profileInfo = ''.obs;
  final profileImageB64 = ''.obs;

  final sunnahChecks = <String, bool>{}.obs;
  final duroodDaily = <String, int>{}.obs;
  final goodDeedChecks = <String, bool>{}.obs;
  final quranAyahsDaily = <String, int>{}.obs;
  final journal = <String, String>{}.obs;
  final savedArticles = <String>{}.obs;
  final quizBest = 0.obs;
  final customTasbih = <String>[].obs;
  final tasbihHistory = <String>[].obs;
  final customReminders = <Map<String, dynamic>>[].obs;

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Next Friday (today if Friday) at local midnight.
  static DateTime nextFriday(DateTime now) {
    final d = DateTime(now.year, now.month, now.day);
    return d.add(Duration(days: (DateTime.friday - d.weekday) % 7));
  }

  static Duration fridayCountdown(DateTime now) {
    var f = nextFriday(now);
    if (!f.isAfter(now)) f = f.add(const Duration(days: 7));
    return f.difference(now);
  }

  static String greetingKey(DateTime now) {
    final h = now.hour;
    if (h < 5) return 'greet_night';
    if (h < 12) return 'greet_morning';
    if (h < 16) return 'greet_noon';
    if (h < 19) return 'greet_evening';
    return 'greet_night';
  }

  Future<void> load() async {
    try {
      await Hive.initFlutter();
      _user = await Hive.openBox<dynamic>('userBox');
      _amal = await Hive.openBox<dynamic>('amalBox');
      _tasbih = await Hive.openBox<dynamic>('tasbihBox');
      _bookmark = await Hive.openBox<dynamic>('bookmarkBox');
      _settings = await Hive.openBox<dynamic>('settingsBox');
      _journal = await Hive.openBox<dynamic>('journalBox');
      _reminder = await Hive.openBox<dynamic>('reminderBox');
    } catch (_) {
      // Storage unavailable (e.g. some test/web contexts): features
      // still work in-memory for the session.
    }
    final prefs = await SharedPreferences.getInstance();
    final seen = _settings?.get('onboardingDone') as bool?;
    if (seen != null) {
      onboardingDone.value = seen;
    } else if (prefs.containsKey('districtId') || prefs.containsKey('bangla')) {
      // Existing Falah user updating: do not force onboarding.
      onboardingDone.value = true;
      await _settings?.put('onboardingDone', true);
    } else {
      onboardingDone.value = false;
    }
    profileName.value = (_user?.get('name') as String?) ?? '';
    profileInfo.value = (_user?.get('info') as String?) ?? '';
    profileImageB64.value = (_user?.get('imageB64') as String?) ?? '';
    _loadMap(_amal, 'sunnahChecks', sunnahChecks);
    _loadIntMap(_amal, 'duroodDaily', duroodDaily);
    _loadMap(_amal, 'goodDeedChecks', goodDeedChecks);
    _loadIntMap(_amal, 'quranAyahsDaily', quranAyahsDaily);
    final j = _journal?.get('entries');
    if (j is Map) {
      journal.assignAll(j.map((k, v) => MapEntry('$k', '$v')));
    }
    savedArticles.assignAll(
      ((_bookmark?.get('articles') as List?) ?? const []).map((e) => '$e'),
    );
    quizBest.value = (_bookmark?.get('quizBest') as int?) ?? 0;
    customTasbih.assignAll(
      ((_tasbih?.get('custom') as List?) ?? const []).map((e) => '$e'),
    );
    tasbihHistory.assignAll(
      ((_tasbih?.get('history') as List?) ?? const []).map((e) => '$e'),
    );
    final rems = _reminder?.get('custom');
    if (rems is List) {
      customReminders.assignAll(
        rems.whereType<Map>().map((e) => e.map((k, v) => MapEntry('$k', v))),
      );
    }
  }

  void _loadMap(Box<dynamic>? box, String key, RxMap<String, bool> target) {
    final v = box?.get(key);
    if (v is Map) {
      target.assignAll(v.map((k, val) => MapEntry('$k', val == true)));
    }
  }

  void _loadIntMap(Box<dynamic>? box, String key, RxMap<String, int> target) {
    final v = box?.get(key);
    if (v is Map) {
      target.assignAll(
        v.map((k, val) => MapEntry('$k', (val as num?)?.toInt() ?? 0)),
      );
    }
  }

  Future<void> completeOnboarding() async {
    onboardingDone.value = true;
    await _settings?.put('onboardingDone', true);
  }

  Future<void> replayOnboarding() async {
    onboardingDone.value = false;
    await _settings?.put('onboardingDone', false);
  }

  Future<void> saveProfile({
    required String name,
    required String info,
    String? imageB64,
  }) async {
    profileName.value = name;
    profileInfo.value = info;
    if (imageB64 != null) profileImageB64.value = imageB64;
    await _user?.put('name', name);
    await _user?.put('info', info);
    await _user?.put('imageB64', profileImageB64.value);
  }

  String get _fridayKey => dateKey(nextFriday(DateTime.now()));

  bool isSunnahDone(String id) => sunnahChecks['${_fridayKey}_$id'] ?? false;

  Future<void> toggleSunnah(String id, bool v) async {
    final key = '${_fridayKey}_$id';
    v ? sunnahChecks[key] = true : sunnahChecks.remove(key);
    await _amal?.put('sunnahChecks', Map<String, bool>.from(sunnahChecks));
  }

  int get duroodToday => duroodDaily[dateKey(DateTime.now())] ?? 0;
  int get duroodTotal => duroodDaily.values.fold(0, (a, b) => a + b);

  Future<void> addDurood([int n = 1]) async {
    final key = dateKey(DateTime.now());
    duroodDaily[key] = (duroodDaily[key] ?? 0) + n;
    await _amal?.put('duroodDaily', Map<String, int>.from(duroodDaily));
  }

  bool isGoodDeedDone(String id, [DateTime? date]) =>
      goodDeedChecks['${dateKey(date ?? DateTime.now())}_$id'] ?? false;

  Future<void> toggleGoodDeed(String id, bool v) async {
    final key = '${dateKey(DateTime.now())}_$id';
    v ? goodDeedChecks[key] = true : goodDeedChecks.remove(key);
    await _amal?.put('goodDeedChecks', Map<String, bool>.from(goodDeedChecks));
  }

  int get quranAyahsToday => quranAyahsDaily[dateKey(DateTime.now())] ?? 0;

  Future<void> addQuranAyahs(int n) async {
    final key = dateKey(DateTime.now());
    quranAyahsDaily[key] = ((quranAyahsDaily[key] ?? 0) + n).clamp(0, 6236);
    await _amal?.put('quranAyahsDaily', Map<String, int>.from(quranAyahsDaily));
  }

  Future<void> saveJournal(String text) async {
    final key = dateKey(DateTime.now());
    text.trim().isEmpty ? journal.remove(key) : journal[key] = text.trim();
    await _journal?.put('entries', Map<String, String>.from(journal));
  }

  Future<void> toggleSavedArticle(String id) async {
    savedArticles.contains(id)
        ? savedArticles.remove(id)
        : savedArticles.add(id);
    await _bookmark?.put('articles', savedArticles.toList());
  }

  Future<void> saveQuizScore(int score) async {
    if (score > quizBest.value) {
      quizBest.value = score;
      await _bookmark?.put('quizBest', score);
    }
  }

  Future<void> addCustomTasbih(String name) async {
    final n = name.trim();
    if (n.isEmpty || customTasbih.contains(n)) return;
    customTasbih.add(n);
    await _tasbih?.put('custom', customTasbih.toList());
  }

  Future<void> removeCustomTasbih(String name) async {
    customTasbih.remove(name);
    await _tasbih?.put('custom', customTasbih.toList());
  }

  Future<void> logTasbihHistory(String name, int count) async {
    if (count <= 0) return;
    tasbihHistory.insert(0, '${dateKey(DateTime.now())}|$name|$count');
    if (tasbihHistory.length > 100) {
      tasbihHistory.removeRange(100, tasbihHistory.length);
    }
    await _tasbih?.put('history', tasbihHistory.toList());
  }

  Future<void> saveReminder(Map<String, dynamic> reminder) async {
    final id = reminder['id'];
    final i = customReminders.indexWhere((r) => r['id'] == id);
    i >= 0 ? customReminders[i] = reminder : customReminders.add(reminder);
    customReminders.refresh();
    await _reminder?.put(
      'custom',
      customReminders.map((r) => Map<String, dynamic>.from(r)).toList(),
    );
  }

  Future<void> deleteReminder(Object? id) async {
    customReminders.removeWhere((r) => r['id'] == id);
    await _reminder?.put(
      'custom',
      customReminders.map((r) => Map<String, dynamic>.from(r)).toList(),
    );
  }

  /// Pure planner: next occurrences (14 days) for custom reminders.
  /// days: weekday numbers 1=Mon..7=Sun; empty = every day.
  static List<({int id, DateTime time, String title})> planCustomReminders(
    List<Map<String, dynamic>> reminders,
    DateTime now,
  ) {
    final out = <({int id, DateTime time, String title})>[];
    for (final r in reminders) {
      if (r['enabled'] == false) continue;
      final title = '${r['title'] ?? ''}'.trim();
      if (title.isEmpty) continue;
      final minutes = (r['minutes'] as num?)?.toInt() ?? 0;
      final days = ((r['days'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toSet();
      final baseId = (r['id'] as num?)?.toInt() ?? title.hashCode.abs();
      for (var i = 0; i < 14; i++) {
        final d = DateTime(now.year, now.month, now.day + i);
        if (days.isNotEmpty && !days.contains(d.weekday)) continue;
        final t = d.add(Duration(minutes: minutes));
        if (t.isAfter(now)) {
          out.add((
            id: 800000 + (baseId % 90000) * 20 + i,
            time: t,
            title: title,
          ));
        }
      }
    }
    out.sort((a, b) => a.time.compareTo(b.time));
    return out;
  }

  /// Tracker statistics from real stored data.
  ({int prayer, int durood, int quran, int deeds}) statsForRange(
    DateTime start,
    DateTime end,
    int Function(DateTime) prayedCount,
  ) {
    var prayer = 0, durood = 0, quran = 0, deeds = 0;
    for (
      var d = DateTime(start.year, start.month, start.day);
      !d.isAfter(end);
      d = d.add(const Duration(days: 1))
    ) {
      prayer += prayedCount(d);
      durood += duroodDaily[dateKey(d)] ?? 0;
      quran += quranAyahsDaily[dateKey(d)] ?? 0;
      deeds += goodDeedChecks.keys
          .where((k) => k.startsWith('${dateKey(d)}_'))
          .length;
    }
    return (prayer: prayer, durood: durood, quran: quran, deeds: deeds);
  }

  static String encodeImage(List<int> bytes) => base64Encode(bytes);
}
