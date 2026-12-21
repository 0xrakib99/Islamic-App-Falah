import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/data/bd_locations.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/widgets/home_scenes.dart';
import 'package:falah/widgets/premium_theme.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/services/prayer_service.dart';

const green = Color(0xFF0B5D3B);
const gold = Color(0xFFC9A227);

String waqtName(Waqt w) => w.name.tr;

String fmtTime(DateTime t, bool bangla) {
  final s = DateFormat('h:mm a').format(t);
  return bangla ? PrayerService.toBanglaDigits(s) : s;
}

/// Theme palette for AppBar actions: opens the 15-theme picker.
class ThemeActionButton extends StatelessWidget {
  const ThemeActionButton({super.key, this.plain = false});
  final bool plain;
  @override
  Widget build(BuildContext context) {
    return PremiumThemeButton(
      plain: plain,
      onPressed: () => Get.to(() => const HomeScenePickerView()),
    );
  }
}

/// AppBar actions: theme palette beside the settings gear (v16).
/// Settings opens as a pushed screen (not a bottom-navigation tab;
/// back returns here).
class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({super.key, this.plain = false});
  final bool plain;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThemeActionButton(plain: plain),
        PremiumSettingsButton(
          plain: plain,
          onPressed: () => Get.to(() => const SettingsView()),
        ),
      ],
    );
  }
}

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppController>();
    const pages = [HomeView(), PrayerView(), QuranView(), MoreView()];
    return Scaffold(
      body: Obx(() => pages[app.shellIndex.value]),
      bottomNavigationBar: Obx(() {
        // Rebuild labels + colours when language or theme scene changes:
        // navigation buttons take the selected theme's colour.
        app.bangla.value;
        final scene =
            homeScenes[app.homeScene.value.clamp(0, homeScenes.length - 1)];
        final accent = scene.accent;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scene.colors.first.withValues(alpha: 0.94),
                scene.colors[1].withValues(alpha: 0.94),
              ],
            ),
            border: Border(
              top: BorderSide(
                color: accent.withValues(alpha: 0.85),
                width: 1.4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith(
                (states) => TextStyle(
                  color: states.contains(WidgetState.selected)
                      ? accent
                      : Colors.white70,
                  fontWeight: states.contains(WidgetState.selected)
                      ? FontWeight.w800
                      : FontWeight.w500,
                  fontSize: 12.5,
                ),
              ),
              iconTheme: WidgetStateProperty.resolveWith(
                (states) => IconThemeData(
                  color: states.contains(WidgetState.selected)
                      ? accent
                      : Colors.white70,
                  size: states.contains(WidgetState.selected) ? 27 : 24,
                ),
              ),
            ),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: accent.withValues(alpha: 0.28),
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: accent.withValues(alpha: 0.8)),
              ),
              selectedIndex: app.shellIndex.value,
              onDestinationSelected: (i) => app.shellIndex.value = i,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home),
                  label: 'home'.tr,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.mosque),
                  label: 'prayer'.tr,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book),
                  label: 'quran'.tr,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.grid_view),
                  label: 'more'.tr,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// Today's prayer list, reactive via [HomeController] observables.
class PrayerList extends GetView<HomeController> {
  const PrayerList({super.key, this.glass = false});

  /// On Home the list sits directly on the animated scene (no overlay),
  /// so cards become dark glass with white text to stay readable while
  /// the 15 background themes stay vivid and clear.
  final bool glass;
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final now = controller.now.value;
      final today = controller.todayPrayers.value;
      final next = controller.nextPrayer.value;
      if (today == null || next == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Column(
        children: Waqt.values.map((w) {
          final t = today.times[w]!;
          final passed = t.isBefore(now);
          final isNext =
              w == next.waqt &&
              next.time.day == now.day &&
              next.time.month == now.month;
          final dim = passed && !isNext;
          return Card(
            color: glass
                ? Colors.black.withValues(alpha: isNext ? 0.5 : 0.38)
                : (isNext ? green.withValues(alpha: 0.12) : null),
            elevation: glass ? 0 : null,
            shape: glass
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: isNext
                          ? gold
                          : Colors.white.withValues(alpha: 0.22),
                      width: isNext ? 1.4 : 1,
                    ),
                  )
                : null,
            child: ListTile(
              leading: Icon(
                w == Waqt.sunrise ? Icons.wb_sunny : Icons.mosque,
                color: isNext
                    ? gold
                    : dim
                    ? (glass ? Colors.white54 : Colors.grey)
                    : (glass ? Colors.white : green),
              ),
              title: Text(
                waqtName(w),
                style: TextStyle(
                  fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
                  color: glass
                      ? (dim ? Colors.white54 : Colors.white)
                      : (dim ? Colors.grey : null),
                ),
              ),
              subtitle: dim
                  ? Text(
                      'passed'.tr,
                      style: glass
                          ? const TextStyle(color: Colors.white54)
                          : null,
                    )
                  : null,
              trailing: Text(
                fmtTime(t, controller.bangla.value),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: isNext ? FontWeight.bold : FontWeight.w500,
                  color: glass
                      ? (dim ? Colors.white54 : Colors.white)
                      : (dim ? Colors.grey : null),
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }
}

/// Home screen: every reactive section is wrapped in its own [Obx] and
/// reads [HomeController] observables, so the countdown tick rebuilds only
/// the next-prayer card and the prayer list — no setState for home data.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('app_name'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          // Header: date, Hijri date, location, Friday greeting.
          Obx(() {
            final now = controller.now.value;
            final bn = controller.bangla.value;
            final hijri = HijriCalendar.fromDate(now);
            final hijriMonthsBn = [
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
            final greg = DateFormat(
              'EEEE, d MMMM yyyy',
              bn ? 'bn' : 'en',
            ).format(now);
            final hijriText = bn
                ? '${PrayerService.toBanglaDigits(hijri.hDay.toString())} ${hijriMonthsBn[hijri.hMonth - 1]} ${PrayerService.toBanglaDigits(hijri.hYear.toString())} হিজরি'
                : '${hijri.hDay} ${hijri.getLongMonthName()} ${hijri.hYear} AH';
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.34),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    bn ? PrayerService.toBanglaDigits(greg) : greg,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.white),
                  ),
                  Text(
                    hijriText,
                    style: const TextStyle(
                      color: gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '📍 ${controller.locationLabel.value}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (controller.isFriday.value)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'friday'.tr,
                        style: const TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          // Next prayer card: name, time and live countdown.
          Obx(() {
            final next = controller.nextPrayer.value;
            final bn = controller.bangla.value;
            if (next == null) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                // Dark glass, not solid green, so the scene shows
                // through and stays clear behind the countdown.
                color: Colors.black.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold, width: 1.5),
              ),
              child: Column(
                children: [
                  Text(
                    'next_prayer'.tr,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  Text(
                    waqtName(next.waqt),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    fmtTime(next.time, bn),
                    style: const TextStyle(color: gold, fontSize: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${'remaining'.tr}: ${PrayerService.formatCountdown(controller.countdown.value, bangla: bn)}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 20),
          Obx(() {
            controller.bangla.value;
            return Text(
              'today_prayers'.tr,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
              ),
            );
          }),
          const SizedBox(height: 8),
          const PrayerList(glass: true),
        ],
      ),
    );
  }
}

class PrayerView extends StatelessWidget {
  const PrayerView({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('prayer'.tr);
        }),
        actions: const [SettingsActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(
            () => Text(
              '📍 ${c.locationLabel}  •  ${methodById(c.methodId.value).nameEn}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          const PrayerList(glass: true),
        ],
      ),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          Get.find<AppController>().bangla.value;
          return Text('settings'.tr);
        }),
        actions: const [ThemeActionButton()],
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('location'.tr, style: Theme.of(context).textTheme.titleLarge),
            ListTile(
              leading: const Icon(Icons.my_location, color: green),
              title: Text('use_gps'.tr),
              subtitle: Text(c.locationLabel),
              trailing: c.useGps.value
                  ? const Icon(Icons.check_circle, color: green)
                  : null,
              onTap: () async {
                final err = await c.useCurrentLocation();
                Get.snackbar('app_name'.tr, err ?? 'location_saved'.tr);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_city, color: green),
              title: Text('select_location'.tr),
              subtitle: Text('${c.locationLabel}\n${'bd_only'.tr}'),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.to(() => const BdLocationPickerView()),
            ),
            const Divider(height: 32),
            Text('method'.tr, style: Theme.of(context).textTheme.titleLarge),
            RadioGroup<String>(
              groupValue: c.methodId.value,
              onChanged: (v) => c.setMethod(v!),
              child: Column(
                children: methodOptions
                    .map(
                      (m) => RadioListTile<String>(
                        value: m.id,
                        title: Text(bn ? m.nameBn : m.nameEn),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(height: 32),
            Text('madhab'.tr, style: Theme.of(context).textTheme.titleLarge),
            RadioGroup<bool>(
              groupValue: c.hanafi.value,
              onChanged: (v) => c.setHanafi(v!),
              child: Column(
                children: [
                  RadioListTile<bool>(value: true, title: Text('hanafi'.tr)),
                  RadioListTile<bool>(value: false, title: Text('shafi'.tr)),
                ],
              ),
            ),
            const Divider(height: 32),
            Text('language'.tr, style: Theme.of(context).textTheme.titleLarge),
            RadioGroup<bool>(
              groupValue: c.bangla.value,
              onChanged: (v) => c.setBangla(v!),
              child: const Column(
                children: [
                  RadioListTile<bool>(value: true, title: Text('বাংলা')),
                  RadioListTile<bool>(value: false, title: Text('English')),
                ],
              ),
            ),

            const Divider(height: 32),
            Text(
              'notifications'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (kIsWeb)
              ListTile(
                leading: const Icon(Icons.notifications_off, color: green),
                title: Text('notif_web_note'.tr),
              )
            else ...[
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active, color: green),
                title: Text('notif_master'.tr),
                subtitle: Text('notif_master_sub'.tr),
                value: c.notifEnabled.value,
                onChanged: c.setNotifEnabled,
              ),
              if (c.notifPermission.value == false)
                ListTile(
                  leading: const Icon(Icons.warning_amber, color: Colors.red),
                  title: Text('permission_needed'.tr),
                  trailing: FilledButton(
                    onPressed: c.requestNotificationPermission,
                    child: Text('grant_permission'.tr),
                  ),
                )
              else if (c.notifPermission.value == true)
                ListTile(
                  leading: const Icon(Icons.check_circle, color: green),
                  title: Text('permission_granted'.tr),
                ),
              ListTile(
                leading: const Icon(Icons.alarm, color: green),
                title: Text('exact_alarm'.tr),
                subtitle: Text(
                  c.exactAlarmPermission.value == true
                      ? 'exact_alarm_on'.tr
                      : 'exact_alarm_off'.tr,
                ),
                trailing: c.exactAlarmPermission.value == true
                    ? null
                    : FilledButton(
                        onPressed: c.requestExactAlarmPermission,
                        child: Text('grant_permission'.tr),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'advance_reminder'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: [0, 5, 10, 15, 30].map((m) {
                    final label = m == 0
                        ? 'advance_none'.tr
                        : '${bn ? PrayerService.toBanglaDigits(m.toString()) : m} ${'minutes_before'.tr}';
                    return ChoiceChip(
                      label: Text(label),
                      selected: c.advanceMinutes.value == m,
                      onSelected: (_) => c.setAdvanceMinutes(m),
                    );
                  }).toList(),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up, color: green),
                title: Text('notif_sound'.tr),
                value: c.notifSound.value,
                onChanged: c.setNotifSound,
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration, color: green),
                title: Text('notif_vibration'.tr),
                value: c.notifVibration.value,
                onChanged: c.setNotifVibration,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text(
                  'per_waqt'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...Waqt.values.map(
                (w) => SwitchListTile(
                  secondary: Icon(
                    w == Waqt.sunrise ? Icons.wb_sunny : Icons.mosque,
                    color: green,
                  ),
                  title: Text(waqtName(w)),
                  value: c.waqtNotif[w] ?? false,
                  onChanged: (v) => c.setWaqtNotif(w, v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  '${'scheduled'.tr}: ${bn ? PrayerService.toBanglaDigits(c.scheduledCount.value.toString()) : c.scheduledCount.value}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: () async {
                    await c.sendTestNotification();
                    Get.snackbar('app_name'.tr, 'test_notification'.tr);
                  },
                  icon: const Icon(Icons.notifications),
                  label: Text('test_notification'.tr),
                ),
              ),
            ],
            const Divider(height: 32),
            SwitchListTile(
              title: Text(
                '${'theme'.tr}: ${c.dark.value ? 'dark'.tr : 'light'.tr}',
              ),
              value: c.dark.value,
              onChanged: c.setDark,
            ),
            ListTile(
              leading: const Icon(Icons.wallpaper, color: green),
              title: Text('home_scene'.tr),
              subtitle: Text(
                '${c.bangla.value ? homeScenes[c.homeScene.value].nameBn : homeScenes[c.homeScene.value].nameEn} • ${'home_scene_sub'.tr}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.to(() => const HomeScenePickerView()),
            ),
          ],
        );
      }),
    );
  }
}

/// Picker for the 15 animated app themes (AppBar palette / Settings).
class HomeScenePickerView extends StatelessWidget {
  const HomeScenePickerView({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          c.bangla.value;
          return Text('home_scene'.tr);
        }),
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final selected = c.homeScene.value;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemCount: homeScenes.length,
          itemBuilder: (context, i) {
            final scene = homeScenes[i];
            final isSelected = i == selected;
            return InkWell(
              onTap: () => c.setHomeScene(i),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? gold : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      HomeScenePreview(sceneIndex: i),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Container(
                          color: Colors.black54,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 5,
                          ),
                          child: Text(
                            bn ? scene.nameBn : scene.nameEn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Positioned(
                          top: 6,
                          right: 6,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: gold,
                            child: Icon(
                              Icons.check,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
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
}

/// Bangladesh-only location picker: searchable 64 districts, then the
/// district's thana/upazila list (also searchable). Searching from the
/// district page also matches thana names directly.
class BdLocationPickerView extends StatefulWidget {
  const BdLocationPickerView({super.key});
  @override
  State<BdLocationPickerView> createState() => _BdLocationPickerViewState();
}

class _BdLocationPickerViewState extends State<BdLocationPickerView> {
  String _query = '';

  bool _matches(String bn, String en, String q) =>
      bn.contains(q) || en.toLowerCase().contains(q.toLowerCase());

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          c.bangla.value;
          return Text('select_location'.tr);
        }),
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        // Read selection synchronously so Obx tracks it.
        final selectedDistrictId = c.districtId.value;
        final q = _query.trim();
        final districts = q.isEmpty
            ? bdDistricts
            : bdDistricts
                  .where((d) => _matches(d.nameBn, d.nameEn, q))
                  .toList();
        final thanaHits = q.isEmpty
            ? const <(BdDistrict, BdThana)>[]
            : [
                for (final d in bdDistricts)
                  for (final t in d.thanas)
                    if (_matches(t.nameBn, t.nameEn, q)) (d, t),
              ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'search_district_thana'.tr,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      '${'district'.tr} (${bn ? PrayerService.toBanglaDigits(districts.length.toString()) : districts.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (final d in districts)
                    ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text(bn ? d.nameBn : d.nameEn),
                      subtitle: Text(
                        bn
                            ? '${PrayerService.toBanglaDigits(d.thanas.length.toString())} থানা / উপজেলা'
                            : '${d.thanas.length} thana / upazila',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!c.useGps.value && selectedDistrictId == d.id)
                            const Icon(Icons.check_circle, color: green),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () => Get.to(() => BdThanaPickerView(district: d)),
                    ),
                  if (thanaHits.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Text(
                        'thana'.tr,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    for (final (d, t) in thanaHits)
                      ListTile(
                        leading: const Icon(Icons.place, color: green),
                        title: Text(bn ? t.nameBn : t.nameEn),
                        subtitle: Text(bn ? d.nameBn : d.nameEn),
                        trailing:
                            !c.useGps.value &&
                                selectedDistrictId == d.id &&
                                c.thanaId.value == t.id
                            ? const Icon(Icons.check_circle, color: green)
                            : null,
                        onTap: () async {
                          await c.setLocation(d.id, t.id);
                          Get.back();
                        },
                      ),
                    const Divider(),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Thana/upazila list for one district, with the district centre first.
class BdThanaPickerView extends StatefulWidget {
  const BdThanaPickerView({super.key, required this.district});
  final BdDistrict district;
  @override
  State<BdThanaPickerView> createState() => _BdThanaPickerViewState();
}

class _BdThanaPickerViewState extends State<BdThanaPickerView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AppController>();
    final d = widget.district;
    return ThemedScaffold(
      appBar: PremiumAppBar(
        title: Obx(() {
          final bn = c.bangla.value;
          return Text('${bn ? d.nameBn : d.nameEn} — ${'select_thana'.tr}');
        }),
      ),
      body: Obx(() {
        final bn = c.bangla.value;
        final selectedThanaId = c.thanaId.value;
        final isSelectedDistrict =
            !c.useGps.value && c.districtId.value == d.id;
        final q = _query.trim();
        final thanas = q.isEmpty
            ? d.thanas
            : d.thanas
                  .where(
                    (t) =>
                        t.nameBn.contains(q) ||
                        t.nameEn.toLowerCase().contains(q.toLowerCase()),
                  )
                  .toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'search_district_thana'.tr,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_city, color: green),
                    title: Text(bn ? '${d.nameBn} সদর' : '${d.nameEn} Sadar'),
                    subtitle: Text('district_center'.tr),
                    trailing: isSelectedDistrict && selectedThanaId == 0
                        ? const Icon(Icons.check_circle, color: green)
                        : null,
                    onTap: () async {
                      await c.setLocation(d.id, 0);
                      Get.back();
                      Get.back();
                    },
                  ),
                  const Divider(),
                  for (final t in thanas)
                    ListTile(
                      leading: const Icon(Icons.place),
                      title: Text(bn ? t.nameBn : t.nameEn),
                      subtitle: Text(bn ? d.nameBn : d.nameEn),
                      trailing: isSelectedDistrict && selectedThanaId == t.id
                          ? const Icon(Icons.check_circle, color: green)
                          : null,
                      onTap: () async {
                        await c.setLocation(d.id, t.id);
                        Get.back();
                        Get.back();
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
