import 'dart:io';

import 'package:falah/controllers/app_controller.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppController> init([Map<String, Object> values = const {}]) async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    Get.testMode = true;
    SharedPreferences.setMockInitialValues(values);
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    return app;
  }

  Future<void> cleanup(WidgetTester tester) async {
    Get.closeAllSnackbars();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  Future<void> pumpQuran(WidgetTester tester) async {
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
  }

  test('no donate anywhere in lib source', () {
    final hits = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is File && f.path.endsWith('.dart')) {
        final text = f.readAsStringSync().toLowerCase();
        if (text.contains('donate') || text.contains('ডোনেট')) {
          hits.add(f.path);
        }
      }
    }
    expect(hits, isEmpty);
    expect(juzStarts.length, 30);
    expect(juzStarts.first, (1, 1));
    expect(juzStarts.last, (78, 1));
  });

  testWidgets('cream tabs, search, favorite persist, juz rail', (tester) async {
    final app = await init();
    await pumpQuran(tester);
    expect(tester.takeException(), isNull);
    for (final label in ['লাস্ট রিড', 'সার্চ', 'অডিও', 'সেটিংস']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('সার্চ করুন'), findsOneWidget);
    expect(find.text('আল-ফাতিহা'), findsOneWidget);
    expect(find.byKey(const ValueKey('quran-juz-rail')), findsOneWidget);
    expect(find.byKey(const ValueKey('quran-juz-1')), findsOneWidget);

    // Favorite heart persists to SharedPreferences.
    await tester.tap(find.byKey(const ValueKey('quran-fav-1')));
    await tester.pump();
    expect(app.favSurahs.contains(1), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favSurahs'), contains('1'));
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    // Search by Bangla name, English name and Bangla-digit number.
    await tester.enterText(find.byType(TextField), 'কাহফ');
    await tester.pump();
    expect(find.text('আল-কাহফ'), findsOneWidget);
    expect(find.text('আল-ফাতিহা'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Yunus');
    await tester.pump();
    expect(find.text('ইউনুস'), findsWidgets);
    await tester.enterText(find.byType(TextField), '১৮');
    await tester.pump();
    expect(find.text('আল-কাহফ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();

    // Audio tab: play buttons, no dead tab.
    await tester.tap(find.byKey(const ValueKey('quran-tab-2')));
    await tester.pump();
    expect(find.byKey(const ValueKey('quran-play-1')), findsOneWidget);

    // Settings tab: real Quran settings.
    await tester.tap(find.byKey(const ValueKey('quran-tab-3')));
    await tester.pump();
    expect(find.text('কুরআন সেটিংস'), findsOneWidget);
    expect(find.byType(Slider), findsWidgets);
    expect(find.byType(SwitchListTile), findsWidgets);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('last read with nothing read shows honest message', (
    tester,
  ) async {
    await init();
    await pumpQuran(tester);
    await tester.tap(find.byKey(const ValueKey('quran-tab-0')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('এখনো কোনো আয়াত পড়া হয়নি'), findsOneWidget);
    expect(find.byType(SurahReader), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await cleanup(tester);
  });

  testWidgets('favorite survives reload from prefs', (tester) async {
    final app = await init({
      'favSurahs': ['18', '36'],
    });
    expect(app.favSurahs, containsAll(<int>[18, 36]));
    await cleanup(tester);
  });
}
