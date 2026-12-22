import 'package:falah/controllers/app_controller.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/controllers/home_controller.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/main_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression tests for the home-screen red error (v1.0.0+4): AppBar/heading
/// `Obx(() => Text('key'.tr))` read no observable, so GetX threw
/// "the improper use of a GetX has been detected" and Flutter showed the
/// red error screen. Every Obx must read an Rx (bangla) inside its builder.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> init() async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    HomeBinding().dependencies();
    // Mirror main(): create before first frame.
    Get.find<HomeController>();
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  Future<void> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        // Animated home background: static in tests so pumpAndSettle works.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Shell(),
      ),
    );
    await tester.pump();
  }

  for (final size in const [
    Size(320, 640),
    Size(360, 640),
    Size(390, 844),
    Size(412, 915),
    Size(800, 600),
  ]) {
    testWidgets('home renders without red error at $size', (tester) async {
      await init();
      await pumpShell(tester, size);
      expect(tester.takeException(), isNull);
      expect(find.byType(HomeView), findsOneWidget);
      await cleanup(tester);
    });
  }

  testWidgets('AppBar settings button opens Settings (home + pushed)', (
    tester,
  ) async {
    await init();
    await pumpShell(tester, const Size(320, 640));
    expect(tester.takeException(), isNull);

    Finder appBarSettings() => find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.settings),
    );

    // Bottom nav: Quran tab present, Settings tab gone.
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.menu_book),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.settings),
      ),
      findsNothing,
    );

    // Bottom nav (v28): Home, Quran, Prayer Times, Calendar, More;
    // prayed checks live on Home, notification toggles on Prayer Times.
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.calendar_month),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.mosque),
      ),
      findsOneWidget,
    );
    expect(find.byType(PrayerSection), findsOneWidget);

    // Calendar tab opens the 3-calendar view (Arabic/English/Bangla).
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.calendar_month),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(HijriView), findsOneWidget);
    expect(find.text('আরবি/হিজরি'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home));
    await tester.pump();
    expect(find.byType(HomeView), findsOneWidget);

    // Quran tab opens the 114-surah list directly.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.menu_book),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.byType(QuranView), findsOneWidget);
    await tester.tap(find.byIcon(Icons.home));
    await tester.pump();
    expect(find.byType(HomeView), findsOneWidget);

    // Home AppBar gear -> pushed Settings; no gear on Settings itself.
    expect(appBarSettings(), findsOneWidget);
    await tester.tap(appBarSettings());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsView), findsOneWidget);
    expect(appBarSettings(), findsNothing);

    // Back returns home.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeView), findsOneWidget);

    // More tab -> pushed Dua screen -> gear pushes Settings over it.
    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.volunteer_activism));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(appBarSettings(), findsOneWidget);
    await tester.tap(appBarSettings());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsView), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await cleanup(tester);
  });

  testWidgets('home leave and re-enter, city change updates home', (
    tester,
  ) async {
    await init();
    await pumpShell(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);

    // Leave home -> Calendar tab, then back home (controller re-resolve).
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.calendar_month),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.home));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeView), findsOneWidget);

    // AppBar gear -> Settings, change district to Chattogram via the
    // Bangladesh district/thana picker, back home.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.settings),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('জেলা ও থানা বেছে নিন'), 200);
    await tester.tap(find.text('জেলা ও থানা বেছে নিন'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Search the district, open it, pick district centre (Sadar).
    await tester.enterText(find.byType(TextField), 'চট্টগ্রাম');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'চট্টগ্রাম').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('চট্টগ্রাম সদর'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('চট্টগ্রাম'), findsWidgets);

    // Language switch to English, home still renders.
    Get.find<AppController>().bangla.value = false;
    Get.updateLocale(const Locale('en'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // More tab (its AppBar title had the same Obx bug).
    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // No duplicate Calendar entry in More (it is a bottom-nav tab now).
    await tester.scrollUntilVisible(
      find.byIcon(Icons.person),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(
        of: find.byType(MoreView),
        matching: find.byIcon(Icons.calendar_month),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    await cleanup(tester);
  });
  testWidgets('home location text has no GPS pin icon (v21)', (tester) async {
    await init();
    await pumpShell(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);
    final label = Get.find<HomeController>().locationLabel.value;
    expect(label, isNotEmpty);
    expect(find.text(label), findsWidgets);
    expect(find.textContaining('📍'), findsNothing);
    expect(find.byIcon(Icons.place), findsNothing);
    await cleanup(tester);
  });
}
