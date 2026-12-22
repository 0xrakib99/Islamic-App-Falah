import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/data/islamic_data.dart';
import 'package:falah/data/surah_meta.dart';
import 'package:falah/services/calendar_service.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:falah/services/quran_audio.dart';
import 'package:falah/widgets/premium_theme.dart';
import 'package:falah/screens/aj_views.dart';
import 'package:falah/screens/main_views.dart'
    show green, gold, SettingsActionButton;

// ---------------- Phase 4: Friday Amal ----------------

class FridayView extends StatelessWidget {
  const FridayView({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('friday_amal'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final done = c.fridayDoneCount;
        final total = c.fridayTotalCount;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: green.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'weekly_progress'.tr}: '
                      '${bn ? PrayerService.toBanglaDigits('$done') : done}/'
                      '${bn ? PrayerService.toBanglaDigits('$total') : total}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      color: gold,
                      backgroundColor: green.withValues(alpha: 0.2),
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat(
                        'EEEE, d MMMM yyyy',
                        bn ? 'bn' : 'en',
                      ).format(c.thisFriday),
                    ),
                  ],
                ),
              ),
            ),
            for (final section in fridaySections) ...[
              const SizedBox(height: 16),
              Text(
                bn ? section.titleBn : section.titleEn,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                bn ? section.timeBn : section.timeEn,
                style: const TextStyle(color: gold),
              ),
              const SizedBox(height: 6),
              for (final item in section.items)
                Card(
                  child: CheckboxListTile(
                    value: c.isAmalDone(item.id),
                    onChanged: (v) => c.toggleAmal(item.id, v ?? false),
                    title: Text(bn ? item.titleBn : item.titleEn),
                    subtitle: Text(bn ? item.detailBn : item.detailEn),
                    secondary: Icon(
                      c.isAmalDone(item.id)
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: green,
                    ),
                  ),
                ),
            ],
            const FridayExtras(),
          ],
        );
      }),
    );
  }
}

// ---------------- Phase 5: Quran ----------------

const surahNamesBn = <String>[
  'আল-ফাতিহা',
  'আল-বাকারা',
  'আলে-ইমরান',
  'আন-নিসা',
  'আল-মায়িদা',
  'আল-আনআম',
  'আল-আরাফ',
  'আল-আনফাল',
  'আত-তাওবা',
  'ইউনুস',
  'হুদ',
  'ইউসুফ',
  'আর-রাদ',
  'ইব্রাহিম',
  'আল-হিজর',
  'আন-নাহল',
  'আল-ইসরা',
  'আল-কাহফ',
  'মারইয়াম',
  'ত্বা-হা',
  'আল-আম্বিয়া',
  'আল-হাজ্জ',
  'আল-মুমিনুন',
  'আন-নূর',
  'আল-ফুরকান',
  'আশ-শুআরা',
  'আন-নামল',
  'আল-কাসাস',
  'আল-আনকাবুত',
  'আর-রূম',
  'লুকমান',
  'আস-সাজদা',
  'আল-আহযাব',
  'সাবা',
  'ফাতির',
  'ইয়াসীন',
  'আস-সাফফাত',
  'সোয়াদ',
  'আয-যুমার',
  'গাফির',
  'ফুসসিলাত',
  'আশ-শূরা',
  'আয-যুখরুফ',
  'আদ-দুখান',
  'আল-জাসিয়া',
  'আল-আহকাফ',
  'মুহাম্মাদ',
  'আল-ফাতহ',
  'আল-হুজুরাত',
  'ক্বাফ',
  'আয-যারিয়াত',
  'আত-তূর',
  'আন-নাজম',
  'আল-কামার',
  'আর-রাহমান',
  'আল-ওয়াকিয়া',
  'আল-হাদীদ',
  'আল-মুজাদালা',
  'আল-হাশর',
  'আল-মুমতাহিনা',
  'আস-সাফ',
  'আল-জুমুআ',
  'আল-মুনাফিকুন',
  'আত-তাগাবুন',
  'আত-তালাক',
  'আত-তাহরীম',
  'আল-মুলক',
  'আল-কলম',
  'আল-হাক্কাহ',
  'আল-মাআরিজ',
  'নূহ',
  'আল-জিন',
  'আল-মুজ্জাম্মিল',
  'আল-মুদ্দাসসির',
  'আল-কিয়ামা',
  'আল-ইনসান',
  'আল-মুরসালাত',
  'আন-নাবা',
  'আন-নাযিআত',
  'আবাসা',
  'আত-তাকভীর',
  'আল-ইনফিতার',
  'আল-মুতাফফিফীন',
  'আল-ইনশিকাক',
  'আল-বুরুজ',
  'আত-তারিক',
  'আল-আলা',
  'আল-গাশিয়া',
  'আল-ফাজর',
  'আল-বালাদ',
  'আশ-শামস',
  'আল-লাইল',
  'আদ-দুহা',
  'আশ-শারহ',
  'আত-তীন',
  'আল-আলাক',
  'আল-কদর',
  'আল-বাইয়্যিনা',
  'আয-যিলযাল',
  'আল-আদিয়াত',
  'আল-কারিয়া',
  'আত-তাকাসুর',
  'আল-আসর',
  'আল-হুমাযা',
  'আল-ফীল',
  'কুরাইশ',
  'আল-মাউন',
  'আল-কাউসার',
  'আল-কাফিরুন',
  'আন-নাসর',
  'আল-মাসাদ',
  'আল-ইখলাস',
  'আল-ফালাক',
  'আন-নাস',
];

class Surah {
  final int number;
  final String nameAr;
  final String nameEn;
  final String meaning;
  final String revelation;
  // [arabic, banglaMeaning, enTransliteration, bnPronunciation]
  final List<List<String>> ayahs;
  const Surah(
    this.number,
    this.nameAr,
    this.nameEn,
    this.meaning,
    this.revelation,
    this.ayahs,
  );

  /// Bangla name, e.g. আল-ফাতিহা (shown as সূরা আল-ফাতিহা).
  String get nameBn => number >= 1 && number <= surahNamesBn.length
      ? surahNamesBn[number - 1]
      : nameEn;
}

/// Parses the bundled Quran JSON. Top-level so it can run in a
/// background isolate via [compute]: parsing 5.8 MB on the UI thread
/// was why the Quran tab showed a progress spinner for seconds (v18).
List<Surah> parseQuranData(List<String> raws) {
  final list = jsonDecode(raws[0]) as List;
  final bnPron = (jsonDecode(raws[1]) as List).cast<String>();
  var index = 0;
  return list.map((e) {
    final m = e as Map<String, dynamic>;
    return Surah(
      m['n'] as int,
      m['ar'] as String,
      m['en'] as String,
      m['meaning'] as String,
      m['rev'] as String,
      (m['ayahs'] as List).map((a) {
        final ayah = (a as List).map((x) => x as String).toList();
        ayah.add(index < bnPron.length ? bnPron[index] : '');
        index++;
        return ayah;
      }).toList(),
    );
  }).toList();
}

class QuranData {
  static List<Surah>? _cache;
  static Future<List<Surah>>? _loading;

  /// Already-parsed surahs, or null while the background parse runs.
  static List<Surah>? get cached => _cache;

  static Future<List<Surah>> load() {
    if (_cache != null) return Future.value(_cache);
    return _loading ??= () async {
      try {
        final raws = await Future.wait([
          rootBundle.loadString('assets/quran.json'),
          rootBundle.loadString('assets/quran_bn_pronunciation.json'),
        ]);
        final parsed = await compute(parseQuranData, raws);
        _cache = parsed;
        return parsed;
      } catch (_) {
        _loading = null; // allow retry after a load failure
        rethrow;
      }
    }();
  }

  /// Fire-and-forget background preload (called from the splash gate).
  static Future<void> preload() async {
    try {
      await load();
    } catch (_) {
      // Reader/list tap will retry and surface the error then.
    }
  }

  /// Opens the reader for [meta], awaiting the background parse only if
  /// it has not finished yet. No progress spinner is shown (v18).
  static Future<void> openReader(
    SurahMeta meta, {
    int? ayah,
    int? endAyah,
    String? title,
  }) async {
    final surahs = await load();
    final surah = surahs[meta.number - 1];
    await Get.to(
      () => SurahReader(
        surah: surah,
        ayah: ayah,
        endAyah: endAyah ?? (ayah == null ? null : surah.ayahs.length),
        title: title,
      ),
    );
  }
}

/// Juz (para) start positions: (surah, ayah) for juz 1..30.
const juzStarts = <(int, int)>[
  (1, 1),
  (2, 142),
  (2, 253),
  (3, 93),
  (4, 24),
  (4, 148),
  (5, 82),
  (6, 111),
  (7, 88),
  (8, 41),
  (9, 93),
  (11, 6),
  (12, 53),
  (15, 1),
  (17, 1),
  (18, 75),
  (21, 1),
  (23, 1),
  (25, 21),
  (27, 56),
  (29, 46),
  (33, 31),
  (36, 28),
  (39, 32),
  (41, 47),
  (46, 1),
  (51, 31),
  (58, 1),
  (67, 1),
  (78, 1),
];

/// App-wide real-recitation player, created once with the surah ayah
/// counts and the saved qari/speed/autoplay settings.
QuranAudioPlayer quranPlayer(AppController c) {
  final player = QuranAudioPlayer.instance ??= QuranAudioPlayer(
    ayahCounts: surahMetas.map((m) => m.ayahCount).toList(),
  );
  player.qari = qariById(c.qariId.value);
  player.speed = c.audioSpeed.value;
  player.autoplayNextSurah = c.audioAutoplayNext.value;
  return player;
}

/// Bottom mini player: current surah/ayah, progress, prev/play/next.
class QuranMiniPlayer extends StatelessWidget {
  final bool dark;
  const QuranMiniPlayer({super.key, this.dark = false});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final player = quranPlayer(c);
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        if (!player.active) return const SizedBox.shrink();
        final bn = c.bangla.value;
        final fg = dark ? Colors.white : const Color(0xFF241C10);
        final meta = surahMetas[player.surah! - 1];
        final total = meta.ayahCount;
        String d(String v) => bn ? PrayerService.toBanglaDigits(v) : v;
        final dur = player.duration.inMilliseconds;
        final pos = player.position.inMilliseconds.clamp(0, dur == 0 ? 0 : dur);
        return Material(
          color: dark ? const Color(0xFF1C2A21) : const Color(0xFFE7D9B8),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          player.hasError
                              ? (bn
                                    ? 'অডিও চলছে না — ইন্টারনেট সংযোগ যাচাই করুন'
                                    : 'Audio failed — check your internet connection')
                              : '${bn ? surahNamesBn[meta.number - 1] : meta.nameEn}'
                                    ' • ${bn ? 'আয়াত' : 'Ayah'} ${d('${player.ayah}')}/${d('$total')}'
                                    ' • ${bn ? player.qari.nameBn : player.qari.nameEn}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (player.buffering && !player.hasError)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  Slider(
                    key: const ValueKey('quran-audio-progress'),
                    value: dur == 0 ? 0 : pos / dur,
                    activeColor: fg,
                    onChanged: dur == 0
                        ? null
                        : (v) => player.seek(
                            Duration(milliseconds: (v * dur).round()),
                          ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        key: const ValueKey('quran-audio-prev'),
                        icon: Icon(Icons.skip_previous, color: fg),
                        onPressed: player.previous,
                      ),
                      IconButton(
                        key: const ValueKey('quran-audio-toggle'),
                        icon: Icon(
                          player.playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_fill,
                          color: fg,
                          size: 40,
                        ),
                        onPressed: player.togglePlayPause,
                      ),
                      IconButton(
                        key: const ValueKey('quran-audio-next'),
                        icon: Icon(Icons.skip_next, color: fg),
                        onPressed: player.next,
                      ),
                      IconButton(
                        key: const ValueKey('quran-audio-stop'),
                        icon: Icon(Icons.stop_circle_outlined, color: fg),
                        onPressed: player.stop,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class QuranView extends StatefulWidget {
  const QuranView({super.key});
  @override
  State<QuranView> createState() => _QuranViewState();
}

class _QuranViewState extends State<QuranView> {
  static const _cream = Color(0xFFF4EAD2);
  static const _creamDeep = Color(0xFFE7D9B8);
  static const _ink = Color(0xFF241C10);

  String query = '';
  // 0 last read (action), 1 search/list, 2 audio, 3 settings.
  int tab = 1;
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  String _digits(String v, bool bn) => bn ? PrayerService.toBanglaDigits(v) : v;

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
    );
  }

  Future<void> _openLastRead(AppController c) async {
    if (!c.hasLastRead.value) {
      _msg(
        c.bangla.value
            ? 'এখনো কোনো আয়াত পড়া হয়নি। একটি সূরা খুলে আয়াতে tap করুন।'
            : 'Nothing read yet. Open a surah and tap an ayah.',
      );
      return;
    }
    final meta = surahMetas[(c.lastSurah.value - 1).clamp(0, 113)];
    await QuranData.openReader(meta, ayah: c.lastAyah.value);
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    // Cream/beige Quran screen like Rakib's reference (v29): top icon
    // tabs (last read, search, audio, settings), search bar, surah
    // rows with favorite hearts and a juz rail.
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: quranPlayer(c),
          builder: (context, _) => Obx(() {
            final bn = c.bangla.value;
            final favs = c.favSurahs.toSet();
            final fontSize = c.quranFontSize.value;
            final showBnPron = c.showBnPronunciation.value;
            final showEnTranslit = c.showEnTransliteration.value;
            final showTransl = c.showTranslation.value;
            final speed = c.audioSpeed.value;
            final autoplay = c.audioAutoplayNext.value;
            final qariId = c.qariId.value;
            final player = quranPlayer(c);
            String norm(String v) =>
                v.toLowerCase().replaceAll(RegExp(r"[-'\s]"), '');
            final qRaw = query.trim();
            final q = qRaw
                .replaceAllMapped(
                  RegExp(r'[০-৯]'),
                  (m) => '${'০১২৩৪৫৬৭৮৯'.indexOf(m[0]!)}',
                )
                .toLowerCase();
            final filtered = surahMetas.where((s) {
              final nameBn = surahNamesBn[s.number - 1];
              return q.isEmpty ||
                  s.nameEn.toLowerCase().contains(q) ||
                  norm(s.nameEn).contains(norm(q)) ||
                  nameBn.contains(qRaw) ||
                  norm(nameBn).contains(norm(qRaw)) ||
                  s.number.toString() == q ||
                  s.nameAr.contains(qRaw);
            }).toList();

            Widget topTab(int i, IconData icon, String label) {
              final selected = tab == i;
              return Expanded(
                child: InkWell(
                  key: ValueKey('quran-tab-$i'),
                  onTap: () {
                    if (i == 0) {
                      _openLastRead(c);
                      return;
                    }
                    setState(() => tab = i);
                    if (i == 1) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _searchFocus.requestFocus(),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        Icon(icon, color: _ink, size: 26),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: TextStyle(
                            color: _ink,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 3,
                          width: 44,
                          color: selected ? _ink : Colors.transparent,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            Widget surahRow(SurahMeta s) {
              final nameBn = surahNamesBn[s.number - 1];
              final fav = favs.contains(s.number);
              final playing = player.isPlayingSurah(s.number);
              final current = player.surah == s.number;
              return InkWell(
                onTap: () => QuranData.openReader(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFFD8C69A)),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 34,
                        child: Text(
                          _digits('${s.number}', bn),
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bn ? nameBn : s.nameEn,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  s.revelation == 'Meccan'
                                      ? Icons.mosque
                                      : Icons.location_city,
                                  size: 15,
                                  color: _ink,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '${_digits('${s.ayahCount}', bn)}'
                                    '${bn ? ' • ${s.nameEn}' : ' • $nameBn'}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF5A4A2E),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (tab == 2)
                        IconButton(
                          key: ValueKey('quran-play-${s.number}'),
                          icon: Icon(
                            playing
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_fill,
                            color: current ? green : _ink,
                            size: 30,
                          ),
                          onPressed: () => player.toggleSurah(s.number),
                        ),
                      IconButton(
                        key: ValueKey('quran-fav-${s.number}'),
                        icon: Icon(
                          fav ? Icons.favorite : Icons.favorite_border,
                          color: _ink,
                          size: 26,
                        ),
                        onPressed: () => c.toggleFavSurah(s.number),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                Row(
                  children: [
                    topTab(0, Icons.menu_book, bn ? 'লাস্ট রিড' : 'Last read'),
                    topTab(1, Icons.search, bn ? 'সার্চ' : 'Search'),
                    topTab(2, Icons.library_music, bn ? 'অডিও' : 'Audio'),
                    topTab(3, Icons.settings, bn ? 'সেটিংস' : 'Settings'),
                  ],
                ),
                const Divider(height: 1, color: Color(0xFFC9B37E)),
                if (tab == 3)
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(
                          bn ? 'কুরআন সেটিংস' : 'Quran settings',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${'font_size'.tr}: ${_digits('${fontSize.round()}', bn)}',
                          style: const TextStyle(color: _ink),
                        ),
                        Slider(
                          value: fontSize,
                          min: 18,
                          max: 42,
                          divisions: 12,
                          activeColor: _ink,
                          onChanged: c.setQuranFontSize,
                        ),
                        SwitchListTile(
                          title: Text(
                            'show_bn_pronunciation'.tr,
                            style: const TextStyle(color: _ink),
                          ),
                          value: showBnPron,
                          onChanged: c.setShowBnPronunciation,
                        ),
                        SwitchListTile(
                          title: Text(
                            'show_en_transliteration'.tr,
                            style: const TextStyle(color: _ink),
                          ),
                          value: showEnTranslit,
                          onChanged: c.setShowEnTransliteration,
                        ),
                        SwitchListTile(
                          title: Text(
                            'show_translation'.tr,
                            style: const TextStyle(color: _ink),
                          ),
                          value: showTransl,
                          onChanged: c.setShowTranslation,
                        ),
                        const Divider(color: Color(0xFFC9B37E)),
                        Text(
                          bn ? 'অডিও গতি' : 'Audio speed',
                          style: const TextStyle(color: _ink),
                        ),
                        Slider(
                          value: speed,
                          min: 0.5,
                          max: 2.0,
                          divisions: 6,
                          label: '${speed}x',
                          activeColor: _ink,
                          onChanged: (v) {
                            c.setAudioSpeed(v);
                            player.setSpeed(v);
                          },
                        ),
                        Text(
                          bn ? 'ক্বারী' : 'Qari',
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        RadioGroup<String>(
                          groupValue: qariId,
                          onChanged: (v) {
                            if (v == null) return;
                            c.setQariId(v);
                            player.setQari(qariById(v));
                          },
                          child: Column(
                            children: [
                              for (final q in qaris)
                                RadioListTile<String>(
                                  key: ValueKey('quran-qari-${q.id}'),
                                  title: Text(
                                    bn ? q.nameBn : q.nameEn,
                                    style: const TextStyle(color: _ink),
                                  ),
                                  value: q.id,
                                  activeColor: _ink,
                                ),
                            ],
                          ),
                        ),
                        Text(
                          bn
                              ? 'আসল ক্বারীর তিলাওয়াত ইন্টারনেট থেকে চলবে — ইন্টারনেট সংযোগ লাগবে।'
                              : 'Real qari recitation streams online — internet connection needed.',
                          style: const TextStyle(color: Color(0xFF5A4A2E)),
                        ),
                        SwitchListTile(
                          title: Text(
                            bn
                                ? 'পরের সূরা নিজে থেকে চলবে'
                                : 'Autoplay next surah',
                            style: const TextStyle(color: _ink),
                          ),
                          value: autoplay,
                          onChanged: (v) {
                            c.setAudioAutoplayNext(v);
                            player.autoplayNextSurah = v;
                          },
                        ),
                      ],
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: TextField(
                      focusNode: _searchFocus,
                      style: const TextStyle(color: _ink),
                      decoration: InputDecoration(
                        hintText: bn ? 'সার্চ করুন' : 'Search',
                        hintStyle: const TextStyle(color: Color(0xFF7A6A4A)),
                        filled: true,
                        fillColor: _creamDeep,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (v) => setState(() => query = v),
                    ),
                  ),
                  if (tab == 2)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          bn
                              ? 'ক্বারী: ${player.qari.nameBn} — আসল তিলাওয়াত, ইন্টারনেট লাগবে'
                              : 'Qari: ${player.qari.nameEn} — real recitation, internet needed',
                          style: const TextStyle(
                            color: Color(0xFF5A4A2E),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    bn
                                        ? 'কোনো সূরা পাওয়া যায়নি'
                                        : 'No surah found',
                                    style: const TextStyle(color: _ink),
                                  ),
                                )
                              : ListView.builder(
                                  key: const ValueKey('quran-surah-list'),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, i) =>
                                      surahRow(filtered[i]),
                                ),
                        ),
                        Container(
                          width: 46,
                          decoration: const BoxDecoration(
                            border: Border(
                              left: BorderSide(color: Color(0xFFD8C69A)),
                            ),
                          ),
                          child: ListView.builder(
                            key: const ValueKey('quran-juz-rail'),
                            itemCount: 30,
                            itemBuilder: (context, i) {
                              final (surahNo, ayahNo) = juzStarts[i];
                              return InkWell(
                                key: ValueKey('quran-juz-${i + 1}'),
                                onTap: () => QuranData.openReader(
                                  surahMetas[surahNo - 1],
                                  ayah: ayahNo,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    _digits('${i + 1}', bn),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: _ink,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const QuranMiniPlayer(),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class SurahReader extends StatefulWidget {
  final Surah surah;
  final int? ayah;

  /// When set with [ayah], only ayahs ayah..endAyah are shown
  /// (Important Amal selections such as Ayatul Kursi 2:255).
  final int? endAyah;

  /// Optional AppBar title override (e.g. আয়াতুল কুরসী).
  final String? title;
  const SurahReader({
    super.key,
    required this.surah,
    this.ayah,
    this.endAyah,
    this.title,
  });
  @override
  State<SurahReader> createState() => _SurahReaderState();
}

class _SurahReaderState extends State<SurahReader> {
  final _scroll = ScrollController();
  final _ayahKeys = <int, GlobalKey>{};
  int _lastScrolledAyah = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToPlayingAyah(QuranAudioPlayer player) {
    if (player.surah != widget.surah.number || !player.playing) return;
    if (_lastScrolledAyah == player.ayah) return;
    _lastScrolledAyah = player.ayah;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _ayahKeys[player.ayah]?.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          alignment: 0.25,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.ayah != null && widget.endAyah == null && _scroll.hasClients) {
        _scroll.jumpTo(
          ((widget.ayah! - 1) * 190.0).clamp(
            0,
            _scroll.position.maxScrollExtent,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final s = widget.surah;
    // Reader (incl. Important Amal): plain dark, white text, no theme.
    final player = quranPlayer(c);
    return ThemedScaffold(
      plain: true,
      bottomNavigationBar: const QuranMiniPlayer(dark: true),
      appBar: PremiumAppBar(
        plain: true,
        title: Text(
          widget.title ?? '${s.number}. সূরা ${s.nameBn} (${s.nameEn})',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields, color: Colors.white),
            onPressed: () => _fontSheet(context, c),
          ),
          const SettingsActionButton(plain: true),
        ],
      ),
      // Read the Rx values synchronously in the Obx builder: reading them
      // only inside the lazy itemBuilder (which runs after the builder
      // returns) makes GetX throw "improper use of a GetX" -> red screen.
      body: ListenableBuilder(
        listenable: player,
        builder: (context, _) {
          _scrollToPlayingAyah(player);
          return Obx(() {
            final fontSize = c.quranFontSize.value;
            final showBnPron = c.showBnPronunciation.value;
            final showEnTranslit = c.showEnTransliteration.value;
            final showTransl = c.showTranslation.value;
            final start = (widget.ayah ?? 1).clamp(1, s.ayahs.length);
            final end = widget.endAyah == null
                ? s.ayahs.length
                : widget.endAyah!.clamp(start, s.ayahs.length);
            final ranged = widget.endAyah != null;
            return ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: (ranged ? end - start + 1 : s.ayahs.length) + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(
                    children: [
                      Text(
                        s.nameAr,
                        style: const TextStyle(
                          fontSize: 30,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'সূরা ${s.nameBn} (${s.nameEn})'
                        '${ranged ? ' • ${s.number}:$start${end == start ? '' : '-$end'}' : ''}',
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                      ),
                      if (s.number == 18 && !ranged)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            children: [
                              Text(
                                '${'kahf_progress'.tr}: '
                                '${c.lastSurah.value == 18 ? c.lastAyah.value : 0}/110',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: c.lastSurah.value == 18
                                    ? (c.lastAyah.value / 110).clamp(0, 1)
                                    : 0,
                                color: gold,
                              ),
                            ],
                          ),
                        ),
                      if (s.number != 9)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                            'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                            style: TextStyle(fontSize: 26, color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      const Divider(),
                    ],
                  );
                }
                final ayahNo = ranged ? start + i - 1 : i;
                final a = s.ayahs[ayahNo - 1];
                final playingHere = player.isCurrentAyah(s.number, ayahNo);
                final highlighted = widget.ayah == ayahNo || playingHere;
                return Card(
                  key: _ayahKeys.putIfAbsent(ayahNo, () => GlobalKey()),
                  color: playingHere
                      ? green.withValues(alpha: 0.35)
                      : highlighted
                      ? Colors.white.withValues(alpha: 0.10)
                      : null,
                  child: InkWell(
                    onTap: () => c.saveLastRead(s.number, ayahNo),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.12,
                                ),
                                child: Text(
                                  '$ayahNo',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: ValueKey(
                                  'reader-play-${s.number}-$ayahNo',
                                ),
                                icon: Icon(
                                  playingHere && player.playing
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_outline,
                                  color: Colors.white,
                                ),
                                onPressed: () =>
                                    player.toggleAyah(s.number, ayahNo),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            a[0],
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: fontSize,
                              height: 1.9,
                              color: Colors.white,
                            ),
                          ),
                          if (showBnPron && a.length > 3) ...[
                            const SizedBox(height: 8),
                            Text(
                              a[3],
                              style: TextStyle(
                                fontSize: fontSize * 0.66,
                                height: 1.6,
                                color: Colors.white,
                              ),
                            ),
                          ],
                          if (showEnTranslit && a.length > 2) ...[
                            const SizedBox(height: 6),
                            Text(
                              a[2],
                              style: TextStyle(
                                fontSize: fontSize * 0.58,
                                fontStyle: FontStyle.italic,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                          if (showTransl && a.length > 1) ...[
                            const SizedBox(height: 6),
                            Text(
                              a[1],
                              style: TextStyle(fontSize: fontSize * 0.62),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          });
        },
      ),
    );
  }

  void _fontSheet(BuildContext context, AppController c) {
    Get.bottomSheet(
      Obx(
        () => Material(
          color: const Color(0xFF151A17),
          textStyle: const TextStyle(color: Colors.white),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'font_size'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: c.quranFontSize.value,
                  min: 18,
                  max: 42,
                  divisions: 12,
                  label: c.quranFontSize.value.round().toString(),
                  onChanged: c.setQuranFontSize,
                ),
                SwitchListTile(
                  title: Text('show_bn_pronunciation'.tr),
                  value: c.showBnPronunciation.value,
                  onChanged: c.setShowBnPronunciation,
                ),
                SwitchListTile(
                  title: Text('show_en_transliteration'.tr),
                  value: c.showEnTransliteration.value,
                  onChanged: c.setShowEnTransliteration,
                ),
                SwitchListTile(
                  title: Text('show_translation'.tr),
                  value: c.showTranslation.value,
                  onChanged: c.setShowTranslation,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Important Amal (More) ----------------

class ImportantAmal {
  final String titleBn;
  final String titleEn;
  final String detailBn;
  final String detailEn;
  final int surah;
  final int startAyah;
  final int? endAyah; // null = whole surah
  const ImportantAmal(
    this.titleBn,
    this.titleEn,
    this.detailBn,
    this.detailEn,
    this.surah,
    this.startAyah,
    this.endAyah,
  );
  String get ref => endAyah == null
      ? '$surah'
      : (endAyah == startAyah
            ? '$surah:$startAyah'
            : '$surah:$startAyah-$endAyah');
}

const importantAmals = <ImportantAmal>[
  ImportantAmal(
    'আয়াতুল কুরসী',
    'Ayatul Kursi',
    'সকাল-সন্ধ্যা ও ঘুমের আগে পড়ুন',
    'Morning, evening & before sleep',
    2,
    255,
    255,
  ),
  ImportantAmal(
    'সূরা হাশরের শেষ ৩ আয়াত',
    'Last 3 ayat of Surah Al-Hashr',
    'সকাল-সন্ধ্যায় পড়ুন',
    'Morning & evening',
    59,
    22,
    24,
  ),
  ImportantAmal(
    'সূরা বাকারার শেষ ২ আয়াত',
    'Last 2 ayat of Surah Al-Baqarah',
    'রাতে পড়ুন (আমানার রাসূল)',
    'At night (Aamanar Rasool)',
    2,
    285,
    286,
  ),
  ImportantAmal(
    'সূরা কাহফের প্রথম ১০ আয়াত',
    'First 10 ayat of Surah Al-Kahf',
    'দাজ্জালের ফিতনা থেকে হিফাজত',
    'Protection from Dajjal',
    18,
    1,
    10,
  ),
  ImportantAmal(
    'সূরা কাহফের শেষ ১০ আয়াত',
    'Last 10 ayat of Surah Al-Kahf',
    'জুম্মার দিনে সূরা কাহফ পড়ুন',
    'Read Surah Al-Kahf on Friday',
    18,
    101,
    110,
  ),
  ImportantAmal(
    'সূরা আল-ফাতিহা',
    'Surah Al-Faatiha',
    'সূরাতুশ শিফা',
    'The Opening, the Cure',
    1,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা ইয়াসীন',
    'Surah Yaseen',
    'কুরআনের হৃদয়',
    'Heart of the Quran',
    36,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আর-রাহমান',
    'Surah Ar-Rahmaan',
    'কুরআনের সৌন্দর্য',
    'The Most Merciful',
    55,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আল-ওয়াকিয়া',
    'Surah Al-Waaqia',
    'রাতে পড়ুন',
    'Read at night',
    56,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আল-মুলক',
    'Surah Al-Mulk',
    'ঘুমের আগে পড়ুন',
    'Before sleep',
    67,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আল-ইখলাস',
    'Surah Al-Ikhlaas',
    'তিন কুলের একটি, সকাল-সন্ধ্যা ৩ বার',
    'One of the 3 Qul, morning & evening',
    112,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আল-ফালাক',
    'Surah Al-Falaq',
    'তিন কুলের একটি, সকাল-সন্ধ্যা ৩ বার',
    'One of the 3 Qul, morning & evening',
    113,
    1,
    null,
  ),
  ImportantAmal(
    'সূরা আন-নাস',
    'Surah An-Naas',
    'তিন কুলের একটি, সকাল-সন্ধ্যা ৩ বার',
    'One of the 3 Qul, morning & evening',
    114,
    1,
    null,
  ),
];

class ImportantAmalView extends StatelessWidget {
  const ImportantAmalView({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('important_amal'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      // Instant list (v18): ayah data parses in the background from the
      // splash; tapping awaits it only if it is not ready yet.
      body: Obx(() {
        final bn = c.bangla.value;
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: importantAmals.length,
          itemBuilder: (context, i) {
            final a = importantAmals[i];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.star, color: gold),
                title: Text(bn ? a.titleBn : a.titleEn),
                subtitle: Text(
                  '${bn ? a.detailBn : a.detailEn} \u2022 '
                  '${bn ? PrayerService.toBanglaDigits(a.ref) : a.ref}',
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => QuranData.openReader(
                  surahMetas[a.surah - 1],
                  ayah: a.startAyah,
                  endAyah: a.endAyah,
                  title: bn ? a.titleBn : a.titleEn,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

// ---------------- Phase 6: Dua ----------------

class DuaView extends StatefulWidget {
  const DuaView({super.key});
  @override
  State<DuaView> createState() => _DuaViewState();
}

class _DuaViewState extends State<DuaView> {
  bool favOnly = false;
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('dua'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final list = duas
            .where((d) => !favOnly || c.favDuas.contains(d.id))
            .toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('all'.tr),
                    selected: !favOnly,
                    onSelected: (_) => setState(() => favOnly = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('favorites'.tr),
                    selected: favOnly,
                    onSelected: (_) => setState(() => favOnly = true),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text('favorites'.tr))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final d = list[i];
                        final fav = c.favDuas.contains(d.id);
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        bn ? d.titleBn : d.titleEn,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        bn ? d.categoryBn : d.categoryEn,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        fav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: fav ? Colors.red : null,
                                      ),
                                      onPressed: () => c.toggleFavDua(d.id),
                                    ),
                                  ],
                                ),
                                Text(
                                  d.arabic,
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    height: 1.9,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  d.transliteration,
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(bn ? d.meaningBn : d.meaningEn),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: copyShareButtons(
                                    '${bn ? d.titleBn : d.titleEn}\n${d.arabic}\n${d.transliteration}\n${bn ? d.meaningBn : d.meaningEn}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}

// ---------------- Phase 7: Hadith ----------------

class HadithView extends StatefulWidget {
  const HadithView({super.key});
  @override
  State<HadithView> createState() => _HadithViewState();
}

class _HadithViewState extends State<HadithView> {
  String query = '';
  bool favOnly = false;
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('hadith'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final q = query.trim().toLowerCase();
        final list = hadiths.where((h) {
          if (favOnly && !c.favHadith.contains(h.id)) return false;
          if (q.isEmpty) return true;
          return h.textBn.contains(query.trim()) ||
              h.textEn.toLowerCase().contains(q) ||
              h.categoryBn.contains(query.trim()) ||
              h.categoryEn.toLowerCase().contains(q) ||
              h.source.contains(query.trim());
        }).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'search'.tr,
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(() => query = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('favorites'.tr),
                    selected: favOnly,
                    onSelected: (v) => setState(() => favOnly = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final h = list[i];
                  final fav = c.favHadith.contains(h.id);
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Chip(
                                label: Text(bn ? h.categoryBn : h.categoryEn),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: Icon(
                                  fav ? Icons.favorite : Icons.favorite_border,
                                  color: fav ? Colors.red : null,
                                ),
                                onPressed: () => c.toggleFavHadith(h.id),
                              ),
                            ],
                          ),
                          Text(
                            bn ? h.textBn : h.textEn,
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '— ${h.source}',
                                  style: const TextStyle(color: gold),
                                ),
                              ),
                              copyShareButtons(
                                '${bn ? h.textBn : h.textEn}\n— ${h.source}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}

// ---------------- Phase 8: Tasbih & Qibla ----------------

const tasbihItems = <(String, String, String)>[
  ('subhanallah', 'সুবহানাল্লাহ', 'SubhanAllah'),
  ('alhamdulillah', 'আলহামদুলিল্লাহ', 'Alhamdulillah'),
  ('allahu_akbar', 'আল্লাহু আকবার', 'Allahu Akbar'),
  ('la_ilaha', 'লা ইলাহা ইল্লাল্লাহ', 'La ilaha illallah'),
  ('astaghfirullah', 'আস্তাগফিরুল্লাহ', 'Astaghfirullah'),
  ('durood', 'দরুদ শরীফ', 'Durood Sharif'),
];

class TasbihView extends StatefulWidget {
  const TasbihView({super.key});
  @override
  State<TasbihView> createState() => _TasbihViewState();
}

class _TasbihViewState extends State<TasbihView> {
  String selected = 'subhanallah';
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('tasbih'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final item = tasbihItems.firstWhere((t) => t.$1 == selected);
        final count = c.tasbihCount(selected);
        final target = c.tasbihTarget.value;
        final inCycle = target == 0 ? count : count % target;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tasbihItems
                  .map(
                    (t) => ChoiceChip(
                      label: Text(bn ? t.$2 : t.$3),
                      selected: selected == t.$1,
                      onSelected: (_) => setState(() => selected = t.$1),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${'target'.tr}: '),
                for (final t in [33, 100, 500])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(
                        bn ? PrayerService.toBanglaDigits('$t') : '$t',
                      ),
                      selected: target == t,
                      onSelected: (_) => c.setTasbihTarget(t),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Center(
              child: GestureDetector(
                onTap: () async {
                  await c.incrementTasbih(selected);
                  final n = c.tasbihCount(selected);
                  if (n % target == 0) {
                    HapticFeedback.heavyImpact();
                  } else {
                    HapticFeedback.selectionClick();
                  }
                },
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [green, Color(0xFF12805C)],
                    ),
                    border: Border.all(color: gold, width: 3),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        bn ? item.$2 : item.$3,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        bn
                            ? PrayerService.toBanglaDigits('$inCycle')
                            : '$inCycle',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${'tap_to_count'.tr}\n${bn ? PrayerService.toBanglaDigits('$count') : count}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: target == 0 ? 0 : inCycle / target,
              color: gold,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final n = c.tasbihCount(selected);
                if (n > 0) {
                  await ajController().logTasbihHistory(
                    bn ? item.$2 : item.$3,
                    n,
                  );
                }
                await c.resetTasbih(selected);
              },
              icon: const Icon(Icons.restart_alt),
              label: Text('reset'.tr),
            ),
            const TasbihExtras(),
          ],
        );
      }),
    );
  }
}

/// Bearing (degrees from North) from a location to the Kaaba.
double qiblaBearing(double lat, double lng) {
  const kaabaLat = 21.4225;
  const kaabaLng = 39.8262;
  final phi1 = lat * math.pi / 180;
  final phi2 = kaabaLat * math.pi / 180;
  final dLambda = (kaabaLng - lng) * math.pi / 180;
  final y = math.sin(dLambda) * math.cos(phi2);
  final x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

class QiblaView extends StatefulWidget {
  const QiblaView({super.key});
  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> {
  double? heading;
  StreamSubscription<MagnetometerEvent>? _sub;
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _sub = magnetometerEventStream().listen((e) {
        // Heading estimate from magnetometer (device flat).
        final h = (math.atan2(-e.x, e.y) * 180 / math.pi + 360) % 360;
        if (mounted && (heading == null || (h - heading!).abs() > 1)) {
          setState(() => heading = h);
        }
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('qibla'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final bearing = qiblaBearing(c.lat, c.lng);
        final rotation = ((bearing - (heading ?? 0)) * math.pi / 180);
        String num(String s) => bn ? PrayerService.toBanglaDigits(s) : s;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              c.locationLabel,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '${'qibla_direction'.tr}: ${num(bearing.toStringAsFixed(1))}° ${'from_north'.tr}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 28),
            Center(
              child: Container(
                width: 270,
                height: 270,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: gold, width: 3),
                  color: green.withValues(alpha: 0.06),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned(
                      top: 10,
                      child: Text(
                        'N',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: rotation,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mosque, size: 44, color: green),
                          Icon(Icons.navigation, size: 90, color: gold),
                          SizedBox(height: 44),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('compass_note'.tr, textAlign: TextAlign.center),
            if (heading != null)
              Text(
                '${num(heading!.toStringAsFixed(0))}°',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
          ],
        );
      }),
    );
  }
}

// ---------------- Calendar: Hijri/Arabic, English, Bangla ----------------

const importantDays = <(int, int, String, String)>[
  (1, 1, 'হিজরি নববর্ষ', 'Hijri New Year'),
  (1, 10, 'আশুরা', 'Ashura'),
  (3, 12, 'ঈদে মিলাদুন্নবী ﷺ', 'Mawlid an-Nabi ﷺ'),
  (7, 27, 'শবে মিরাজ', 'Laylat al-Miraj'),
  (8, 15, 'শবে বরাত', 'Laylat al-Baraat'),
  (9, 1, 'রমজান শুরু', 'Ramadan begins'),
  (9, 27, 'শবে কদর (সম্ভাব্য)', 'Laylat al-Qadr (likely)'),
  (10, 1, 'ঈদুল ফিতর', 'Eid al-Fitr'),
  (12, 9, 'আরাফার দিন', 'Day of Arafah'),
  (12, 10, 'ঈদুল আযহা', 'Eid al-Adha'),
];

/// Bangladesh important days (Gregorian month, day, Bangla, English).
const bdImportantDays = <(int, int, String, String)>[
  (2, 21, 'আন্তর্জাতিক মাতৃভাষা দিবস', 'International Mother Language Day'),
  (3, 26, 'স্বাধীনতা দিবস', 'Independence Day'),
  (4, 14, 'পহেলা বৈশাখ', 'Pohela Boishakh'),
  (12, 16, 'বিজয় দিবস', 'Victory Day'),
];

/// Calendar with three month views: Hijri/Arabic, English (Gregorian)
/// and Bangla. Tapping any day shows that day in all three calendars.
class HijriView extends StatefulWidget {
  const HijriView({super.key});
  @override
  State<HijriView> createState() => _HijriViewState();
}

class _HijriViewState extends State<HijriView> {
  // 0 = Hijri/Arabic, 1 = English, 2 = Bangla.
  int _tab = 0;
  late DateTime _selected;
  late int _hYear, _hMonth;
  late int _gYear, _gMonth;
  late int _bYear, _bMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    final h = HijriCalendar.fromDate(now);
    _hYear = h.hYear;
    _hMonth = h.hMonth;
    _gYear = now.year;
    _gMonth = now.month;
    final b = BanglaCalendar.fromGregorian(now);
    _bYear = b.year;
    _bMonth = b.month;
  }

  void _shiftMonth(int delta) {
    setState(() {
      if (_tab == 0) {
        _hMonth += delta;
        if (_hMonth > 12) {
          _hMonth = 1;
          _hYear++;
        } else if (_hMonth < 1) {
          _hMonth = 12;
          _hYear--;
        }
      } else if (_tab == 1) {
        _gMonth += delta;
        if (_gMonth > 12) {
          _gMonth = 1;
          _gYear++;
        } else if (_gMonth < 1) {
          _gMonth = 12;
          _gYear--;
        }
      } else {
        _bMonth += delta;
        if (_bMonth > 12) {
          _bMonth = 1;
          _bYear++;
        } else if (_bMonth < 1) {
          _bMonth = 12;
          _bYear--;
        }
      }
    });
  }

  /// Gregorian date of the 1st day of the shown month (current tab).
  DateTime _firstGregorian() {
    if (_tab == 0) {
      final approx = HijriCalendar().hijriToGregorian(_hYear, _hMonth, 1);
      return DateTime(approx.year, approx.month, approx.day);
    }
    if (_tab == 1) return DateTime(_gYear, _gMonth, 1);
    return BanglaCalendar.toGregorian(BanglaDate(1, _bMonth, _bYear));
  }

  int _daysInShownMonth(DateTime first) {
    if (_tab == 1) return DateTime(_gYear, _gMonth + 1, 0).day;
    if (_tab == 2) return BanglaCalendar.daysInMonth(_bYear, _bMonth);
    // Hijri: count until the month changes.
    for (var d = 28; d <= 31; d++) {
      if (HijriCalendar.fromDate(first.add(Duration(days: d))).hMonth !=
          _hMonth) {
        return d;
      }
    }
    return 30;
  }

  String _monthTitle(bool bn, String Function(Object) num) {
    if (_tab == 0) {
      final name = bn ? hijriMonthsBn[_hMonth - 1] : hijriMonthsEn[_hMonth - 1];
      return '$name ${num(_hYear)} ${bn ? 'হিজরি' : 'AH'} · '
          '${hijriMonthsAr[_hMonth - 1]} ${toArabicDigits(_hYear)} هـ';
    }
    if (_tab == 1) {
      final name = DateFormat(
        'MMMM',
        bn ? 'bn' : 'en',
      ).format(DateTime(_gYear, _gMonth));
      return '${bn ? PrayerService.toBanglaDigits(name) : name} ${num(_gYear)}';
    }
    final name = bn
        ? BanglaCalendar.monthsBn[_bMonth - 1]
        : BanglaCalendar.monthsEn[_bMonth - 1];
    return '$name ${num(_bYear)} ${bn ? 'বঙ্গাব্দ' : 'BS'}';
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = _firstGregorian();
    final daysInMonth = _daysInShownMonth(first);
    final startWeekday = first.weekday % 7; // Sunday = 0
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('hijri_calendar'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        String num(Object v) => bn ? PrayerService.toBanglaDigits('$v') : '$v';
        final weekdayNames = bn
            ? const ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি']
            : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  icon: const Icon(Icons.nightlight_round, size: 18),
                  label: Text(bn ? 'আরবি/হিজরি' : 'Arabic/Hijri'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: const Icon(Icons.calendar_month, size: 18),
                  label: Text(bn ? 'English' : 'English'),
                ),
                ButtonSegment(
                  value: 2,
                  icon: const Icon(Icons.eco, size: 18),
                  label: Text(bn ? 'বাংলা' : 'Bangla'),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shiftMonth(-1),
                ),
                Flexible(
                  child: Text(
                    _monthTitle(bn, num),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final w in weekdayNames)
                  Expanded(
                    child: Text(
                      w,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onHorizontalDragEnd: (details) {
                final v = details.primaryVelocity ?? 0;
                if (v < -200) _shiftMonth(1);
                if (v > 200) _shiftMonth(-1);
              },
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                ),
                itemCount: startWeekday + daysInMonth,
                itemBuilder: (context, i) {
                  if (i < startWeekday) return const SizedBox();
                  final day = i - startWeekday + 1;
                  final greg = DateTime(
                    first.year,
                    first.month,
                    first.day + day - 1,
                  );
                  final isToday = greg == today;
                  final isSelected = greg == _selected;
                  final h = HijriCalendar.fromDate(greg);
                  final important =
                      importantDays.any(
                        (d) => d.$1 == h.hMonth && d.$2 == h.hDay,
                      ) ||
                      bdImportantDays.any(
                        (d) => d.$1 == greg.month && d.$2 == greg.day,
                      );
                  final secondary = _tab == 1
                      ? BanglaCalendar.fromGregorian(greg).day
                      : greg.day;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _selected = greg),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isToday
                            ? green
                            : important
                            ? gold.withValues(alpha: 0.25)
                            : null,
                        border: isSelected && !isToday
                            ? Border.all(color: green, width: 2)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _tab == 0 ? toArabicDigits(day) : num(day),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isToday ? Colors.white : null,
                              ),
                            ),
                            Text(
                              num(secondary),
                              style: TextStyle(
                                fontSize: 10,
                                color: isToday ? Colors.white70 : Colors.grey,
                              ),
                            ),
                            if (important)
                              Icon(
                                Icons.star,
                                size: 9,
                                color: isToday ? Colors.white : gold,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _selectedDetail(bn, num),
            const SizedBox(height: 20),
            Text(
              'important_days'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final u in _upcoming())
              ListTile(
                leading: const Icon(Icons.star, color: gold),
                title: Text(bn ? u.$2 : u.$3),
                subtitle: Text(_upcomingSubtitle(u.$1, bn, num)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                bn
                    ? 'হিজরি তারিখ চাঁদ দেখার উপর নির্ভর করে একদিন এদিক-ওদিক হতে পারে।'
                    : 'Hijri dates may shift by a day depending on moon sighting.',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
            const Divider(height: 32),
            Text('converter'.tr, style: Theme.of(context).textTheme.titleLarge),
            ListTile(
              leading: const Icon(Icons.calendar_month, color: green),
              title: Text(
                bn
                    ? 'তারিখ বেছে নিন — তিন ক্যালেন্ডারেই দেখুন'
                    : 'Pick a date — see it in all three calendars',
              ),
              trailing: FilledButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selected,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() {
                      _selected = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                      );
                      final h = HijriCalendar.fromDate(picked);
                      _hYear = h.hYear;
                      _hMonth = h.hMonth;
                      _gYear = picked.year;
                      _gMonth = picked.month;
                      final b = BanglaCalendar.fromGregorian(picked);
                      _bYear = b.year;
                      _bMonth = b.month;
                    });
                  }
                },
                child: Text('pick_date'.tr),
              ),
            ),
          ],
        );
      }),
    );
  }

  /// Upcoming important days (Islamic + Bangladesh), soonest first.
  /// Each entry: (Gregorian date, Bangla name, English name).
  List<(DateTime, String, String)> _upcoming() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final list = <(DateTime, String, String)>[];
    final hNow = HijriCalendar.fromDate(today);
    for (final d in importantDays) {
      for (final y in [hNow.hYear, hNow.hYear + 1]) {
        final g = HijriCalendar().hijriToGregorian(y, d.$1, d.$2);
        final date = DateTime(g.year, g.month, g.day);
        if (!date.isBefore(today)) {
          list.add((date, d.$3, d.$4));
          break;
        }
      }
    }
    for (final d in bdImportantDays) {
      var date = DateTime(today.year, d.$1, d.$2);
      if (date.isBefore(today)) date = DateTime(today.year + 1, d.$1, d.$2);
      list.add((date, d.$3, d.$4));
    }
    list.sort((a, b) => a.$1.compareTo(b.$1));
    return list;
  }

  String _upcomingSubtitle(
    DateTime date,
    bool bn,
    String Function(Object) num,
  ) {
    final h = HijriCalendar.fromDate(date);
    final b = BanglaCalendar.fromGregorian(date);
    final greg = DateFormat('d MMM yyyy', 'en').format(date);
    final hijri = bn
        ? '${num(h.hDay)} ${hijriMonthsBn[h.hMonth - 1]} ${num(h.hYear)} হিজরি'
        : '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH';
    final bangla = bn
        ? '${num(b.day)} ${BanglaCalendar.monthsBn[b.month - 1]} ${num(b.year)} বঙ্গাব্দ'
        : '${b.day} ${BanglaCalendar.monthsEn[b.month - 1]} ${b.year} BS';
    return '$greg · $hijri · $bangla';
  }

  /// Full detail of the selected day in Arabic/Hijri, English and Bangla.
  Widget _selectedDetail(bool bn, String Function(Object) num) {
    final d = _selected;
    final h = HijriCalendar.fromDate(d);
    final b = BanglaCalendar.fromGregorian(d);
    final weekdayBn = BanglaCalendar.weekdaysBn[d.weekday - 1];
    final weekdayEn = BanglaCalendar.weekdaysEn[d.weekday - 1];
    final english = DateFormat('d MMMM yyyy', 'en').format(d);
    final arabic =
        '${toArabicDigits(h.hDay)} ${hijriMonthsAr[h.hMonth - 1]} '
        '${toArabicDigits(h.hYear)} هـ';
    final hijriLine = bn
        ? '${num(h.hDay)} ${hijriMonthsBn[h.hMonth - 1]} ${num(h.hYear)} হিজরি'
        : '${h.hDay} ${hijriMonthsEn[h.hMonth - 1]} ${h.hYear} AH';
    final banglaLine = bn
        ? '${num(b.day)} ${BanglaCalendar.monthsBn[b.month - 1]} ${num(b.year)} বঙ্গাব্দ'
        : '${b.day} ${BanglaCalendar.monthsEn[b.month - 1]} ${b.year} BS';
    Widget row(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bn ? '$weekdayBn · $weekdayEn' : '$weekdayEn · $weekdayBn',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),
            for (final e in [
              for (final d in importantDays)
                if (d.$1 == h.hMonth && d.$2 == h.hDay) bn ? d.$3 : d.$4,
              for (final d in bdImportantDays)
                if (d.$1 == _selected.month && d.$2 == _selected.day)
                  bn ? d.$3 : d.$4,
            ])
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: gold, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        e,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 20),
            row(
              Icons.nightlight_round,
              bn ? 'আরবি / হিজরি' : 'Arabic / Hijri',
              '$arabic\n$hijriLine',
            ),
            row(
              Icons.calendar_month,
              bn ? 'English (খ্রিষ্টাব্দ)' : 'English (Gregorian)',
              bn
                  ? '${PrayerService.toBanglaDigits(DateFormat('d MMMM yyyy', 'bn').format(d))} · $english'
                  : english,
            ),
            row(
              Icons.eco,
              bn ? 'বাংলা (বঙ্গাব্দ)' : 'Bangla (Bangabda)',
              banglaLine,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- More menu ----------------

class MoreView extends StatelessWidget {
  const MoreView({super.key});
  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, Widget)>[
      (
        Icons.star,
        'important_amal',
        'important_amal_sub',
        const ImportantAmalView(),
      ),
      (Icons.mosque, 'friday_amal', 'friday_amal_sub', const FridayView()),
      (Icons.volunteer_activism, 'dua', 'dua_sub', const DuaView()),
      (Icons.format_quote, 'hadith', 'hadith_sub', const HadithView()),
      (Icons.fingerprint, 'tasbih', 'tasbih_sub', const TasbihView()),
      (Icons.explore, 'qibla', 'qibla_sub', const QiblaView()),
      (
        Icons.track_changes,
        'amal_tracker',
        'amal_tracker',
        const AmalTrackerView(),
      ),
      (Icons.school, 'learning', 'learning', const LearningView()),
      (
        Icons.card_giftcard,
        'greeting_card',
        'greeting_card',
        const GreetingCardView(),
      ),
      (
        Icons.alarm_add,
        'custom_reminder',
        'custom_reminder',
        const CustomReminderView(),
      ),
      (Icons.person, 'profile', 'profile', const ProfileView()),
    ];
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('more'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: Obx(() {
        Get.find<AppController>().bangla.value;
        Get.find<AppController>().homeScene.value;
        final accent = sceneAccent();
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final (icon, key, subtitleKey, page) = items[i];
            return Card(
              margin: EdgeInsets.zero,
              color: accent.withValues(alpha: 0.16),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.22),
                  child: Icon(icon, color: accent),
                ),
                title: Text(
                  key.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  subtitleKey.tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.to(() => page),
              ),
            );
          },
        );
      }),
    );
  }
}
