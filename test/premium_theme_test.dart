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

/// v15: premium AppBar, theme on all screens, nav follows theme colour.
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

  testWidgets('theme + premium appbar on More/Quran/Settings, nav accent', (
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
    expect(find.byType(AnimatedHomeBackground), findsOneWidget);

    // Bottom nav indicator uses scene accent; changing scene recolours it.
    NavigationBar nav() => tester.widget(find.byType(NavigationBar));
    expect(nav().indicatorColor, homeScenes[0].accent.withValues(alpha: 0.28));
    await app.setHomeScene(3);
    await tester.pump();
    expect(nav().indicatorColor, homeScenes[3].accent.withValues(alpha: 0.28));
    expect(tester.takeException(), isNull);

    // Quran tab: theme behind it too.
    await tester.tap(find.byIcon(Icons.menu_book));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(QuranView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsOneWidget);
    expect(find.byType(PremiumAppBar), findsOneWidget);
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

    // Settings via gear: themed, picker renamed app theme.
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SettingsView), findsOneWidget);
    expect(find.byType(AnimatedHomeBackground), findsWidgets);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });
}
