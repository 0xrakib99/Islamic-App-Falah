import 'package:falah/controllers/app_controller.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/core/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// More screen is a ListView of list tiles, not a grid (v1.0.0+12).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  testWidgets('More: ListView tiles, no grid, items open (small phone)', (
    tester,
  ) async {
    await init();
    tester.view.physicalSize = const Size(320, 640);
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
    expect(find.byType(GridView), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(ListTile), findsWidgets);
    expect(find.byIcon(Icons.chevron_right), findsWidgets);
    expect(find.text('গুরুত্বপূর্ণ আমল'), findsOneWidget);
    expect(find.text('জুম্মার আমল'), findsOneWidget);
    expect(find.text('দোয়া'), findsOneWidget);

    await tester.tap(find.text('দোয়া'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(DuaView), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MoreView), findsOneWidget);

    // Scroll to a lower item and open it (normal phone width for target).
    tester.view.physicalSize = const Size(390, 844);
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('হাদিস'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('হাদিস'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(HadithView), findsOneWidget);
    await cleanup(tester);
  });
}
