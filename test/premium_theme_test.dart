import 'package:falah/controllers/app_controller.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/widgets/home_scenes.dart';
import 'package:falah/widgets/premium_theme.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/main_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v16: no AppBar logo, palette beside gear opens 15 themes,
/// Quran plain (no scene, white text), other screens themed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> init() async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    HomeBinding().dependencies();
    Get.find<HomeController>();
    return app;
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  test('15 scenes each have an accent colour', () {
    expect(homeScenes.length, 15);
    expect(homeScenes.map((s) => s.accent).toSet().length, greaterThan(10));
  });

  testWidgets('palette picker, plain Quran, themed More/Settings, nav accent', (
    tester,
  ) async {
    final app = await init();
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        home: const Shell(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.byType(PremiumAppBar), findsOneWidget);
    // v19: home AppBar title branding.
    expect(find.text('Falah — Islamic Life'), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsOneWidget);
    // No logo image in AppBar; palette sits beside the settings gear.
    expect(
      find.descendant(
        of: find.byType(PremiumAppBar),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.palette), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);

    // Bottom nav indicator uses scene accent; changing scene recolours it.
    NavigationBar nav() => tester.widget(find.byType(NavigationBar));
    expect(nav().indicatorColor, homeScenes[0].accent.withValues(alpha: 0.28));
    await app.setHomeScene(3);
    await tester.pump();
    expect(nav().indicatorColor, homeScenes[3].accent.withValues(alpha: 0.28));
    expect(tester.takeException(), isNull);

    // Palette icon opens the 15-theme picker; tapping applies + persists.
    await tester.tap(find.byIcon(Icons.palette));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(HomeScenePickerView), findsOneWidget);
    expect(find.byType(HomeScenePreview), findsWidgets);
    await tester.tap(find.byType(HomeScenePreview).at(4));
    await tester.pump();
    expect(app.homeScene.value, 4);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(HomeScenePickerView), findsNothing);

    // Quran tab (v29): cream reference design, NO animated theme,
    // top icon tabs instead of the glass AppBar.
    // (v24: menu_book also appears in Home's amal row — tap the nav one.)
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.menu_book),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(QuranView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsNothing);
    expect(find.byType(PremiumAppBar), findsNothing);
    expect(find.text('লাস্ট রিড'), findsOneWidget);
    expect(find.text('অডিও'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
    final quranScaffold = tester.widget<Scaffold>(
      find
          .descendant(
            of: find.byType(QuranView),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(quranScaffold.backgroundColor, const Color(0xFFF4EAD2));
    expect(tester.takeException(), isNull);

    // More tab + pushed Dua screen keep the theme.
    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(MoreView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsOneWidget);
    await tester.tap(find.text('দোয়া'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(DuaView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Settings via gear: themed. v17: no calculation method section and
    // no duplicate theme tile inside Settings (palette icon only).
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SettingsView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsWidgets);
    expect(find.text('হিসাবের পদ্ধতি'), findsNothing);
    expect(find.text('করাচি (বাংলাদেশ)'), findsNothing);
    expect(find.byIcon(Icons.wallpaper), findsNothing);
    expect(find.text('অ্যাপ থিম / ব্যাকগ্রাউন্ড'), findsNothing);
    // v19: no Asr madhab choice in Settings (fixed Hanafi);
    // theme palette in Settings AppBar still opens.
    await tester.scrollUntilVisible(find.text('ভাষা'), 200);
    expect(find.text('আসরের মাযহাব'), findsNothing);
    expect(find.text('হানাফি'), findsNothing);
    expect(find.text('শাফেয়ী'), findsNothing);
    expect(find.byIcon(Icons.palette), findsOneWidget);
    await tester.tap(find.byIcon(Icons.palette));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(HomeScenePickerView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });
}
