import 'package:falah/controllers/app_controller.dart';
import 'package:falah/widgets/home_scenes.dart';
import 'package:falah/main.dart';
import 'package:falah/core/translations.dart';
import 'package:falah/screens/main_views.dart';
import 'dart:ui' as ui;

import 'package:falah/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('15 unique animated home scenes', () {
    expect(homeScenes.length, 15);
    expect(homeScenes.map((s) => s.kind).toSet().length, 15);
    expect(homeScenes.map((s) => s.nameEn).toSet().length, 15);
    for (final s in homeScenes) {
      expect(s.nameBn.isNotEmpty, isTrue);
      expect(s.colors.length, greaterThanOrEqualTo(2));
    }
  });

  testWidgets('home scene selection persists', (tester) async {
    // Saved scene is restored on load.
    SharedPreferences.setMockInitialValues({'homeScene': 7});
    Get.testMode = true;
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        home: const SizedBox.shrink(),
      ),
    );
    await tester.pump();
    expect(app.homeScene.value, 7);
    await app.setHomeScene(3);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('homeScene'), 3);
    await app.setHomeScene(99);
    expect(app.homeScene.value, 14);
    expect(prefs.getInt('homeScene'), 14);
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
  });

  testWidgets('splash image fills full screen, then shell', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        home: const SplashView(),
      ),
    );
    await tester.pump();
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
    expect(tester.getSize(find.byType(Image)), const Size(390, 844));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });

  test('logo and splash assets are bundled images', () async {
    for (final path in ['assets/app_logo.jpg', 'assets/splash.jpg']) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(10000), reason: path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(500), reason: path);
      expect(frame.image.height, greaterThan(500), reason: path);
    }
    // Splash is portrait so the logo is not cropped on phones.
    final splash = await rootBundle.load('assets/splash.jpg');
    final codec = await ui.instantiateImageCodec(splash.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    expect(frame.image.height, greaterThan(frame.image.width));
  });

  testWidgets('home scene clear: no wash overlay, transparent AppBar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    HomeBinding().dependencies();
    Get.find<HomeController>();
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Shell(),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(AnimatedHomeBackground), findsOneWidget);
    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.backgroundColor, Colors.transparent);
    // No full-screen white/black wash container over the scene.
    final washes = tester
        .widgetList<Container>(find.byType(Container))
        .where(
          (c) =>
              c.color == Colors.white.withValues(alpha: 0.62) ||
              c.color == Colors.black.withValues(alpha: 0.45),
        );
    expect(washes, isEmpty);
    // List cards are flat: card theme elevation is 0 (no shadow).
    expect(flatCardTheme(ColorScheme.fromSeed(seedColor: green)).elevation, 0);
    // Prayer cards are dark glass, not solid green. (v24: prayer
    // section sits above the greeting cards, so scroll to them.)
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pump();
    final cards = tester.widgetList<Card>(find.byType(Card)).toList();
    expect(cards, isNotEmpty);
    for (final card in cards) {
      expect(card.color, isNot(green));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });

  testWidgets('scene picker shows 15 and selects', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    SharedPreferences.setMockInitialValues({});
    Get.testMode = true;
    final app = Get.put(AppController(), permanent: true);
    await app.load();
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('bn'),
        home: const HomeScenePickerView(),
      ),
    );
    await tester.pump();
    expect(find.byType(HomeScenePreview), findsWidgets);
    await tester.tap(find.byType(InkWell).at(2));
    await tester.pump();
    expect(app.homeScene.value, 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await Get.deleteAll(force: true);
    Get.reset();
    tester.view.reset();
  });
}
