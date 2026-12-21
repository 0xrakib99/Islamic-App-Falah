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
import 'package:falah/services/prayer_service.dart';
import 'package:falah/widgets/premium_theme.dart';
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

class QuranData {
  static List<Surah>? _cache;
  static Future<List<Surah>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/quran.json');
    final list = jsonDecode(raw) as List;
    // Bangla pronunciation lives in its own asset (6236 strings, ayah
    // order) so neither file is too large to push/update on its own.
    final bnRaw = await rootBundle.loadString(
      'assets/quran_bn_pronunciation.json',
    );
    final bnPron = (jsonDecode(bnRaw) as List).cast<String>();
    var index = 0;
    _cache = list.map((e) {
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
    return _cache!;
  }
}

class QuranView extends StatefulWidget {
  const QuranView({super.key});
  @override
  State<QuranView> createState() => _QuranViewState();
}

class _QuranViewState extends State<QuranView> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    // Quran: no animated theme, plain dark background, white text.
    return ThemedScaffold(
      plain: true,
      appBar: PremiumAppBar(
        plain: true,
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('quran'.tr);
        }),
        actions: const [SettingsActionButton(plain: true)],
      ),
      body: FutureBuilder<List<Surah>>(
        future: QuranData.load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.white70,
                    ),
                    const SizedBox(height: 12),
                    Text('quran_load_error'.tr, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => setState(() {
                        QuranData._cache = null;
                      }),
                      child: Text('retry'.tr),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snap.data!;
          final q = query.trim().toLowerCase();
          String norm(String v) =>
              v.toLowerCase().replaceAll(RegExp(r"[-'\s]"), '');
          final filtered = surahs
              .where(
                (s) =>
                    q.isEmpty ||
                    s.nameEn.toLowerCase().contains(q) ||
                    norm(s.nameEn).contains(norm(q)) ||
                    s.nameBn.contains(query.trim()) ||
                    norm(s.nameBn).contains(norm(query.trim())) ||
                    s.number.toString() == q ||
                    s.nameAr.contains(query.trim()),
              )
              .toList();
          return Obx(() {
            final bn = c.bangla.value;
            final last =
                surahs[(c.lastSurah.value - 1).clamp(0, surahs.length - 1)];
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'search_surah'.tr,
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.bookmark, color: Colors.white),
                  title: Text(
                    '${'last_read'.tr}: সূরা ${last.nameBn} (${last.nameEn}) '
                    '(${bn ? PrayerService.toBanglaDigits('${c.lastSurah.value}:${c.lastAyah.value}') : '${c.lastSurah.value}:${c.lastAyah.value}'})',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Get.to(() => SurahReader(surah: last)),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final s = filtered[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          child: Text(
                            bn
                                ? PrayerService.toBanglaDigits('${s.number}')
                                : '${s.number}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          bn
                              ? 'সূরা ${s.nameBn} (${s.nameEn})'
                              : '${s.nameEn} (সূরা ${s.nameBn})',
                        ),
                        subtitle: Text(
                          '${s.meaning} • ${s.revelation == 'Meccan' ? 'meccan'.tr : 'medinan'.tr} • '
                          '${bn ? PrayerService.toBanglaDigits('${s.ayahs.length}') : s.ayahs.length} ${'ayahs'.tr}',
                        ),
                        trailing: Text(
                          s.nameAr,
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        onTap: () => Get.to(() => SurahReader(surah: s)),
                      );
                    },
                  ),
                ),
              ],
            );
          });
        },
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

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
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
    return ThemedScaffold(
      plain: true,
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
      body: Obx(() {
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
                    style: const TextStyle(fontSize: 30, color: Colors.white),
                  ),
                  Text(
                    'সূরা ${s.nameBn} (${s.nameEn})'
                    '${ranged ? ' • ${s.number}:$start${end == start ? '' : '-$end'}' : ''}',
                    style: const TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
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
            final highlighted = widget.ayah == ayahNo;
            return Card(
              color: highlighted ? Colors.white.withValues(alpha: 0.10) : null,
              child: InkWell(
                onTap: () => c.saveLastRead(s.number, ayahNo),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          child: Text(
                            '$ayahNo',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
                        Text(a[1], style: TextStyle(fontSize: fontSize * 0.62)),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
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
      body: FutureBuilder<List<Surah>>(
        future: QuranData.load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('quran_load_error'.tr));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final surahs = snap.data!;
          return Obx(() {
            final bn = c.bangla.value;
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: importantAmals.length,
              itemBuilder: (context, i) {
                final a = importantAmals[i];
                final surah = surahs[a.surah - 1];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.star, color: gold),
                    title: Text(bn ? a.titleBn : a.titleEn),
                    subtitle: Text(
                      '${bn ? a.detailBn : a.detailEn} • '
                      '${bn ? PrayerService.toBanglaDigits(a.ref) : a.ref}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => Get.to(
                      () => SurahReader(
                        surah: surah,
                        ayah: a.startAyah,
                        endAyah: a.endAyah ?? surah.ayahs.length,
                        title: bn ? a.titleBn : a.titleEn,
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
                          Text(
                            '— ${h.source}',
                            style: const TextStyle(color: gold),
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
              onPressed: () => c.resetTasbih(selected),
              icon: const Icon(Icons.restart_alt),
              label: Text('reset'.tr),
            ),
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
              '📍 ${c.locationLabel}',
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

// ---------------- Phase 9: Hijri Calendar ----------------

const hijriMonthsBn = [
  'মুহররম',
  'সফর',
  'রবিউল আউয়াল',
  'রবিউস সানি',
  'জমাদিউল আউয়াল',
  'জমাদিউস সানি',
  'রজব',
  'শাবান',
  'রমজান',
  'শাওয়াল',
  'জিলকদ',
  'জিলহজ',
];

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

class HijriView extends StatefulWidget {
  const HijriView({super.key});
  @override
  State<HijriView> createState() => _HijriViewState();
}

class _HijriViewState extends State<HijriView> {
  late HijriCalendar _shown;
  DateTime _convertDate = DateTime.now();
  @override
  void initState() {
    super.initState();
    _shown = HijriCalendar.fromDate(DateTime.now());
  }

  void _shiftMonth(int delta) {
    var y = _shown.hYear;
    var m = _shown.hMonth + delta;
    if (m > 12) {
      m = 1;
      y++;
    } else if (m < 1) {
      m = 12;
      y--;
    }
    setState(() {
      _shown = HijriCalendar()
        ..hYear = y
        ..hMonth = m
        ..hDay = 1;
    });
  }

  /// Gregorian date of the 1st of the shown Hijri month (scan conversion).
  DateTime _firstGregorian() {
    final approx = HijriCalendar().hijriToGregorian(
      _shown.hYear,
      _shown.hMonth,
      1,
    );
    return DateTime(approx.year, approx.month, approx.day);
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final todayH = HijriCalendar.fromDate(DateTime.now());
    final first = _firstGregorian();
    // Days in this Hijri month: count until month changes.
    var daysInMonth = 29;
    for (var d = 28; d <= 31; d++) {
      final h = HijriCalendar.fromDate(first.add(Duration(days: d)));
      if (h.hMonth != _shown.hMonth) {
        daysInMonth = d;
        break;
      }
    }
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
        final monthName = bn
            ? hijriMonthsBn[_shown.hMonth - 1]
            : _shown.getLongMonthName();
        final conv = HijriCalendar.fromDate(_convertDate);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shiftMonth(-1),
                ),
                Text(
                  '$monthName ${num(_shown.hYear)} ${bn ? 'হিজরি' : 'AH'}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemCount: startWeekday + daysInMonth,
              itemBuilder: (context, i) {
                if (i < startWeekday) return const SizedBox();
                final day = i - startWeekday + 1;
                final greg = first.add(Duration(days: day - 1));
                final isToday =
                    todayH.hYear == _shown.hYear &&
                    todayH.hMonth == _shown.hMonth &&
                    todayH.hDay == day;
                final important = importantDays.any(
                  (d) => d.$1 == _shown.hMonth && d.$2 == day,
                );
                return Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isToday
                        ? green
                        : important
                        ? gold.withValues(alpha: 0.25)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        num(day),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isToday ? Colors.white : null,
                        ),
                      ),
                      Text(
                        num(greg.day),
                        style: TextStyle(
                          fontSize: 10,
                          color: isToday ? Colors.white70 : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              'important_days'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final d in importantDays)
              ListTile(
                leading: const Icon(Icons.star, color: gold),
                title: Text(bn ? d.$3 : d.$4),
                subtitle: Text(
                  '${num(d.$2)} ${bn ? hijriMonthsBn[d.$1 - 1] : ''}',
                ),
              ),
            const Divider(height: 32),
            Text('converter'.tr, style: Theme.of(context).textTheme.titleLarge),
            ListTile(
              leading: const Icon(Icons.calendar_month, color: green),
              title: Text(
                DateFormat(
                  'EEEE, d MMMM yyyy',
                  bn ? 'bn' : 'en',
                ).format(_convertDate),
              ),
              subtitle: Text(
                '${num(conv.hDay)} ${bn ? hijriMonthsBn[conv.hMonth - 1] : conv.getLongMonthName()} ${num(conv.hYear)} ${bn ? 'হিজরি' : 'AH'}',
              ),
              trailing: FilledButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _convertDate,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _convertDate = picked);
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
        Icons.calendar_month,
        'hijri_calendar',
        'hijri_calendar_sub',
        const HijriView(),
      ),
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
