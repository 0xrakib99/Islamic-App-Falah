import 'package:falah/controllers/app_controller.dart';
import 'package:falah/screens/feature_views.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/data/surah_meta.dart';
import 'package:falah/main.dart' show SplashView;
import 'package:falah/screens/main_views.dart' show SettingsView;
import 'package:falah/widgets/home_scenes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression tests for the surah-reader red error (v1.0.0+7): the reader
/// body was `Obx(() => ListView.builder(...))` and the Rx values
/// (font size / translation toggles) were only read inside the lazy
/// itemBuilder, which runs after the Obx builder returns. GetX therefore
/// saw an Obx that tracked no observable and threw "the improper use of a
/// GetX has been detected" -> red error screen, surah unreadable.
/// The reader must read its Rx values synchronously in the Obx builder.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Surah> surahs;

  // Load the 4 MB asset in real async: rootBundle inside a testWidgets
  // fake-async zone never completes.
  setUpAll(() async {
    surahs = await QuranData.load();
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
    // Let route/sheet animations finish so the next test's fake clock
    // does not run an animation controller backwards.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  }

  Future<void> pumpReader(
    WidgetTester tester,
    Surah surah, {
    int? ayah,
    Size size = const Size(390, 844),
    Locale locale = const Locale('bn'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: locale,
        fallbackLocale: const Locale('en'),
        home: SurahReader(surah: surah, ayah: ayah),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('Quran tab list -> tap surah -> reader -> back', (tester) async {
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

    // First surah tile (Al-Fatihah) opens the reader.
    await tester.tap(find.textContaining(surahs[0].nameEn).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(SurahReader), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(QuranView), findsOneWidget);
    await cleanup(tester);
  });

  testWidgets('reader opens short surah (Ikhlas) without red error', (
    tester,
  ) async {
    await init();
    await pumpReader(tester, surahs[111]);
    expect(tester.takeException(), isNull);
    expect(find.byType(SurahReader), findsOneWidget);
    expect(find.textContaining('112.'), findsWidgets);
    // v16: reader plain dark, no animated theme, white Arabic text.
    expect(find.byType(AnimatedHomeBackground), findsNothing);
    final arabic = tester.widget<Text>(find.text(surahs[111].ayahs[0][0]));
    expect(arabic.style?.color, Colors.white);
    await cleanup(tester);
  });

  testWidgets('reader opens long surah (Baqarah) and scrolls', (tester) async {
    await init();
    await pumpReader(tester, surahs[1]);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('reader opens Kahf, Ayatul Kursi jump, small phone', (
    tester,
  ) async {
    await init();
    await pumpReader(tester, surahs[17], size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    await cleanup(tester);

    await init();
    await pumpReader(tester, surahs[1], ayah: 255);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('font sheet slider + toggles update reader live', (tester) async {
    await init();
    await pumpReader(tester, surahs[111]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.text_fields));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(Slider), findsOneWidget);

    final c = Get.find<AppController>();
    final before = c.quranFontSize.value;
    await tester.drag(find.byType(Slider), const Offset(60, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(c.quranFontSize.value, isNot(before));

    // Toggle translation + transliteration off/on.
    for (final sw in find.byType(Switch).evaluate().toList()) {
      await tester.tap(find.byWidget(sw.widget));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await tester.tapAt(const Offset(20, 60)); // dismiss sheet
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('tap ayah saves bookmark; English locale renders', (
    tester,
  ) async {
    await init();
    await pumpReader(tester, surahs[111], locale: const Locale('en'));
    expect(tester.takeException(), isNull);
    final c = Get.find<AppController>();
    c.bangla.value = false;
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(Card).first);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(c.lastSurah.value, 112);
    await cleanup(tester);
  });

  test('quran data: 114 surahs, 6236 ayahs, both pronunciations present', () {
    expect(surahs.length, 114);
    var total = 0;
    for (final surah in surahs) {
      for (final a in surah.ayahs) {
        total++;
        expect(a.length, 4, reason: 'surah ${surah.number} ayah $total');
        expect(a[2].trim(), isNotEmpty); // English transliteration
        expect(a[3].trim(), isNotEmpty); // Bangla pronunciation
      }
    }
    expect(total, 6236);
    expect(surahs[0].ayahs[0][3], contains('বিছমিল্লাহির'));
    expect(surahs[111].ayahs[0][2], 'Qul huwal laahu ahad');
    expect(surahs[111].ayahs[0][3], contains('কুল হুওয়াল্লা'));
    expect(surahs[1].ayahs[254][3].trim(), isNotEmpty); // Ayatul Kursi
    expect(surahs[25].ayahs[0][3], contains('তা-ছীন-মীম'));
    expect(surahs[25].ayahs[226][3], contains('ইল্লাল্লাযীনা'));
  });

  testWidgets('reader shows Bangla + English pronunciation, toggles work', (
    tester,
  ) async {
    await init();
    await pumpReader(tester, surahs[111]); // Ikhlas
    expect(tester.takeException(), isNull);
    expect(find.textContaining('কুল হুওয়াল্লা'), findsWidgets);
    expect(find.text('Qul huwal laahu ahad'), findsOneWidget);

    final c = Get.find<AppController>();
    await c.setShowBnPronunciation(false);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('কুল হুওয়াল্লা'), findsNothing);
    expect(find.text('Qul huwal laahu ahad'), findsOneWidget);

    await c.setShowEnTransliteration(false);
    await tester.pump();
    expect(find.text('Qul huwal laahu ahad'), findsNothing);

    await c.setShowBnPronunciation(true);
    await c.setShowEnTransliteration(true);
    await tester.pump();
    expect(find.textContaining('কুল হুওয়াল্লা'), findsWidgets);
    expect(find.text('Qul huwal laahu ahad'), findsOneWidget);
    await cleanup(tester);
  });

  test('surah Bangla names: 114, spot checks', () {
    expect(surahNamesBn.length, 114);
    expect(surahs[0].nameBn, 'আল-ফাতিহা');
    expect(surahs[1].nameBn, 'আল-বাকারা');
    expect(surahs[17].nameBn, 'আল-কাহফ');
    expect(surahs[58].nameBn, 'আল-হাশর');
    expect(surahs[111].nameBn, 'আল-ইখলাস');
    expect(surahs[113].nameBn, 'আন-নাস');
    for (final surah in surahs) {
      expect(surah.nameBn.trim(), isNotEmpty);
    }
  });

  test('important amal refs are valid ayahs', () {
    expect(importantAmals.length, greaterThanOrEqualTo(12));
    final byRef = {for (final a in importantAmals) a.ref: a};
    expect(byRef.containsKey('2:255'), isTrue); // Ayatul Kursi
    expect(byRef.containsKey('59:22-24'), isTrue); // Hashr last 3
    expect(byRef.containsKey('2:285-286'), isTrue);
    for (final a in importantAmals) {
      final surah = surahs[a.surah - 1];
      expect(a.startAyah, inInclusiveRange(1, surah.ayahs.length));
      if (a.endAyah != null) {
        expect(a.endAyah, inInclusiveRange(a.startAyah, surah.ayahs.length));
      }
    }
  });

  // v18: Quran list is instant from metadata (no progress spinner),
  // splash image is MediaQuery-sized, test notification button removed.
  test('surah metadata: 114 entries, 6236 ayahs, matches parsed data', () {
    expect(surahMetas.length, 114);
    expect(surahMetas.fold<int>(0, (a, m) => a + m.ayahCount), 6236);
    for (var i = 0; i < 114; i++) {
      expect(surahMetas[i].number, surahs[i].number);
      expect(surahMetas[i].nameEn, surahs[i].nameEn);
      expect(surahMetas[i].ayahCount, surahs[i].ayahs.length);
    }
  });

  testWidgets('Quran list shows instantly, no progress spinner', (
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
        home: const QuranView(),
      ),
    );
    await tester.pump(); // first frame only: list must already be there
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('Al-Faatiha'), findsWidgets);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });

  testWidgets('splash image fills MediaQuery size on phone sizes', (
    tester,
  ) async {
    for (final size in [
      const Size(320, 640),
      const Size(390, 844),
      const Size(412, 915),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const MaterialApp(home: SplashView()));
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.width, size.width);
      expect(image.height, size.height);
      expect(image.fit, BoxFit.cover);
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets('settings has no test notification button', (tester) async {
    await init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('en'),
        fallbackLocale: const Locale('en'),
        home: const SettingsView(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('test notification'), findsNothing);
    expect(find.textContaining('Test notification'), findsNothing);
    expect(tester.takeException(), isNull);
    await cleanup(tester);
  });
}
