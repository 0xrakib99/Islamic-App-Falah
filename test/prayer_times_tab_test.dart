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

/// v28: Prayer Times toggle screen in the bottom navigation
/// (Home, Quran, Prayer Times, Calendar, More). Each waqt row has a
/// green notification toggle (the existing per-waqt setting, moved out
/// of Settings so it is not duplicated); current waqt is highlighted.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('5 nav tabs, prayer toggles persist, current highlighted', (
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

    // Bottom navigation has exactly 5 destinations in order.
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations.length, 5);
    for (final icon in [
      Icons.home,
      Icons.menu_book,
      Icons.mosque,
      Icons.calendar_month,
      Icons.grid_view,
    ]) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(icon),
        ),
        findsOneWidget,
      );
    }

    // Open the Prayer Times tab.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.mosque),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(PrayerTimesView), findsOneWidget);

    // Six waqt rows, each with its own toggle; sunrise off by default,
    // the five prayers on.
    for (final w in Waqt.values) {
      expect(find.byKey(ValueKey('waqt_toggle_${w.name}')), findsOneWidget);
    }
    Switch toggleOf(Waqt w) =>
        tester.widget<Switch>(find.byKey(ValueKey('waqt_toggle_${w.name}')));
    expect(toggleOf(Waqt.sunrise).value, isFalse);
    expect(toggleOf(Waqt.fajr).value, isTrue);

    // Current waqt highlighted with the bell icon (exactly one).
    expect(
      find.descendant(
        of: find.byType(PrayerTimesView),
        matching: find.byIcon(Icons.notifications_active),
      ),
      findsOneWidget,
    );

    // Toggle Fajr off: state flips and persists to SharedPreferences
    // (setWaqtNotif also reschedules notifications).
    await tester.tap(find.byKey(const ValueKey('waqt_toggle_fajr')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(app.waqtNotif[Waqt.fajr], isFalse);
    expect(toggleOf(Waqt.fajr).value, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('notif_fajr'), isFalse);

    // Settings no longer duplicates the per-waqt toggles, but keeps
    // the advance reminder.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.settings),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('আগামী ৭ দিনে'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ওয়াক্ত অনুযায়ী'), findsNothing);
    expect(find.text('আগাম reminder'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });
}
