import 'package:falah/controllers/app_controller.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/core/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Important Amal (More) + Bangla surah names (v1.0.0+11).
/// Separate file: the fake-clock animation assertion in the reader
/// suite interacts with tests added after its cleanup pumps.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await QuranData.load();
  });

  Future<void> init() async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
    final app = Get.put(AppController(), permanent: true);
    await app.load();
  }

  Future<void> cleanup(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  testWidgets('Quran list: Bangla+English names, no Ayatul Kursi shortcut, '
      'Bangla search works', (tester) async {
    await init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        home: const QuranView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('সূরা আল-ফাতিহা'), findsWidgets);
    expect(find.textContaining('Al-Faatiha'), findsWidgets);
    // Ayatul Kursi moved to More > Important Amal: no shortcut here.
    expect(find.text('আয়াতুল কুরসী'), findsNothing);
    expect(find.text('2:255'), findsNothing);

    await tester.enterText(find.byType(TextField), 'কাহফ');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('সূরা আল-কাহফ'), findsWidgets);
    expect(find.textContaining('Al-Kahf'), findsWidgets);
    await cleanup(tester);
  });

  testWidgets('More > Important Amal opens Ayatul Kursi and Hashr last 3', (
    tester,
  ) async {
    await init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        fallbackLocale: const Locale('en'),
        home: const MoreView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('গুরুত্বপূর্ণ আমল'), findsOneWidget);

    await tester.tap(find.text('গুরুত্বপূর্ণ আমল'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(ImportantAmalView), findsOneWidget);
    expect(find.text('আয়াতুল কুরসী'), findsOneWidget);
    expect(find.text('সূরা হাশরের শেষ ৩ আয়াত'), findsOneWidget);

    await tester.tap(find.text('আয়াতুল কুরসী'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(SurahReader), findsOneWidget);
    // Only 2:255 shown, with Bangla pronunciation.
    expect(find.text('255'), findsOneWidget);
    expect(find.textContaining('আল্লাহ ছাড়া অন্য কো'), findsWidgets);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('সূরা হাশরের শেষ ৩ আয়াত'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(SurahReader), findsOneWidget);
    expect(find.text('22'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('24'),
      300,
      scrollable: find.descendant(
        of: find.byType(SurahReader),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pump();
    expect(find.text('24'), findsOneWidget);
    await cleanup(tester);
  });
}
