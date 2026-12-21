import 'package:falah/app_controller.dart';
import 'package:falah/home_scenes.dart';
import 'package:falah/main.dart';
import 'package:falah/translations.dart';
import 'package:falah/views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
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
