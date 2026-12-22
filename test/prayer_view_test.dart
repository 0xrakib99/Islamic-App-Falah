import 'package:falah/controllers/app_controller.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/main_views.dart';
import 'package:falah/services/prayer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v22: Prayer screen in the reference design — arc countdown, waqt
/// start–end ranges, prayed check circles persisted per date, amal row.
void main() {
  // Dhaka, 22 Dec 2026.
  DayPrayers calc(int day) => PrayerService.calculate(
    date: DateTime(2026, 12, day),
    lat: 23.8103,
    lng: 90.4125,
  );

  test('waqt ranges: Fajr ends at sunrise, Isha at tomorrow Fajr', () {
    final today = calc(22);
    final tomorrow = calc(23);
    final (fajrStart, fajrEnd) = PrayerService.waqtRange(
      Waqt.fajr,
      today,
      tomorrow,
    );
    expect(fajrStart, today.times[Waqt.fajr]);
    expect(fajrEnd, today.times[Waqt.sunrise]);
    final (dhuhrStart, dhuhrEnd) = PrayerService.waqtRange(
      Waqt.dhuhr,
      today,
      tomorrow,
    );
    expect(dhuhrStart, today.times[Waqt.dhuhr]);
    expect(dhuhrEnd, today.times[Waqt.asr]);
    final (_, ishaEnd) = PrayerService.waqtRange(Waqt.isha, today, tomorrow);
    expect(ishaEnd, tomorrow.times[Waqt.fajr]);
    expect(ishaEnd.day, 23);
  });

  test('current period + chasht window', () {
    final yesterday = calc(21);
    final today = calc(22);
    // Before Fajr: yesterday's Isha period.
    final beforeFajr = today.times[Waqt.fajr]!.subtract(
      const Duration(minutes: 30),
    );
    expect(
      PrayerService.currentPeriod(beforeFajr, yesterday, today).$1,
      Waqt.isha,
    );
    // Mid-morning: sunrise period (next prayer Dhuhr).
    final midMorning = today.times[Waqt.sunrise]!.add(const Duration(hours: 2));
    expect(
      PrayerService.currentPeriod(midMorning, yesterday, today).$1,
      Waqt.sunrise,
    );
    final (chashtStart, chashtEnd) = PrayerService.chashtWindow(today);
    expect(
      chashtStart,
      today.times[Waqt.sunrise]!.add(const Duration(minutes: 15)),
    );
    expect(chashtEnd.isBefore(today.times[Waqt.dhuhr]!), isTrue);
    expect(midMorning.isAfter(chashtStart), isTrue);
    expect(midMorning.isBefore(chashtEnd), isTrue);
  });

  testWidgets('prayed checks persist per date in SharedPreferences', (
    tester,
  ) async {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = AppController();
    await tester.runAsync(() => app.load());
    final date = DateTime(2026, 12, 22);
    expect(app.prayedCount(date), 0);
    await app.togglePrayed(date, Waqt.fajr);
    await app.togglePrayed(date, Waqt.dhuhr);
    expect(app.isPrayed(date, Waqt.fajr), isTrue);
    expect(app.prayedCount(date), 2);
    // Other dates unaffected; toggling off removes.
    expect(app.prayedCount(DateTime(2026, 12, 23)), 0);
    await app.togglePrayed(date, Waqt.fajr);
    expect(app.prayedCount(date), 1);
    // Reload from storage: dhuhr mark survives.
    final app2 = AppController();
    await tester.runAsync(() => app2.load());
    expect(app2.isPrayed(date, Waqt.dhuhr), isTrue);
    expect(app2.prayedCount(date), 1);
  });

  Future<void> init() async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    HomeBinding().dependencies();
    Get.find<HomeController>();
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  Future<void> pumpPrayer(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            padding: EdgeInsets.all(16),
            children: [PrayerSection()],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final size in const [Size(320, 640), Size(390, 844), Size(412, 915)]) {
    testWidgets('home prayer section renders arc + ranges at $size', (
      tester,
    ) async {
      await init();
      await pumpPrayer(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.text('পরের নামাজ'), findsOneWidget);
      expect(find.textContaining('শুরু হতে বাকি'), findsOneWidget);
      // Five waqt rows with check circles; no GPS pin.
      for (final w in PrayerService.fiveWaqt) {
        expect(find.byKey(ValueKey('prayed_${w.name}')), findsOneWidget);
      }
      // v27 (Rakib, "suja koro"): all five check circles form one
      // straight column at the far right, highlighted row included.
      final centers = [
        for (final w in PrayerService.fiveWaqt)
          tester.getCenter(find.byKey(ValueKey('prayed_${w.name}'))),
      ];
      for (final c in centers.skip(1)) {
        expect(c.dx, closeTo(centers.first.dx, 0.01));
      }
      final sizes = [
        for (final w in PrayerService.fiveWaqt)
          tester.getSize(find.byKey(ValueKey('prayed_${w.name}'))),
      ];
      for (final sz in sizes.skip(1)) {
        expect(sz, sizes.first);
      }
      expect(find.byIcon(Icons.place), findsNothing);
      // Amal row starts at ০/৫.
      await tester.scrollUntilVisible(find.textContaining('আজকের আমল'), 200);
      expect(find.textContaining('০/৫'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await cleanup(tester);
    });
  }

  testWidgets('tap check circle marks prayed and amal count rises', (
    tester,
  ) async {
    await init();
    await pumpPrayer(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);
    final fajrCheck = find.byKey(const ValueKey('prayed_fajr'));
    await tester.ensureVisible(fajrCheck);
    await tester.pump();
    await tester.tap(fajrCheck);
    await tester.pump();
    expect(tester.takeException(), isNull);
    // v25: check in the waqt circle + filled amal progress dot.
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    final app = Get.find<AppController>();
    expect(app.isPrayed(DateTime.now(), Waqt.fajr), isTrue);
    await tester.scrollUntilVisible(find.textContaining('আজকের আমল'), 200);
    expect(find.textContaining('১/৫'), findsOneWidget);
    // Leave and re-enter: mark still there.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpPrayer(tester, const Size(390, 844));
    // v25: check in the waqt circle + filled amal progress dot.
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });
}
