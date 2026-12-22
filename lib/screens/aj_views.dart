import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'package:falah/controllers/aj_controller.dart';
import 'package:falah/controllers/app_controller.dart';
import 'package:falah/data/aj_data.dart';
import 'package:falah/data/islamic_data.dart';
import 'package:falah/screens/feature_views.dart'
    show DuaView, FridayView, TasbihView;
import 'package:falah/screens/main_views.dart'
    show SettingsActionButton, SettingsView, gold, green;
import 'package:falah/services/prayer_service.dart';
import 'package:falah/widgets/premium_theme.dart';

/// AjController is registered in main(); this fallback keeps widget
/// tests and pushed screens safe if it was not registered yet.
AjController ajController() => Get.isRegistered<AjController>()
    ? Get.find<AjController>()
    : Get.put(AjController(), permanent: true);

bool get _bn => Get.find<AppController>().bangla.value;
String _num(Object v) => _bn ? PrayerService.toBanglaDigits('$v') : '$v';

Future<void> copyShare(String text, {bool share = false}) async {
  if (share) {
    await SharePlus.instance.share(ShareParams(text: text));
  } else {
    await Clipboard.setData(ClipboardData(text: text));
    Get.snackbar('Falah', 'copied'.tr, snackPosition: SnackPosition.BOTTOM);
  }
}

Widget copyShareButtons(String text) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      icon: const Icon(Icons.copy, size: 20),
      tooltip: 'copy'.tr,
      onPressed: () => copyShare(text),
    ),
    IconButton(
      icon: const Icon(Icons.share, size: 20),
      tooltip: 'share'.tr,
      onPressed: () => copyShare(text, share: true),
    ),
  ],
);

PremiumAppBar _bar(String titleKey) => PremiumAppBar(
  title: Obx(() {
    Get.find<AppController>().bangla.value;
    return Text(titleKey.tr, overflow: TextOverflow.ellipsis);
  }),
  actions: const [SettingsActionButton()],
);

// ---------------- Onboarding ----------------
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});
  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ajController().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <(IconData, String, String)>[
      (Icons.mosque, 'onboard1_title', 'onboard1_body'),
      (Icons.menu_book, 'onboard2_title', 'onboard2_body'),
      (Icons.favorite, 'onboard3_title', 'onboard3_body'),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF073B32), Color(0xFF0E6655)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    'skip'.tr,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final (icon, title, body) = pages[i];
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 56,
                            backgroundColor: gold.withValues(alpha: 0.2),
                            child: Icon(icon, size: 56, color: gold),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            title.tr,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            body.tr,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? gold : Colors.white38,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: const Color(0xFF073B32),
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () {
                    if (_index < pages.length - 1) {
                      _page.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _finish();
                    }
                  },
                  child: Text(
                    _index < pages.length - 1 ? 'next'.tr : 'get_started'.tr,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Home extras ----------------
class HomeExtras extends StatelessWidget {
  const HomeExtras({super.key});
  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    final app = Get.find<AppController>();
    return Obx(() {
      final bn = app.bangla.value;
      final now = DateTime.now();
      final countdown = AjController.fridayCountdown(now);
      final hadith = hadiths[now.day % hadiths.length];
      final name = aj.profileName.value.trim();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${AjController.greetingKey(now).tr}'
            '${name.isEmpty ? '' : ', $name'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.black.withValues(alpha: 0.42),
            child: ListTile(
              leading: const Icon(Icons.mosque, color: gold),
              title: Text(
                'friday_countdown'.tr,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                now.weekday == DateTime.friday
                    ? 'jummah_mubarak'.tr
                    : '${_num(countdown.inDays)} ${'days'.tr} '
                          '${_num(countdown.inHours % 24)} ${'hours'.tr} '
                          '${_num(countdown.inMinutes % 60)} ${'minutes'.tr}',
                style: const TextStyle(color: gold),
              ),
              trailing: const Icon(Icons.chevron_right, color: Colors.white70),
              onTap: () => Get.to(() => const FridayView()),
            ),
          ),
          Card(
            color: Colors.black.withValues(alpha: 0.42),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'daily_hadith'.tr,
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    bn ? hadith.textBn : hadith.textEn,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hadith.source,
                    style: const TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _quick(
                Icons.track_changes,
                'amal_tracker',
                const AmalTrackerView(),
              ),
              _quick(Icons.school, 'learning', const LearningView()),
              _quick(
                Icons.card_giftcard,
                'greeting_card',
                const GreetingCardView(),
              ),
              _quick(Icons.volunteer_activism, 'dua', const DuaView()),
              _quick(Icons.fingerprint, 'tasbih', const TasbihView()),
            ],
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }

  Widget _quick(IconData icon, String key, Widget page) => ActionChip(
    avatar: Icon(icon, size: 18, color: gold),
    label: Text(key.tr),
    onPressed: () => Get.to(() => page),
  );
}

// ---------------- Friday sunnah + durood ----------------
class FridayExtras extends StatelessWidget {
  const FridayExtras({super.key});
  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    return Obx(() {
      final bn = _bn;
      final done = fridaySunnah.where((i) => aj.isSunnahDone(i.id)).length;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Text(
            '${'friday_sunnah'.tr} (${_num(done)}/${_num(fridaySunnah.length)})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          for (final item in fridaySunnah)
            Card(
              child: CheckboxListTile(
                value: aj.isSunnahDone(item.id),
                onChanged: (v) => aj.toggleSunnah(item.id, v ?? false),
                title: Text(bn ? item.titleBn : item.titleEn),
                subtitle: Text(bn ? item.detailBn : item.detailEn),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            'durood_collection'.tr,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '${'durood_today'.tr}: ${_num(aj.duroodToday)} · '
                    '${'total'.tr}: ${_num(aj.duroodTotal)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => aj.addDurood(),
                    icon: const Icon(Icons.add),
                    label: Text('count_durood'.tr),
                  ),
                ],
              ),
            ),
          ),
          for (final d in duroodCollection)
            Card(
              child: ListTile(
                title: Text(bn ? d.titleBn : d.titleEn),
                subtitle: Text(bn ? d.detailBn : d.detailEn),
                trailing: copyShareButtons(
                  '${bn ? d.titleBn : d.titleEn}\n${d.detailBn}\n${d.detailEn}',
                ),
              ),
            ),
        ],
      );
    });
  }
}

// ---------------- Amal tracker ----------------
class AmalTrackerView extends StatefulWidget {
  const AmalTrackerView({super.key});
  @override
  State<AmalTrackerView> createState() => _AmalTrackerViewState();
}

class _AmalTrackerViewState extends State<AmalTrackerView> {
  late final TextEditingController _journal;

  @override
  void initState() {
    super.initState();
    final aj = ajController();
    _journal = TextEditingController(
      text: aj.journal[AjController.dateKey(DateTime.now())] ?? '',
    );
  }

  @override
  void dispose() {
    _journal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    final app = Get.find<AppController>();
    return ThemedScaffold(
      appBar: _bar('amal_tracker'),
      body: Obx(() {
        final bn = app.bangla.value;
        final now = DateTime.now();
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final week = aj.statsForRange(weekStart, now, app.prayedCount);
        final month = aj.statsForRange(
          DateTime(now.year, now.month, 1),
          now,
          app.prayedCount,
        );
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'today'.tr}: ${'prayer'.tr} ${_num(app.prayedCount(now))}/5 · '
                      '${'durood'.tr} ${_num(aj.duroodToday)} · '
                      '${'quran'.tr} ${_num(aj.quranAyahsToday)} ${'ayahs'.tr}',
                    ),
                    const SizedBox(height: 12),
                    _statBar('weekly_progress'.tr, week),
                    const SizedBox(height: 8),
                    _statBar('monthly_stats'.tr, month),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'quran_reading'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Row(
              children: [
                IconButton(
                  onPressed: () => aj.addQuranAyahs(-1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${_num(aj.quranAyahsToday)} ${'ayahs'.tr}'),
                IconButton(
                  onPressed: () => aj.addQuranAyahs(1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                TextButton(
                  onPressed: () => aj.addQuranAyahs(10),
                  child: Text('+${_num(10)}'),
                ),
              ],
            ),
            if (app.lastSurah.value == 18)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'kahf_progress'.tr}: ${_num(app.lastAyah.value)}/${_num(110)}',
                    ),
                    LinearProgressIndicator(
                      value: (app.lastAyah.value / 110).clamp(0, 1),
                      color: gold,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'good_deeds'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final deed in goodDeeds)
              Card(
                child: CheckboxListTile(
                  value: aj.isGoodDeedDone(deed.id),
                  onChanged: (v) => aj.toggleGoodDeed(deed.id, v ?? false),
                  title: Text(bn ? deed.titleBn : deed.titleEn),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'friday_journal'.tr,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextField(
              controller: _journal,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'journal_hint'.tr,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () async {
                await aj.saveJournal(_journal.text);
                Get.snackbar('Falah', 'saved'.tr);
              },
              child: Text('save'.tr),
            ),
          ],
        );
      }),
    );
  }

  Widget _statBar(
    String label,
    ({int prayer, int durood, int quran, int deeds}) s,
  ) {
    final total = s.prayer + s.deeds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label — ${'prayer'.tr} ${_num(s.prayer)}, ${'durood'.tr} '
          '${_num(s.durood)}, ${'quran'.tr} ${_num(s.quran)}, '
          '${'good_deeds'.tr} ${_num(s.deeds)}',
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: (total / 50).clamp(0, 1),
          color: green,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}

// ---------------- Learning + quiz ----------------
class LearningView extends StatefulWidget {
  const LearningView({super.key});
  @override
  State<LearningView> createState() => _LearningViewState();
}

class _LearningViewState extends State<LearningView> {
  String? _category;
  bool _savedOnly = false;

  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    return ThemedScaffold(
      appBar: _bar('learning'),
      body: Obx(() {
        final bn = _bn;
        final categories = <String>{
          for (final a in articles) bn ? a.categoryBn : a.categoryEn,
        }.toList();
        final list = articles.where((a) {
          if (_savedOnly && !aj.savedArticles.contains(a.id)) return false;
          if (_category != null &&
              (bn ? a.categoryBn : a.categoryEn) != _category) {
            return false;
          }
          return true;
        }).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.quiz, color: gold),
                title: Text('islamic_quiz'.tr),
                subtitle: Text(
                  '${'best_score'.tr}: ${_num(aj.quizBest.value)}/${_num(quizQuestions.length)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Get.to(() => const QuizView()),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: Text('all'.tr),
                  selected: _category == null && !_savedOnly,
                  onSelected: (_) => setState(() {
                    _category = null;
                    _savedOnly = false;
                  }),
                ),
                FilterChip(
                  label: Text('saved'.tr),
                  selected: _savedOnly,
                  onSelected: (v) => setState(() => _savedOnly = v),
                ),
                for (final c in categories)
                  FilterChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (list.isEmpty) Center(child: Text('no_saved'.tr)),
            for (final a in list)
              Card(
                child: ListTile(
                  title: Text(bn ? a.titleBn : a.titleEn),
                  subtitle: Text(bn ? a.categoryBn : a.categoryEn),
                  trailing: IconButton(
                    icon: Icon(
                      aj.savedArticles.contains(a.id)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: gold,
                    ),
                    onPressed: () => aj.toggleSavedArticle(a.id),
                  ),
                  onTap: () => Get.to(() => ArticleView(article: a)),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class ArticleView extends StatelessWidget {
  final Article article;
  const ArticleView({super.key, required this.article});
  @override
  Widget build(BuildContext context) {
    final bn = _bn;
    final text =
        '${bn ? article.titleBn : article.titleEn}\n\n'
        '${bn ? article.bodyBn : article.bodyEn}\n\n${article.source}';
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Text(
          bn ? article.titleBn : article.titleEn,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [copyShareButtons(text), const SettingsActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            bn ? article.bodyBn : article.bodyEn,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            '${'source'.tr}: ${article.source}',
            style: const TextStyle(color: gold, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class QuizView extends StatefulWidget {
  const QuizView({super.key});
  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _i = 0;
  int _score = 0;
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final bn = _bn;
    if (_i >= quizQuestions.length) {
      return ThemedScaffold(
        appBar: _bar('islamic_quiz'),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.emoji_events, size: 64, color: gold),
              const SizedBox(height: 12),
              Text(
                '${'your_score'.tr}: ${_num(_score)}/${_num(quizQuestions.length)}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() {
                  _i = 0;
                  _score = 0;
                  _picked = null;
                }),
                child: Text('play_again'.tr),
              ),
            ],
          ),
        ),
      );
    }
    final q = quizQuestions[_i];
    final options = bn ? q.optionsBn : q.optionsEn;
    return ThemedScaffold(
      appBar: _bar('islamic_quiz'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${_num(_i + 1)}/${_num(quizQuestions.length)}'),
          LinearProgressIndicator(value: (_i + 1) / quizQuestions.length),
          const SizedBox(height: 16),
          Text(
            bn ? q.qBn : q.qEn,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          for (var o = 0; o < options.length; o++)
            Card(
              color: _picked == null
                  ? null
                  : o == q.answer
                  ? Colors.green.withValues(alpha: 0.25)
                  : o == _picked
                  ? Colors.red.withValues(alpha: 0.25)
                  : null,
              child: ListTile(
                title: Text(options[o]),
                onTap: _picked != null
                    ? null
                    : () => setState(() {
                        _picked = o;
                        if (o == q.answer) _score++;
                      }),
              ),
            ),
          if (_picked != null) ...[
            const SizedBox(height: 12),
            Text(bn ? q.explainBn : q.explainEn),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                if (_i == quizQuestions.length - 1) {
                  await ajController().saveQuizScore(_score);
                }
                setState(() {
                  _i++;
                  _picked = null;
                });
              },
              child: Text('next'.tr),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- Custom reminders ----------------
class CustomReminderView extends StatelessWidget {
  const CustomReminderView({super.key});
  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    return ThemedScaffold(
      appBar: _bar('custom_reminder'),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (aj.customReminders.isEmpty) {
          return Center(child: Text('no_reminder'.tr));
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final r in aj.customReminders)
              Card(
                child: ListTile(
                  title: Text('${r['title']}'),
                  subtitle: Text(_reminderSubtitle(r)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: r['enabled'] != false,
                        onChanged: (v) async {
                          await aj.saveReminder({...r, 'enabled': v});
                          await Get.find<AppController>()
                              .rescheduleNotifications();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await aj.deleteReminder(r['id']);
                          await Get.find<AppController>()
                              .rescheduleNotifications();
                        },
                      ),
                    ],
                  ),
                  onTap: () => _edit(context, r),
                ),
              ),
          ],
        );
      }),
    );
  }

  String _reminderSubtitle(Map<String, dynamic> r) {
    final minutes = (r['minutes'] as num?)?.toInt() ?? 0;
    final t = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    final days = ((r['days'] as List?) ?? const [])
        .map((e) => (e as num).toInt())
        .toList();
    final dayNames = _bn
        ? ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayText = days.isEmpty
        ? 'every_day'.tr
        : days.map((d) => dayNames[d - 1]).join(', ');
    return '${_num(t.format(Get.context!))} · $dayText';
  }

  Future<void> _edit(
    BuildContext context,
    Map<String, dynamic>? existing,
  ) async {
    final title = TextEditingController(text: '${existing?['title'] ?? ''}');
    var minutes = (existing?['minutes'] as num?)?.toInt() ?? 7 * 60;
    var days = <int>{
      ...((existing?['days'] as List?) ?? const []).map(
        (e) => (e as num).toInt(),
      ),
    };
    final dayNames = _bn
        ? ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('custom_reminder'.tr),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: InputDecoration(labelText: 'reminder_title'.tr),
                ),
                ListTile(
                  title: Text('time'.tr),
                  subtitle: Text(
                    TimeOfDay(
                      hour: minutes ~/ 60,
                      minute: minutes % 60,
                    ).format(context),
                  ),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: minutes ~/ 60,
                        minute: minutes % 60,
                      ),
                    );
                    if (picked != null) {
                      setState(
                        () => minutes = picked.hour * 60 + picked.minute,
                      );
                    }
                  },
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var d = 1; d <= 7; d++)
                      FilterChip(
                        label: Text(dayNames[d - 1]),
                        selected: days.contains(d),
                        onSelected: (v) =>
                            setState(() => v ? days.add(d) : days.remove(d)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('cancel'.tr),
            ),
            FilledButton(
              onPressed: () async {
                if (title.text.trim().isEmpty) return;
                await ajController().saveReminder({
                  'id':
                      existing?['id'] ??
                      DateTime.now().millisecondsSinceEpoch % 90000,
                  'title': title.text.trim(),
                  'minutes': minutes,
                  'days': days.toList()..sort(),
                  'enabled': existing?['enabled'] != false,
                });
                await Get.find<AppController>().rescheduleNotifications();
                if (context.mounted) Navigator.pop(context);
              },
              child: Text('save'.tr),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Greeting card maker ----------------
class GreetingCardView extends StatefulWidget {
  const GreetingCardView({super.key});
  @override
  State<GreetingCardView> createState() => _GreetingCardViewState();
}

class _GreetingCardViewState extends State<GreetingCardView> {
  final _boundary = GlobalKey();
  final _text = TextEditingController(text: 'জুম্মা মোবারক');
  final _name = TextEditingController();
  int _template = 0;

  static const _templates = <(Color, Color, IconData)>[
    (Color(0xFF073B32), Color(0xFF0E6655), Icons.mosque),
    (Color(0xFF101B18), Color(0xFF073B32), Icons.nightlight_round),
    (Color(0xFF0E6655), Color(0xFFD6AD60), Icons.wb_sunny),
    (Color(0xFF1B2A4A), Color(0xFF0E6655), Icons.star),
  ];

  @override
  void initState() {
    super.initState();
    _name.text = ajController().profileName.value;
  }

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<Uint8List?> _capture() async {
    final boundary =
        _boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _save() async {
    final bytes = await _capture();
    if (bytes == null) return;
    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: 'falah-card.png',
              mimeType: 'image/png',
            ),
          ],
        ),
      );
      return;
    }
    try {
      await Gal.putImageBytes(bytes, name: 'falah-jummah-card');
      Get.snackbar('Falah', 'saved_gallery'.tr);
    } catch (_) {
      Get.snackbar('Falah', 'save_failed'.tr);
    }
  }

  Future<void> _share() async {
    final bytes = await _capture();
    if (bytes == null) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, name: 'falah-card.png', mimeType: 'image/png'),
        ],
        text: _text.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (c1, c2, icon) = _templates[_template];
    return ThemedScaffold(
      appBar: _bar('greeting_card'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RepaintBoundary(
            key: _boundary,
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c1, c2],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: gold, width: 2),
                ),
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 72, color: gold),
                    const SizedBox(height: 18),
                    Text(
                      _text.text,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'প্রতি শুক্রবার হোক আত্মশুদ্ধি ও বরকতের নতুন শুরু।',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    if (_name.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        '— ${_name.text.trim()}',
                        style: const TextStyle(color: gold, fontSize: 17),
                      ),
                    ],
                    const SizedBox(height: 8),
                    const Text(
                      'Falah — Islamic Life',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _templates.length; i++)
                ChoiceChip(
                  label: Text('${'template'.tr} ${_num(i + 1)}'),
                  selected: _template == i,
                  onSelected: (_) => setState(() => _template = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            decoration: InputDecoration(
              labelText: 'card_text'.tr,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: 'your_name'.tr,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.download),
                  label: Text('save_image'.tr),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.share),
                  label: Text('share'.tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------- Profile ----------------
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});
  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final TextEditingController _name;
  late final TextEditingController _info;
  String? _imageB64;

  @override
  void initState() {
    super.initState();
    final aj = ajController();
    _name = TextEditingController(text: aj.profileName.value);
    _info = TextEditingController(text: aj.profileInfo.value);
    _imageB64 = aj.profileImageB64.value;
  }

  @override
  void dispose() {
    _name.dispose();
    _info.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _imageB64 = AjController.encodeImage(bytes));
  }

  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    final app = Get.find<AppController>();
    return ThemedScaffold(
      appBar: _bar('profile'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: green.withValues(alpha: 0.2),
                  backgroundImage: (_imageB64 != null && _imageB64!.isNotEmpty)
                      ? MemoryImage(base64Decode(_imageB64!))
                      : null,
                  child: (_imageB64 == null || _imageB64!.isEmpty)
                      ? const Icon(Icons.person, size: 52, color: gold)
                      : null,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    onPressed: _pick,
                    icon: const Icon(Icons.camera_alt, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: 'your_name'.tr,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _info,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'profile_info'.tr,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              await aj.saveProfile(
                name: _name.text.trim(),
                info: _info.text.trim(),
                imageB64: _imageB64 ?? '',
              );
              Get.snackbar('Falah', 'saved'.tr);
            },
            child: Text('save'.tr),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text('language'.tr),
                  trailing: Text(app.bangla.value ? 'বাংলা' : 'English'),
                  onTap: () => Get.to(() => const SettingsView()),
                ),
                ListTile(
                  leading: const Icon(Icons.palette),
                  title: Text('home_scene'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => const SettingsView()),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: Text('notifications'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => const SettingsView()),
                ),
                ListTile(
                  leading: const Icon(Icons.replay),
                  title: Text('replay_onboarding'.tr),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await aj.replayOnboarding();
                    Get.back();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Tasbih extras ----------------
class TasbihExtras extends StatelessWidget {
  const TasbihExtras({super.key});
  @override
  Widget build(BuildContext context) {
    final aj = ajController();
    final app = Get.find<AppController>();
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'custom_tasbih'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () async {
                  final controller = TextEditingController();
                  final name = await showDialog<String>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('custom_tasbih'.tr),
                      content: TextField(controller: controller),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('cancel'.tr),
                        ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.pop(context, controller.text),
                          child: Text('save'.tr),
                        ),
                      ],
                    ),
                  );
                  if (name != null) await aj.addCustomTasbih(name);
                },
              ),
            ],
          ),
          for (final name in aj.customTasbih)
            Card(
              child: ListTile(
                title: Text(name),
                subtitle: Text(
                  '${'count'.tr}: ${_num(app.tasbihCount('custom_$name'))}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: gold),
                      onPressed: () async {
                        await app.incrementTasbih('custom_$name');
                        if (app.tasbihCount('custom_$name') >=
                            app.tasbihTarget.value) {
                          await aj.logTasbihHistory(
                            name,
                            app.tasbihCount('custom_$name'),
                          );
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => aj.removeCustomTasbih(name),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'tasbih_history'.tr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (aj.tasbihHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('no_history'.tr),
            ),
          for (final h in aj.tasbihHistory.take(20))
            Card(
              child: ListTile(
                leading: const Icon(Icons.history, color: gold),
                title: Text(h.split('|').length > 1 ? h.split('|')[1] : h),
                subtitle: Text(h.split('|').first),
                trailing: Text(
                  _num(h.split('|').length > 2 ? h.split('|')[2] : ''),
                ),
              ),
            ),
        ],
      );
    });
  }
}

