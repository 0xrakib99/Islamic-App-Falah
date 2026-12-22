import 'dart:io';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/main_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v25 duplicate audit (Rakib: "quran, dua etc duplicate ase"):
/// every feature has exactly ONE entry point — Quran and Calendar in
/// the bottom navigation, everything else in More. Home keeps prayer,
/// greeting, Friday countdown (info only) and the daily hadith, with
/// no shortcut icons or quick-action chips duplicating those entries.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each feature screen is constructed at exactly one entry point', () {
    final lib = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    // `View()` constructions (class declarations use `View({super.key})`).
    const features = [
      'QuranView', // bottom nav only
      'HijriView', // bottom nav (Calendar) only
      'PrayerTimesView', // bottom nav (Prayer Times) only
      'ImportantAmalView', // More only
      'FridayView', // More only
      'DuaView', // More only
      'HadithView', // More only
      'TasbihView', // More only
      'QiblaView', // More only
      'AmalTrackerView', // More only
      'LearningView', // More only
      'GreetingCardView', // More only
      'CustomReminderView', // More only (not Settings too)
      'ProfileView', // More only (not Settings too)
    ];
    for (final view in features) {
      final count = RegExp('\\b$view\\(\\)').allMatches(lib).length;
      expect(count, 1, reason: '$view must have exactly one entry point');
    }
    // No home shortcut/chip helpers left behind.
    expect(lib.contains('_AmalShortcut'), isFalse);
    expect(lib.contains('ActionChip'), isFalse);
  });

  testWidgets('home has no duplicate shortcut chips or amal icons', (
    tester,
  ) async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    HomeBinding().dependencies();
    Get.find<HomeController>();
    tester.view.physicalSize = const Size(390, 844);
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
        home: const Shell(),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeView), findsOneWidget);
    // Quick-action chips are gone; amal row is count + dots only.
    expect(find.byType(ActionChip), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('আজকের আমল'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('আজকের আমল'), findsOneWidget);
    // Dua/Tasbih entry icons live in More, not on Home.
    expect(
      find.descendant(
        of: find.byType(HomeView),
        matching: find.byIcon(Icons.volunteer_activism),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(HomeView),
        matching: find.byIcon(Icons.fingerprint),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });
}
